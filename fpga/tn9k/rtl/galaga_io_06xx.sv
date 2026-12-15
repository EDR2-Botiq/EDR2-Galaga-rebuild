// Namco 06xx custom I/O bus controller with behavioral 51xx (coin/input)
// and full MB8844 54xx (discrete/noise SFX) peripherals for Galaga.
module galaga_io_06xx #(
    parameter NAMCO54_ROM = ""
) (
    input  wire        cpu_clk,
    input  wire        reset_n,

    // 06xx bus interface from galaga_cpu_board (sampled on negedge cpu_clk)
    input  wire        io_control,
    input  wire        io_read,
    input  wire        io_write,
    input  wire [7:0]  io_write_data,
    output reg  [7:0]  io_read_data,
    output reg         io_nmi_n,

    // Active-high player / cabinet inputs
    input  wire        dip_free_play, // DIP coinage = free play (also forces free play)
    input  wire        coin1,
    input  wire        coin2,
    input  wire        start1,
    input  wire        start2,
    input  wire        p1_left,
    input  wire        p1_right,
    input  wire        p1_fire,
    input  wire        p2_left,
    input  wire        p2_right,
    input  wire        p2_fire,
    input  wire        test_sw,

    // 54xx synthesized sound effects output (signed 12-bit)
    output wire signed [11:0] sfx_audio,
    output wire [7:0]         credits_bcd
);
    // 06xx control register and exponential NMI timer (64 << nmi_div)
    reg [7:0]  ctrl;
    reg [13:0] nmi_timer;
    reg [4:0]  nmi_pulse;
    wire       chip_51xx = ctrl[0];
    wire       chip_54xx = ctrl[3];
    wire       dir_read  = ctrl[4];
    wire [2:0] nmi_div   = ctrl[7:5];
    wire       nmi_en    = (nmi_div != 3'd0) && (ctrl[3:0] != 4'd0);

    // 51xx state
    reg        credit_mode;
    reg        remap_joy;
    reg [2:0]  coin_args_left;
    reg        free_play;     // game programmed 0 coins/credit: start needs no coin
    reg [3:0]  coin1_coins;
    reg [3:0]  coin1_credits;
    reg [3:0]  coin1_acc;
    reg [3:0]  coin2_coins;
    reg [3:0]  coin2_credits;
    reg [3:0]  coin2_acc;
    reg [1:0]  read_idx;
    reg [6:0]  credits;       // 0..99
    reg [1:0]  start_code;    // 0=none, 1=1P start (0xA1), 2=2P start (0xA2)

    // 2-FF CDC synchronizer into negedge cpu_clk domain for all external controls
    reg [10:0] ctrl_s0, ctrl_s1;
    wire [10:0] ctrl_raw = {test_sw, p2_fire, p2_right, p2_left,
                            p1_fire, p1_right, p1_left,
                            start2, start1, coin2, coin1};
    wire coin1_s    = ctrl_s1[0];
    wire coin2_s    = ctrl_s1[1];
    wire start1_s   = ctrl_s1[2];
    wire start2_s   = ctrl_s1[3];
    wire p1_left_s  = ctrl_s1[4];
    wire p1_right_s = ctrl_s1[5];
    wire p1_fire_s  = ctrl_s1[6];
    wire p2_left_s  = ctrl_s1[7];
    wire p2_right_s = ctrl_s1[8];
    wire p2_fire_s  = ctrl_s1[9];
    wire test_sw_s  = ctrl_s1[10];

    // Synchronized / edge-detected inputs
    reg        coin1_d, coin2_d, start1_d, start2_d;
    reg        p1_fire_d, p2_fire_d;
    reg        p1_fire_edge, p2_fire_edge;

    // 54xx MCU command latch & /IRQ pulse generator
    reg [7:0] cmd_54xx;
    reg [6:0] irq_54xx_cnt;
    wire      irq_54xx = (irq_54xx_cnt != 7'd0);

    // Exact DSP reciprocal-multiply BCD conversion for 0..99:
    //   tens = floor(credits * 205 / 2048), ones = credits - tens * 10
    (* syn_multstyle = "dsp" *) wire [14:0] cred_div10 = credits * 8'd205;
    wire [3:0] cred_tens = cred_div10[14:11];
    wire [6:0] cred_rem  = credits - ({cred_tens, 3'd0} + {2'd0, cred_tens, 1'b0});
    wire [3:0] cred_ones = cred_rem[3:0];

    // Joystick encoding for 51xx credit mode (Galaga only uses Left/Right + Fire)
    wire [3:0] p1_joy = remap_joy
        ? (p1_left_s ? 4'h6 : (p1_right_s ? 4'h2 : 4'h8))
        : {~p1_left_s, 1'b1, ~p1_right_s, 1'b1};
    wire [3:0] p2_joy = remap_joy
        ? (p2_left_s ? 4'h6 : (p2_right_s ? 4'h2 : 4'h8))
        : {~p2_left_s, 1'b1, ~p2_right_s, 1'b1};

    wire [7:0] credit_byte0 = test_sw_s ? 8'hBB :
                              (start_code == 2'd1) ? 8'hA1 :
                              (start_code == 2'd2) ? 8'hA2 :
                              {cred_tens, cred_ones};
    wire [7:0] credit_byte1 = {2'b11, ~p1_fire_edge, ~p1_fire_s, p1_joy};
    wire [7:0] credit_byte2 = {2'b11, ~p2_fire_edge, ~p2_fire_s, p2_joy};

    // Switch mode bytes (active-low switches)
    wire [7:0] switch_byte0 = {~test_sw_s, 1'b1, ~coin2_s, ~coin1_s, ~start2_s, ~start1_s, 2'b11};
    wire [7:0] switch_byte1 = {3'b111, ~p1_fire_s, ~p1_left_s, 1'b1, ~p1_right_s, 1'b1};
    wire [7:0] switch_byte2 = {3'b111, ~p2_fire_s, ~p2_left_s, 1'b1, ~p2_right_s, 1'b1};

    // Combinational read data mux (sampled by galaga_cpu_board on negedge cpu_clk)
    always @* begin
        io_read_data = 8'hFF;
        if (io_control) begin
            io_read_data = ctrl;
        end else if (chip_51xx && dir_read) begin
            case (read_idx)
                2'd0:    io_read_data = credit_mode ? credit_byte0 : switch_byte0;
                2'd1:    io_read_data = credit_mode ? credit_byte1 : switch_byte1;
                2'd2:    io_read_data = credit_mode ? credit_byte2 : switch_byte2;
                default: io_read_data = 8'hFF;
            endcase
        end
    end

    // Exponential NMI period matching Namco 06xx divider: 64 << nmi_div cpu_clks
    wire [13:0] nmi_period    = (14'd64 << nmi_div);
    wire        rd_51xx_credit = io_read && !io_control && chip_51xx && dir_read && credit_mode;

    always @(negedge cpu_clk or negedge reset_n) begin
        if (!reset_n) begin
            ctrl           <= 8'h00;
            nmi_timer      <= 14'd0;
            nmi_pulse      <= 5'd0;
            io_nmi_n       <= 1'b1;
            credit_mode    <= 1'b0;
            remap_joy      <= 1'b1;
            coin_args_left <= 3'd0;
            free_play      <= 1'b0;
            coin1_coins    <= 4'd1;
            coin1_credits  <= 4'd1;
            coin1_acc      <= 4'd0;
            coin2_coins    <= 4'd1;
            coin2_credits  <= 4'd1;
            coin2_acc      <= 4'd0;
            read_idx       <= 2'd0;
            credits        <= 7'd0;
            start_code     <= 2'd0;
            ctrl_s0        <= 11'd0;
            ctrl_s1        <= 11'd0;
            coin1_d        <= 1'b0;
            coin2_d        <= 1'b0;
            start1_d       <= 1'b0;
            start2_d       <= 1'b0;
            p1_fire_d      <= 1'b0;
            p2_fire_d      <= 1'b0;
            p1_fire_edge   <= 1'b0;
            p2_fire_edge   <= 1'b0;
            cmd_54xx       <= 8'h00;
            irq_54xx_cnt   <= 7'd0;
        end else begin
            // 2-FF control synchronization and edge detection
            ctrl_s0   <= ctrl_raw;
            ctrl_s1   <= ctrl_s0;
            coin1_d   <= coin1_s;
            coin2_d   <= coin2_s;
            start1_d  <= start1_s;
            start2_d  <= start2_s;
            p1_fire_d <= p1_fire_s;
            p2_fire_d <= p2_fire_s;

            if (p1_fire_s && !p1_fire_d) p1_fire_edge <= 1'b1;
            else if (rd_51xx_credit && read_idx == 2'd1) p1_fire_edge <= 1'b0;

            if (p2_fire_s && !p2_fire_d) p2_fire_edge <= 1'b1;
            else if (rd_51xx_credit && read_idx == 2'd2) p2_fire_edge <= 1'b0;

            // Coin 1 & Coin 2 insertion handling with independent ratios
            if (coin1_s && !coin1_d) begin
                if (coin1_coins <= 4'd1) begin
                    if (credits + {3'd0, coin1_credits} <= 7'd99)
                        credits <= credits + {3'd0, coin1_credits};
                    else
                        credits <= 7'd99;
                end else if (coin1_acc + 4'd1 >= coin1_coins) begin
                    coin1_acc <= 4'd0;
                    if (credits + {3'd0, coin1_credits} <= 7'd99)
                        credits <= credits + {3'd0, coin1_credits};
                    else
                        credits <= 7'd99;
                end else begin
                    coin1_acc <= coin1_acc + 4'd1;
                end
            end else if (coin2_s && !coin2_d) begin
                if (coin2_coins <= 4'd1) begin
                    if (credits + {3'd0, coin2_credits} <= 7'd99)
                        credits <= credits + {3'd0, coin2_credits};
                    else
                        credits <= 7'd99;
                end else if (coin2_acc + 4'd1 >= coin2_coins) begin
                    coin2_acc <= 4'd0;
                    if (credits + {3'd0, coin2_credits} <= 7'd99)
                        credits <= credits + {3'd0, coin2_credits};
                    else
                        credits <= 7'd99;
                end else begin
                    coin2_acc <= coin2_acc + 4'd1;
                end
            end

            // Start button handling in credit mode (clear consumed code first so a
            // simultaneous press edge on read_idx == 0 is never lost).
            if (rd_51xx_credit && read_idx == 2'd0) start_code <= 2'd0;
            if (credit_mode && start_code == 2'd0) begin
                if (start1_s && !start1_d && credits >= 7'd1) begin
                    credits    <= credits - 7'd1;
                    start_code <= 2'd1;
                end else if (start2_s && !start2_d && credits >= 7'd2) begin
                    credits    <= credits - 7'd2;
                    start_code <= 2'd2;
                end
            end

            // Free play: the main CPU reads the 51xx credit byte and treats the
            // BCD value 0xA0 (100) as FREE PLAY. Pin credits at 100 so every
            // credit-mode read returns 0xA0, matching the arcade 51xx.
            if ((free_play || dip_free_play) && credits < 7'd100) credits <= 7'd100;

            // 06xx NMI pulse & timer
            if (nmi_pulse != 5'd0) begin
                nmi_pulse <= nmi_pulse - 5'd1;
                if (nmi_pulse == 5'd1) io_nmi_n <= 1'b1;
            end

            if (nmi_en) begin
                if (nmi_timer == 14'd0) begin
                    nmi_timer <= nmi_period;
                    io_nmi_n  <= 1'b0;
                    nmi_pulse <= 5'd12;
                end else begin
                    nmi_timer <= nmi_timer - 14'd1;
                end
            end else begin
                io_nmi_n  <= 1'b1;
                nmi_pulse <= 5'd0;
                nmi_timer <= 14'd0;
            end

            // 06xx bus writes
            if (io_write) begin
                if (io_control) begin
                    ctrl      <= io_write_data;
                    read_idx  <= 2'd0;
                    io_nmi_n  <= 1'b1;
                    nmi_pulse <= 5'd0;
                    // Stretch first NMI on reads (per namco06); short delay on writes
                    nmi_timer <= io_write_data[4] ? (14'd64 << io_write_data[7:5]) : 14'd192;
                end else if (chip_51xx && !dir_read) begin
                    if (coin_args_left != 3'd0) begin
                        coin_args_left <= coin_args_left - 3'd1;
                        if (coin_args_left == 3'd4) free_play     <= (io_write_data[3:0] == 4'd0);
                        if (coin_args_left == 3'd4) coin1_coins   <= (io_write_data[3:0] == 4'd0) ? 4'd1 : io_write_data[3:0];
                        if (coin_args_left == 3'd3) coin1_credits <= (io_write_data[3:0] == 4'd0) ? 4'd1 : io_write_data[3:0];
                        if (coin_args_left == 3'd2) coin2_coins   <= (io_write_data[3:0] == 4'd0) ? 4'd1 : io_write_data[3:0];
                        if (coin_args_left == 3'd1) coin2_credits <= (io_write_data[3:0] == 4'd0) ? 4'd1 : io_write_data[3:0];
                    end else begin
                        case (io_write_data[2:0])
                            3'd1: coin_args_left <= 3'd4;
                            3'd2: begin
                                credit_mode <= 1'b1;
                                read_idx    <= 2'd0;
                            end
                            3'd3: remap_joy <= 1'b0;
                            3'd4: remap_joy <= 1'b1;
                            3'd5: begin
                                credit_mode <= 1'b0;
                                read_idx    <= 2'd0;
                            end
                            default: ;
                        endcase
                    end
                end else if (chip_54xx && !dir_read) begin
                    cmd_54xx     <= io_write_data;
                    irq_54xx_cnt <= 7'd96;
                end
            end

            // 54xx /IRQ pulse duration countdown
            if (irq_54xx_cnt != 7'd0 && !(io_write && !io_control && chip_54xx && !dir_read)) begin
                irq_54xx_cnt <= irq_54xx_cnt - 7'd1;
            end

            // 06xx bus reads (advance 51xx 3-byte read sequence)
            if (io_read && !io_control && chip_51xx && dir_read) begin
                read_idx <= (read_idx == 2'd2) ? 2'd0 : (read_idx + 2'd1);
            end
        end
    end

    galaga_54xx #(
        .NAMCO54_ROM(NAMCO54_ROM)
    ) u_54xx (
        .cpu_clk(cpu_clk),
        .reset_n(reset_n),
        .irq(irq_54xx),
        .cmd_data(cmd_54xx),
        .sfx_audio(sfx_audio)
    );

    assign credits_bcd = {cred_tens, cred_ones};
endmodule
