// Fujitsu MB8844 4-bit MCU soft-core for Namco 54xx custom SFX IC.
// Architecture & instruction set match MAME mb88xx:
//   - 10-bit PC ({PA[3:0], PC[5:0]}), 1024 x 8 program ROM
//   - 6-bit EA ({X[1:0], Y[3:0]}), 64 x 4 data RAM
//   - 4-level stack, internal prescale-32 timer (TH/TL), external IRQ (/IRQ)
//   - Nominal clock: 1.536 MHz (cpu_clk / 2), 6 clocks per instruction cycle
//     -> 12 cpu_clk cycles per 1-byte op, 24 per 2-byte op, 36 per IRQ entry.
module mb8844 #(
    parameter ROM_FILE = ""
) (
    input  wire       clk,     // 3.072 MHz (nominal cpu_clk)
    input  wire       reset_n,
    input  wire       irq,     // Active-high logical IRQ (inverted physical /IRQ)
    input  wire [3:0] in_k,    // K3..K0 input port
    input  wire [3:0] in_r0,   // R0 (R3..R0) input port
    output reg  [7:0] out_o,   // O port: [3:0] = OUT0 (CF=0), [7:4] = OUT1 (CF=1)
    output reg  [3:0] out_r1   // R1 (R7..R4) output port
);
    // 1024 x 8 program ROM (pure synchronous read so Gowin infers 1 BSRAM)
    (* syn_romstyle = "block_rom" *) reg [7:0] rom [0:1023];
    initial begin
        if (ROM_FILE != "") $readmemh(ROM_FILE, rom);
    end

    // 64 x 4 internal data RAM (distributed LUT-RAM, 0 BSRAM)
    (* syn_ramstyle = "distributed_ram" *) reg [3:0] ram [0:63];
    integer ram_init_i;
    initial begin
        for (ram_init_i = 0; ram_init_i < 64; ram_init_i = ram_init_i + 1)
            ram[ram_init_i] = 4'd0;
    end

    localparam [2:0]
        S_FETCH_OP  = 3'd0,
        S_EXEC_OP   = 3'd1,
        S_FETCH_ARG = 3'd2,
        S_EXEC_ARG  = 3'd3,
        S_WAIT      = 3'd4;

    reg [2:0]  state;
    reg [5:0]  burn_rem;

    // Program counter & 4-level stack ({cf, zf, st, pa[3:0], pc[5:0]})
    reg [5:0]  pc;
    reg [3:0]  pa;
    reg [12:0] sp [0:3];
    reg [1:0]  si;

    // Core registers & flags
    reg [3:0]  acc;
    reg [3:0]  reg_x;
    reg [3:0]  reg_y;
    reg        st;
    reg        zf;
    reg        cf;
    reg        vf;
    reg        sf;

    // Peripherals, timer, and interrupt state
    reg [7:0]  pio;
    reg [3:0]  th;
    reg [3:0]  tl;
    reg [3:0]  sb;
    reg [4:0]  tp;          // 0..31 instruction-cycle prescaler (TIMER_PRESCALE = 32)
    reg [2:0]  pending_irq; // [0]=serial, [1]=timer, [2]=external
    reg        in_irq;
    reg        irq_prev;

    // ROM fetch pipeline
    reg [7:0]  rom_q;
    reg [7:0]  op_reg;
    wire [9:0] rom_addr = {pa, pc};

    always @(posedge clk) begin
        rom_q <= rom[rom_addr];
    end

    // Next-PC helpers
    wire [9:0] pc_inc = (pc == 6'h3F) ? {(pa + 4'd1), 6'd0} : {pa, (pc + 6'd1)};

    // Effective data RAM address (xd/xyd override EA)
    wire [7:0] cur_op = (state == S_EXEC_ARG) ? op_reg : rom_q;
    wire [5:0] ea     = {reg_x[1:0], reg_y};
    wire [5:0] ram_addr =
        (cur_op[7:2] == 6'b010100) ? {4'b0000, cur_op[1:0]} : // xd  (0x50..0x53)
        (cur_op[7:2] == 6'b010101) ? {4'b0001, cur_op[1:0]} : // xyd (0x54..0x57)
        ea;
    wire [3:0] ram_q = ram[ram_addr];

    // Active-port helper for R0..R3 reads (R0 = in_r0, others = 0 per Namco 54xx)
    wire [3:0] r_port_in  = (reg_y[1:0] == 2'd0) ? in_r0 : 4'd0;
    wire [3:0] r_grp_in   = (reg_y[3:2] == 2'd0) ? in_r0 : 4'd0;
    wire [3:0] r_bit_mask = (4'd1 << reg_y[1:0]);

    // 2-byte instructions: jpa (0x3D), en (0x3E), dis (0x3F), call/jpl (0x60..0x6F)
    wire is_two_byte = (rom_q == 8'h3D) || (rom_q == 8'h3E) || (rom_q == 8'h3F) ||
                       (rom_q[7:4] == 4'h6);

    // ALU / stack combinational helpers (keeps sequential always block purely NBA)
    wire [4:0] reg_y_inc  = {1'b0, reg_y} + 5'd1;
    wire [4:0] reg_y_dec  = {1'b0, reg_y} - 5'd1;
    wire [4:0] ram_inc    = {1'b0, ram_q} + 5'd1;
    wire [4:0] ram_dec    = {1'b0, ram_q} - 5'd1;
    wire [4:0] rol5       = {acc, cf};
    wire [3:0] ror4       = {cf, acc[3:1]};
    wire [4:0] adc5       = {1'b0, ram_q} + {1'b0, acc} + {4'd0, cf};
    wire [4:0] sbc5       = {1'b0, ram_q} - {1'b0, acc} - {4'd0, cf};
    wire [4:0] cmp_ram5   = {1'b0, ram_q} - {1'b0, acc};
    wire [4:0] cmp_acc5   = {1'b0, rom_q[3:0]} - {1'b0, acc};
    wire [4:0] cmp_y5     = {1'b0, rom_q[3:0]} - {1'b0, reg_y};
    wire [4:0] add_imm5   = {1'b0, acc} + {1'b0, rom_q[3:0]};
    wire [4:0] daa5       = (cf || (acc > 4'd9)) ? ({1'b0, acc} + 5'd6)  : {1'b0, acc};
    wire [4:0] das5       = (cf || (acc > 4'd9)) ? ({1'b0, acc} + 5'd10) : {1'b0, acc};
    wire [3:0] and4       = acc & ram_q;
    wire [3:0] or4        = acc | ram_q;
    wire [3:0] eor4       = acc ^ ram_q;
    wire [3:0] neg4       = (~acc) + 4'd1;
    wire [1:0] si_m1      = si - 2'd1;

    wire [1:0] timer_step_cycs =
        (state == S_EXEC_OP  && !is_two_byte) ? 2'd1 :
        (state == S_EXEC_ARG)                 ? 2'd2 :
        (state == S_WAIT && burn_rem == 6'd0 && !in_irq && ((pending_irq & pio[2:0]) != 3'd0)) ? 2'd3 :
        2'd0;
    wire [5:0] tp_next    = {1'b0, tp} + {4'd0, timer_step_cycs};
    wire       timer_tick = pio[7] && (timer_step_cycs != 2'd0) && (tp_next >= 6'd32);
    wire [8:0] thl_next   = {1'b0, th, tl} + 9'd1;
    wire       timer_ovf  = timer_tick && thl_next[8];

    wire       irq_rise    = !irq_prev && irq && pio[2];
    wire [2:0] enabled_irq = pending_irq & pio[2:0];
    wire       irq_enter   = (state == S_WAIT) && (burn_rem == 6'd0) && !in_irq && (enabled_irq != 3'd0);

    always @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            state       <= S_FETCH_OP;
            burn_rem    <= 6'd0;
            pc          <= 6'd0;
            pa          <= 4'd0;
            sp[0]       <= 13'd0;
            sp[1]       <= 13'd0;
            sp[2]       <= 13'd0;
            sp[3]       <= 13'd0;
            si          <= 2'd0;
            acc         <= 4'd0;
            reg_x       <= 4'd0;
            reg_y       <= 4'd0;
            st          <= 1'b1;
            zf          <= 1'b0;
            cf          <= 1'b0;
            vf          <= 1'b0;
            sf          <= 1'b0;
            pio         <= 8'd0;
            th          <= 4'd0;
            tl          <= 4'd0;
            sb          <= 4'd0;
            tp          <= 5'd0;
            pending_irq <= 3'd0;
            in_irq      <= 1'b0;
            irq_prev    <= 1'b0;
            op_reg      <= 8'd0;
            out_o       <= 8'd0;
            out_r1      <= 4'd0;
        end else begin
            // External rising-edge IRQ + timer update + IRQ entry clearing
            irq_prev <= irq;
            if (pio[7] && (timer_step_cycs != 2'd0)) begin
                tp <= tp_next[4:0];
                if (timer_tick) begin
                    tl <= thl_next[3:0];
                    th <= thl_next[7:4];
                    if (thl_next[8]) vf <= 1'b1;
                end
            end
            pending_irq <= irq_enter
                ? {1'b0, timer_ovf, 1'b0}
                : {pending_irq[2] | irq_rise, pending_irq[1] | timer_ovf, pending_irq[0]};

            case (state)
                S_FETCH_OP: begin
                    state <= S_EXEC_OP;
                end

                S_EXEC_OP: begin
                    // Advance PC past opcode byte
                    {pa, pc} <= pc_inc;

                    if (is_two_byte) begin
                        op_reg <= rom_q;
                        state  <= S_FETCH_ARG;
                    end else begin
                        state    <= S_WAIT;
                        burn_rem <= 6'd9; // 1 + 1 + 9 + 1 = 12 clk cycles (1 inst cycle)

                        casez (rom_q)
                            8'h00: begin // nop
                                st <= 1'b1;
                            end
                            8'h01: begin // outO
                                if (cf) out_o[7:4] <= acc;
                                else    out_o[3:0] <= acc;
                                st <= 1'b1;
                            end
                            8'h02: begin // outP (unused on 54xx)
                                st <= 1'b1;
                            end
                            8'h03: begin // outR
                                if (reg_y[1:0] == 2'd1) out_r1 <= acc;
                                st <= 1'b1;
                            end
                            8'h04: begin // tay
                                reg_y <= acc;
                                st    <= 1'b1;
                            end
                            8'h05: begin // tath
                                th <= acc;
                                st <= 1'b1;
                            end
                            8'h06: begin // tatl
                                tl <= acc;
                                st <= 1'b1;
                            end
                            8'h07: begin // tas
                                sb <= acc;
                                st <= 1'b1;
                            end
                            8'h08: begin // icy
                                reg_y <= reg_y_inc[3:0];
                                st    <= ~reg_y_inc[4];
                                zf    <= (reg_y_inc[3:0] == 4'd0);
                            end
                            8'h09: begin // icm
                                ram[ram_addr] <= ram_inc[3:0];
                                st            <= ~ram_inc[4];
                                zf            <= (ram_inc[3:0] == 4'd0);
                            end
                            8'h0A: begin // stic
                                ram[ram_addr] <= acc;
                                reg_y         <= reg_y_inc[3:0];
                                st            <= ~reg_y_inc[4];
                                zf            <= (reg_y_inc[3:0] == 4'd0);
                            end
                            8'h0B: begin // x
                                ram[ram_addr] <= acc;
                                acc           <= ram_q;
                                zf            <= (ram_q == 4'd0);
                                st            <= 1'b1;
                            end
                            8'h0C: begin // rol
                                acc  <= rol5[3:0];
                                cf   <= rol5[4];
                                st   <= ~rol5[4];
                                zf   <= (rol5[3:0] == 4'd0);
                            end
                            8'h0D: begin // l
                                acc <= ram_q;
                                zf  <= (ram_q == 4'd0);
                                st  <= 1'b1;
                            end
                            8'h0E: begin // adc
                                acc  <= adc5[3:0];
                                cf   <= adc5[4];
                                st   <= ~adc5[4];
                                zf   <= (adc5[3:0] == 4'd0);
                            end
                            8'h0F: begin // and
                                acc  <= and4;
                                zf   <= (and4 == 4'd0);
                                st   <= (and4 != 4'd0);
                            end
                            8'h10: begin // daa
                                acc  <= daa5[3:0];
                                cf   <= daa5[4];
                                st   <= ~daa5[4];
                            end
                            8'h11: begin // das
                                acc  <= das5[3:0];
                                cf   <= das5[4];
                                st   <= ~das5[4];
                            end
                            8'h12: begin // inK
                                acc <= in_k;
                                zf  <= (in_k == 4'd0);
                                st  <= 1'b1;
                            end
                            8'h13: begin // inR
                                acc <= r_port_in;
                                zf  <= (r_port_in == 4'd0);
                                st  <= 1'b1;
                            end
                            8'h14: begin // tya
                                acc <= reg_y;
                                zf  <= (reg_y == 4'd0);
                                st  <= 1'b1;
                            end
                            8'h15: begin // ttha
                                acc <= th;
                                zf  <= (th == 4'd0);
                                st  <= 1'b1;
                            end
                            8'h16: begin // ttla
                                acc <= tl;
                                zf  <= (tl == 4'd0);
                                st  <= 1'b1;
                            end
                            8'h17: begin // tsa
                                acc <= sb;
                                zf  <= (sb == 4'd0);
                                st  <= 1'b1;
                            end
                            8'h18: begin // dcy (updates Y and ST only)
                                reg_y <= reg_y_dec[3:0];
                                st    <= ~reg_y_dec[4];
                            end
                            8'h19: begin // dcm
                                ram[ram_addr] <= ram_dec[3:0];
                                st            <= ~ram_dec[4];
                                zf            <= (ram_dec[3:0] == 4'd0);
                            end
                            8'h1A: begin // stdc
                                ram[ram_addr] <= acc;
                                reg_y         <= reg_y_dec[3:0];
                                st            <= ~reg_y_dec[4];
                                zf            <= (reg_y_dec[3:0] == 4'd0);
                            end
                            8'h1B: begin // xx
                                acc   <= reg_x;
                                reg_x <= acc;
                                zf    <= (reg_x == 4'd0);
                                st    <= 1'b1;
                            end
                            8'h1C: begin // ror
                                acc  <= ror4;
                                cf   <= acc[0];
                                st   <= ~acc[0];
                                zf   <= (ror4 == 4'd0);
                            end
                            8'h1D: begin // st
                                ram[ram_addr] <= acc;
                                st            <= 1'b1;
                            end
                            8'h1E: begin // sbc
                                acc  <= sbc5[3:0];
                                cf   <= sbc5[4];
                                st   <= ~sbc5[4];
                                zf   <= (sbc5[3:0] == 4'd0);
                            end
                            8'h1F: begin // or
                                acc  <= or4;
                                zf   <= (or4 == 4'd0);
                                st   <= (or4 != 4'd0);
                            end
                            8'h20: begin // setR
                                if (reg_y[3:2] == 2'd1)
                                    out_r1 <= r_grp_in | r_bit_mask;
                                st <= 1'b1;
                            end
                            8'h21: begin // setc
                                cf <= 1'b1;
                                st <= 1'b1;
                            end
                            8'h22: begin // rstR
                                if (reg_y[3:2] == 2'd1)
                                    out_r1 <= r_grp_in & ~r_bit_mask;
                                st <= 1'b1;
                            end
                            8'h23: begin // rstc
                                cf <= 1'b0;
                                st <= 1'b1;
                            end
                            8'h24: begin // tstr
                                st <= ~r_grp_in[reg_y[1:0]];
                            end
                            8'h25: begin // tsti
                                st <= ~irq;
                            end
                            8'h26: begin // tstv
                                st <= ~vf;
                                vf <= 1'b0;
                            end
                            8'h27: begin // tsts
                                st <= ~sf;
                                sf <= 1'b0;
                            end
                            8'h28: begin // tstc
                                st <= ~cf;
                            end
                            8'h29: begin // tstz
                                st <= ~zf;
                            end
                            8'h2A: begin // sts
                                ram[ram_addr] <= sb;
                                zf            <= (sb == 4'd0);
                                st            <= 1'b1;
                            end
                            8'h2B: begin // ls
                                sb <= ram_q;
                                zf <= (ram_q == 4'd0);
                                st <= 1'b1;
                            end
                            8'h2C: begin // rts
                                si       <= si_m1;
                                {pa, pc} <= sp[si_m1][9:0];
                                st       <= 1'b1;
                            end
                            8'h2D: begin // neg (updates ST only)
                                acc <= neg4;
                                st  <= (neg4 != 4'd0);
                            end
                            8'h2E: begin // c
                                cf <= cmp_ram5[4];
                                zf <= (cmp_ram5[3:0] == 4'd0);
                                st <= (cmp_ram5[3:0] != 4'd0);
                            end
                            8'h2F: begin // eor
                                acc <= eor4;
                                zf  <= (eor4 == 4'd0);
                                st  <= (eor4 != 4'd0);
                            end
                            8'b001100??: begin // sbit (0x30..0x33)
                                ram[ram_addr] <= ram_q | (4'd1 << rom_q[1:0]);
                                st            <= 1'b1;
                            end
                            8'b001101??: begin // rbit (0x34..0x37)
                                ram[ram_addr] <= ram_q & ~(4'd1 << rom_q[1:0]);
                                st            <= 1'b1;
                            end
                            8'b001110??: begin // tbit (0x38..0x3B)
                                st <= ~ram_q[rom_q[1:0]];
                            end
                            8'h3C: begin // rti
                                in_irq               <= 1'b0;
                                si                   <= si_m1;
                                {cf, zf, st, pa, pc} <= sp[si_m1];
                            end
                            8'b010000??: begin // setD (0x40..0x43, R0 unused as output)
                                st <= 1'b1;
                            end
                            8'b010001??: begin // rstD (0x44..0x47, R0 unused as output)
                                st <= 1'b1;
                            end
                            8'b010010??: begin // tstD (0x48..0x4B, R2 reads 0)
                                st <= 1'b1;
                            end
                            8'b010011??: begin // tba (0x4C..0x4F)
                                st <= ~acc[rom_q[1:0]];
                            end
                            8'b010100??: begin // xd (0x50..0x53)
                                ram[ram_addr] <= acc;
                                acc           <= ram_q;
                                zf            <= (ram_q == 4'd0);
                                st            <= 1'b1;
                            end
                            8'b010101??: begin // xyd (0x54..0x57)
                                ram[ram_addr] <= reg_y;
                                reg_y         <= ram_q;
                                zf            <= (ram_q == 4'd0);
                                st            <= 1'b1;
                            end
                            8'b01011???: begin // lxi (0x58..0x5F)
                                reg_x <= {1'b0, rom_q[2:0]};
                                zf    <= (rom_q[2:0] == 3'd0);
                                st    <= 1'b1;
                            end
                            8'b0111????: begin // ai (0x70..0x7F)
                                acc <= add_imm5[3:0];
                                cf  <= add_imm5[4];
                                st  <= ~add_imm5[4];
                                zf  <= (add_imm5[3:0] == 4'd0);
                            end
                            8'b1000????: begin // lyi (0x80..0x8F)
                                reg_y <= rom_q[3:0];
                                zf    <= (rom_q[3:0] == 4'd0);
                                st    <= 1'b1;
                            end
                            8'b1001????: begin // li (0x90..0x9F)
                                acc <= rom_q[3:0];
                                zf  <= (rom_q[3:0] == 4'd0);
                                st  <= 1'b1;
                            end
                            8'b1010????: begin // cyi (0xA0..0xAF)
                                cf <= cmp_y5[4];
                                zf <= (cmp_y5[3:0] == 4'd0);
                                st <= (cmp_y5[3:0] != 4'd0);
                            end
                            8'b1011????: begin // ci (0xB0..0xBF)
                                cf <= cmp_acc5[4];
                                zf <= (cmp_acc5[3:0] == 4'd0);
                                st <= (cmp_acc5[3:0] != 4'd0);
                            end
                            default: begin     // jmp (0xC0..0xFF)
                                if (st) pc <= rom_q[5:0];
                                st <= 1'b1;
                            end
                        endcase
                    end
                end

                S_FETCH_ARG: begin
                    state <= S_EXEC_ARG;
                end

                S_EXEC_ARG: begin
                    state    <= S_WAIT;
                    burn_rem <= 6'd19; // 1 + 1 + 1 + 1 + 19 + 1 = 24 clk cycles (2 inst cycles)

                    case (op_reg)
                        8'h3D: begin // jpa imm
                            pa <= rom_q[3:0];
                            pc <= {acc, 2'b00};
                            st <= 1'b1;
                        end
                        8'h3E: begin // en imm
                            pio      <= pio | rom_q;
                            {pa, pc} <= pc_inc;
                            st       <= 1'b1;
                        end
                        8'h3F: begin // dis imm
                            pio      <= pio & ~rom_q;
                            {pa, pc} <= pc_inc;
                            st       <= 1'b1;
                        end
                        default: begin
                            if (op_reg[7:3] == 5'b01100) begin // call (0x60..0x67)
                                if (st) begin
                                    sp[si] <= {3'b000, pc_inc};
                                    si     <= si + 2'd1;
                                    pa     <= {op_reg[1:0], rom_q[7:6]};
                                    pc     <= rom_q[5:0];
                                end else begin
                                    {pa, pc} <= pc_inc;
                                end
                                st <= 1'b1;
                            end else begin // jpl (0x68..0x6F)
                                if (st) begin
                                    pa <= {op_reg[1:0], rom_q[7:6]};
                                    pc <= rom_q[5:0];
                                end else begin
                                    {pa, pc} <= pc_inc;
                                end
                                st <= 1'b1;
                            end
                        end
                    endcase
                end

                S_WAIT: begin
                    if (burn_rem != 6'd0) begin
                        burn_rem <= burn_rem - 6'd1;
                    end else if (irq_enter) begin
                        // Vector into highest-priority enabled interrupt (3 inst cycles)
                        in_irq <= 1'b1;
                        sp[si] <= {cf, zf, st, pa, pc};
                        si     <= si + 2'd1;
                        pa     <= 4'd0;
                        st     <= 1'b1;
                        if (enabled_irq[2])      pc <= 6'h02;
                        else if (enabled_irq[1]) pc <= 6'h04;
                        else                     pc <= 6'h06;
                        burn_rem <= 6'd34; // 1 + 34 + 1 = 36 clk cycles (3 inst cycles)
                    end else begin
                        state <= S_FETCH_OP;
                    end
                end

                default: state <= S_FETCH_OP;
            endcase
        end
    end
endmodule
