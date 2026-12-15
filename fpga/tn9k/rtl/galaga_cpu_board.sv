module galaga_cpu_board #(
    parameter MAIN_ROM = "",
    parameter MOTION_ROM = "",
    parameter SOUND_ROM = ""
) (
    input  wire        cpu_clk,
    input  wire        reset_n,
    input  wire [7:0]  dip_a,
    input  wire [7:0]  dip_b,

    input  wire        io_nmi_n,
    input  wire [7:0]  io_read_data,
    output wire        io_control,
    output wire        io_read,
    output wire        io_write,
    output wire [7:0]  io_write_data,

    output wire        sound_write,
    output wire [4:0]  sound_addr,
    output wire [3:0]  sound_data,
    output reg  [7:0]  video_latch,
    output wire        peripherals_reset_n,

    input  wire        video_clk,
    input  wire [12:0] video_ram_addr,
    output reg  [7:0]  video_ram_data,
    output reg  [7:0]  raster_pair,
    output reg  [8:0]  raster_line
);
    reg [7:0] main_rom [0:16383];
    reg [7:0] motion_rom [0:4095];
    reg [7:0] sound_rom [0:4095];
    // 0000–0fff (4 KiB): tile RAM + work1 + work2 -> 2 DPB BSRAMs
    // 1000–13ff (1 KiB): work3 -> 1 DPB BSRAM (avoids 8 KiB rounding = saves 1 BSRAM)
    (* syn_ramstyle = "block_ram" *) reg [7:0] shared_ram_lo [0:4095];
    (* syn_ramstyle = "block_ram" *) reg [7:0] shared_ram_hi [0:1023];

    initial begin
        if (MAIN_ROM != "") $readmemh(MAIN_ROM, main_rom);
        if (MOTION_ROM != "") $readmemh(MOTION_ROM, motion_rom);
        if (SOUND_ROM != "") $readmemh(SOUND_ROM, sound_rom);
    end

    wire [15:0] address [0:2];
    wire [7:0] cpu_out [0:2];
    wire [7:0] cpu_in [0:2];
    wire [2:0] mem_n, read_n, write_n;
    wire [2:0] local_rom, request, cpu_wait_n;
    reg [7:0] rom_data [0:2];
    reg [7:0] shared_read_data;
    reg [2:0] granted;
    reg [1:0] last_owner;

    reg [3:0] misc_latch;
    reg [1:0] irq_pending;
    reg sound_nmi;
    reg [2:0] watchdog_frames;
    reg [2:0] watchdog_rst_cnt;
    wire      watchdog_reset = (watchdog_rst_cnt != 3'd0);
    wire system_reset_n = reset_n && !watchdog_reset;
    assign peripherals_reset_n = system_reset_n && misc_latch[3];
    wire [2:0] cpu_reset_n = {peripherals_reset_n, peripherals_reset_n, system_reset_n};
    wire [2:0] irq_n = {1'b1, ~irq_pending};
    wire [2:0] nmi_n = {~sound_nmi, 1'b1, io_nmi_n};

    genvar cpu;
    generate
        for (cpu = 0; cpu < 3; cpu = cpu + 1) begin : processors
            assign local_rom[cpu] = cpu == 0 ? address[cpu][15:14] == 0 : address[cpu][15:12] == 0;
            assign request[cpu] = cpu_reset_n[cpu] && !mem_n[cpu] &&
                                  ((!read_n[cpu] && !local_rom[cpu]) || !write_n[cpu]);
            assign cpu_wait_n[cpu] = !request[cpu] || granted[cpu];
            assign cpu_in[cpu] = local_rom[cpu] ? rom_data[cpu] : shared_read_data;

            tv80s #(.Mode(0), .T2Write(1), .IOWait(1)) z80 (
                .clk(cpu_clk), .reset_n(cpu_reset_n[cpu]), .wait_n(cpu_wait_n[cpu]),
                .int_n(irq_n[cpu]), .nmi_n(nmi_n[cpu]), .busrq_n(1'b1),
                .mreq_n(mem_n[cpu]), .rd_n(read_n[cpu]), .wr_n(write_n[cpu]),
                .A(address[cpu]), .di(cpu_in[cpu]), .dout(cpu_out[cpu]),
                .m1_n(), .iorq_n(), .rfsh_n(), .halt_n(), .busak_n()
            );
        end
    endgenerate

    always @(negedge cpu_clk) begin
        rom_data[0] <= main_rom[address[0][13:0]];
        rom_data[1] <= motion_rom[address[1][11:0]];
        rom_data[2] <= sound_rom[address[2][11:0]];
    end

    reg [1:0] owner;
    always @* begin
        // Round-robin grants keep all three processors moving during contention.
        owner = 2'd3;
        case (last_owner)
            2'd0: if (request[1]) owner = 2'd1;
                  else if (request[2]) owner = 2'd2;
                  else if (request[0]) owner = 2'd0;
            2'd1: if (request[2]) owner = 2'd2;
                  else if (request[0]) owner = 2'd0;
                  else if (request[1]) owner = 2'd1;
            default: if (request[0]) owner = 2'd0;
                     else if (request[1]) owner = 2'd1;
                     else if (request[2]) owner = 2'd2;
        endcase
    end

    wire bus_active = system_reset_n && owner != 2'd3;
    wire [15:0] bus_addr = bus_active ? address[owner] : 16'hffff;
    wire [7:0] bus_out = bus_active ? cpu_out[owner] : 8'hff;
    wire bus_read = bus_active && !read_n[owner];
    wire bus_write = bus_active && !write_n[owner];
    wire tile_select = bus_addr[15:11] == 5'h10;
    wire work1_select = bus_addr[15:10] == 6'h22;
    wire work2_select = bus_addr[15:10] == 6'h24;
    wire work3_select = bus_addr[15:10] == 6'h26;
    wire ram_select = tile_select || work1_select || work2_select || work3_select;
    reg [12:0] ram_addr;
    always @* begin
        ram_addr = {2'b00, bus_addr[10:0]};
        if (work1_select) ram_addr = {3'd2, bus_addr[9:0]};
        if (work2_select) ram_addr = {3'd3, bus_addr[9:0]};
        if (work3_select) ram_addr = {3'd4, bus_addr[9:0]};
    end

    wire io_select = (bus_addr[15:8] == 8'h70) || (bus_addr[15:8] == 8'h71);
    wire dip_select = bus_addr[15:3] == 13'h0d00;
    wire misc_select = bus_addr[15:3] == 13'h0d04;
    wire video_select = bus_addr[15:3] == 13'h1400;
    assign io_control = (bus_addr[15:8] == 8'h71);
    assign io_read = bus_read && io_select;
    assign io_write = bus_write && io_select;
    assign io_write_data = bus_out;
    assign sound_write = bus_write && bus_addr[15:5] == 11'h340;
    assign sound_addr = bus_addr[4:0];
    assign sound_data = bus_out[3:0];

    // Peripherals sample writes on the falling CPU clock edge with the arbiter.
    always @(negedge cpu_clk or negedge system_reset_n) begin
        if (!system_reset_n) begin
            granted <= 3'b000;
            last_owner <= 2'd2;
        end else begin
            granted <= bus_active ? (3'b001 << owner) : 3'b000;
            if (bus_active) last_owner <= owner;
        end
    end

    reg [7:0] ram_lo_rd, ram_hi_rd, peripheral_read_data;
    reg       ram_read, ram_hi_sel;
    always @(negedge cpu_clk) begin
        if (bus_write && ram_select && !ram_addr[12])
            shared_ram_lo[ram_addr[11:0]] <= bus_out;
        else
            ram_lo_rd <= shared_ram_lo[ram_addr[11:0]];

        if (bus_write && ram_select && ram_addr[12])
            shared_ram_hi[ram_addr[9:0]] <= bus_out;
        else
            ram_hi_rd <= shared_ram_hi[ram_addr[9:0]];

        ram_read   <= bus_read && ram_select;
        ram_hi_sel <= ram_addr[12];
        if (bus_read) begin
            if (io_select) peripheral_read_data <= io_read_data;
            else if (dip_select) peripheral_read_data <= {6'b0, dip_a[bus_addr[2:0]], dip_b[bus_addr[2:0]]};
            else peripheral_read_data <= 8'hff;
        end
    end
    wire [7:0] ram_read_data = ram_hi_sel ? ram_hi_rd : ram_lo_rd;
    always @* shared_read_data = ram_read ? ram_read_data : peripheral_read_data;

    reg [7:0] vram_lo_rd, vram_hi_rd;
    reg       vram_hi_sel, video_ram_oob;
    always @(posedge video_clk) begin
        vram_lo_rd    <= shared_ram_lo[video_ram_addr[11:0]];
        vram_hi_rd    <= shared_ram_hi[video_ram_addr[9:0]];
        vram_hi_sel   <= video_ram_addr[12];
        video_ram_oob <= (video_ram_addr >= 13'h1400);
    end
    always @* video_ram_data = video_ram_oob ? 8'hff : (vram_hi_sel ? vram_hi_rd : vram_lo_rd);

    // One CPU tick corresponds to two pixel clocks.
    wire next_line = raster_pair == 8'd191;
    wire enter_vblank = next_line && raster_line == 9'd223;
    wire sound_nmi_tick = next_line && (raster_line == 9'd63 || raster_line == 9'd191);

    always @(negedge cpu_clk or negedge reset_n) begin
        if (!reset_n) begin
            raster_pair      <= 0;
            raster_line      <= 0;
            watchdog_frames  <= 0;
            watchdog_rst_cnt <= 3'd0;
        end else begin
            raster_pair <= next_line ? 8'd0 : raster_pair + 1'b1;
            if (next_line) raster_line <= raster_line == 9'd263 ? 9'd0 : raster_line + 1'b1;

            if (watchdog_rst_cnt != 3'd0)
                watchdog_rst_cnt <= watchdog_rst_cnt - 3'd1;

            if (bus_write && bus_addr == 16'h6830) watchdog_frames <= 0;
            else if (enter_vblank) begin
                watchdog_frames <= watchdog_frames + 1'b1;
                if (watchdog_frames == 3'd7) watchdog_rst_cnt <= 3'd7;
            end
        end
    end

    always @(negedge cpu_clk or negedge system_reset_n) begin
        if (!system_reset_n) begin
            misc_latch <= 0;
            irq_pending <= 0;
            sound_nmi <= 0;
            video_latch <= 0;
        end else begin
            sound_nmi <= sound_nmi_tick && !misc_latch[2] && peripherals_reset_n;
            if (enter_vblank) irq_pending <= misc_latch[1:0];
            if (bus_write && misc_select && bus_addr[2:0] < 4) begin
                misc_latch[bus_addr[1:0]] <= bus_out[0];
                if (bus_addr[2:1] == 2'b00 && !bus_out[0]) irq_pending[bus_addr[0]] <= 0;
            end
            if (bus_write && video_select) video_latch[bus_addr[2:0]] <= bus_out[0];
        end
    end
endmodule
