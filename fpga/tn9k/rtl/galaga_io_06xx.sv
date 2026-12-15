// Namco 06xx custom I/O bus controller with behavioral 51xx (coin/input)
// and 54xx (discrete/noise SFX) peripherals for Galaga.
module galaga_io_06xx (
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
    // 06xx control register and NMI timer
    reg [7:0]  ctrl;
    reg [10:0] nmi_timer;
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
    reg [1:0]  read_idx;
    reg [6:0]  credits;       // 0..99
    reg [1:0]  start_code;    // 0=none, 1=1P start (0xA1), 2=2P start (0xA2)

    // Synchronized / edge-detected inputs
    reg        coin1_d, coin2_d, start1_d, start2_d;
    reg        p1_fire_d, p2_fire_d;
    reg        p1_fire_edge, p2_fire_edge;

    // 54xx behavioral SFX state (3 channels: laser sweep, hit/beep, explosion noise)
    reg [15:0] lfsr;
    reg [7:0]  sfx_tick;
    reg [11:0] ch0_env;       // laser / shot
    reg [11:0] ch0_phase;
    reg [9:0]  ch0_freq;
    reg [11:0] ch1_env;       // enemy hit / zap
    reg [11:0] ch1_phase;
    reg [9:0]  ch1_freq;
    reg [13:0] ch2_env;       // explosion noise
    reg [4:0]  ch2_div;
    reg        ch2_noise_bit;

    // Exact DSP reciprocal-multiply BCD conversion for 0..99:
    //   tens = floor(credits * 205 / 2048), ones = credits - tens * 10
    (* syn_multstyle = "dsp" *) wire [14:0] cred_div10 = credits * 8'd205;
    wire [3:0] cred_tens = cred_div10[14:11];
    wire [6:0] cred_rem  = credits - ({cred_tens, 3'd0} + {2'd0, cred_tens, 1'b0});
    wire [3:0] cred_ones = cred_rem[3:0];

    // Joystick encoding for 51xx credit mode (Galaga only uses Left/Right + Fire)
    wire [3:0] p1_joy = remap_joy
        ? (p1_left ? 4'h6 : (p1_right ? 4'h2 : 4'h8))
        : {~p1_left, 1'b1, ~p1_right, 1'b1};
    wire [3:0] p2_joy = remap_joy
        ? (p2_left ? 4'h6 : (p2_right ? 4'h2 : 4'h8))
        : {~p2_left, 1'b1, ~p2_right, 1'b1};

    wire [7:0] credit_byte0 = test_sw ? 8'hBB :
                              (start_code == 2'd1) ? 8'hA1 :
                              (start_code == 2'd2) ? 8'hA2 :
                              {cred_tens, cred_ones};
    wire [7:0] credit_byte1 = {2'b11, ~p1_fire_edge, ~p1_fire, p1_joy};
    wire [7:0] credit_byte2 = {2'b11, ~p2_fire_edge, ~p2_fire, p2_joy};

    // Switch mode bytes (active-low switches)
    wire [7:0] switch_byte0 = {~test_sw, 1'b1, ~coin2, ~coin1, ~start2, ~start1, 2'b11};
    wire [7:0] switch_byte1 = {3'b111, ~p1_fire, ~p1_left, 1'b1, ~p1_right, 1'b1};
    wire [7:0] switch_byte2 = {3'b111, ~p2_fire, ~p2_left, 1'b1, ~p2_right, 1'b1};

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

    // NMI period: 128 * nmi_div CPU clocks (384..896 cycles = 125..292 us at 3.072 MHz)
    wire [10:0] nmi_period = {1'b0, nmi_div, 7'd0};

    always @(negedge cpu_clk or negedge reset_n) begin
        if (!reset_n) begin
            ctrl           <= 8'h00;
            nmi_timer      <= 11'd0;
            nmi_pulse      <= 5'd0;
            io_nmi_n       <= 1'b1;
            credit_mode    <= 1'b0;
            remap_joy      <= 1'b1;
            coin_args_left <= 3'd0;
            free_play      <= 1'b0;
            coin1_coins    <= 4'd1;
            coin1_credits  <= 4'd1;
            coin1_acc      <= 4'd0;
            read_idx       <= 2'd0;
            credits        <= 7'd0;
            start_code     <= 2'd0;
            coin1_d        <= 1'b0;
            coin2_d        <= 1'b0;
            start1_d       <= 1'b0;
            start2_d       <= 1'b0;
            p1_fire_d      <= 1'b0;
            p2_fire_d      <= 1'b0;
            p1_fire_edge   <= 1'b0;
            p2_fire_edge   <= 1'b0;
            lfsr           <= 16'hACE1;
            sfx_tick       <= 8'd0;
            ch0_env        <= 12'd0;
            ch0_phase      <= 12'd0;
            ch0_freq       <= 10'd0;
            ch1_env        <= 12'd0;
            ch1_phase      <= 12'd0;
            ch1_freq       <= 10'd0;
            ch2_env        <= 14'd0;
            ch2_div        <= 5'd0;
            ch2_noise_bit  <= 1'b0;
        end else begin
            // Input edge detection
            coin1_d   <= coin1;
            coin2_d   <= coin2;
            start1_d  <= start1;
            start2_d  <= start2;
            p1_fire_d <= p1_fire;
            p2_fire_d <= p2_fire;

            if (p1_fire && !p1_fire_d) p1_fire_edge <= 1'b1;
            if (p2_fire && !p2_fire_d) p2_fire_edge <= 1'b1;

            // Coin insertion handling
            if ((coin1 && !coin1_d) || (coin2 && !coin2_d)) begin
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
            end

            // Start button handling in credit mode
            if (credit_mode && start_code == 2'd0) begin
                if (start1 && !start1_d && credits >= 7'd1) begin
                    credits    <= credits - 7'd1;
                    start_code <= 2'd1;
                end else if (start2 && !start2_d && credits >= 7'd2) begin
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
                if (nmi_timer == 11'd0) begin
                    nmi_timer <= nmi_period;
                    io_nmi_n  <= 1'b0;
                    nmi_pulse <= 5'd12;
                end else begin
                    nmi_timer <= nmi_timer - 11'd1;
                end
            end else begin
                io_nmi_n  <= 1'b1;
                nmi_pulse <= 5'd0;
                nmi_timer <= 11'd0;
            end

            // 06xx bus writes
            if (io_write) begin
                if (io_control) begin
                    ctrl      <= io_write_data;
                    read_idx  <= 2'd0;
                    io_nmi_n  <= 1'b1;
                    nmi_pulse <= 5'd0;
                    // Initial delay before first NMI so Main CPU finishes control write
                    nmi_timer <= 11'd192;
                end else if (chip_51xx && !dir_read) begin
                    if (coin_args_left != 3'd0) begin
                        coin_args_left <= coin_args_left - 3'd1;
                        if (coin_args_left == 3'd4) free_play     <= (io_write_data[3:0] == 4'd0);
                        if (coin_args_left == 3'd4) coin1_coins   <= (io_write_data[3:0] == 4'd0) ? 4'd1 : io_write_data[3:0];
                        if (coin_args_left == 3'd3) coin1_credits <= (io_write_data[3:0] == 4'd0) ? 4'd1 : io_write_data[3:0];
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
                    // Trigger behavioral 54xx sound effects
                    case (io_write_data[3:0])
                        4'h1, 4'h5, 4'h9: begin
                            // Player laser / shot
                            ch0_env  <= 12'hFFF;
                            ch0_freq <= 10'd90;
                        end
                        4'h2, 4'h6, 4'hA, 4'hB: begin
                            // Enemy hit / alien buzz
                            ch1_env  <= 12'hFFF;
                            ch1_freq <= 10'd220;
                        end
                        4'h3, 4'h4, 4'h7, 4'h8, 4'hC, 4'hD, 4'hE, 4'hF: begin
                            // Explosion / boss destruction
                            ch2_env  <= 14'h3FFF;
                        end
                        default: ;
                    endcase
                end
            end

            // 06xx bus reads (advance 51xx 3-byte read sequence)
            if (io_read && !io_control && chip_51xx && dir_read) begin
                if (read_idx == 2'd0 && credit_mode) start_code <= 2'd0;
                if (read_idx == 2'd1 && credit_mode) p1_fire_edge <= 1'b0;
                if (read_idx == 2'd2 && credit_mode) p2_fire_edge <= 1'b0;
                read_idx <= (read_idx == 2'd2) ? 2'd0 : (read_idx + 2'd1);
            end

            // 54xx SFX envelope & oscillator update (~12 kHz tick = cpu_clk / 256)
            sfx_tick <= sfx_tick + 8'd1;
            if (sfx_tick == 8'd0) begin
                // Advance 16-bit LFSR
                lfsr <= {lfsr[14:0], lfsr[15] ^ lfsr[13] ^ lfsr[12] ^ lfsr[10]};

                // Channel 0: laser frequency sweep
                if (ch0_env > 12'd3) begin
                    ch0_env   <= ch0_env - 12'd3;
                    ch0_phase <= ch0_phase + {2'd0, ch0_freq};
                    if (ch0_freq < 10'd700) ch0_freq <= ch0_freq + 10'd1;
                end else begin
                    ch0_env <= 12'd0;
                end

                // Channel 1: hit chirp
                if (ch1_env > 12'd4) begin
                    ch1_env   <= ch1_env - 12'd4;
                    ch1_phase <= ch1_phase + {2'd0, ch1_freq};
                end else begin
                    ch1_env <= 12'd0;
                end

                // Channel 2: filtered explosion noise
                if (ch2_env > 14'd3) begin
                    ch2_env <= ch2_env - 14'd3;
                    ch2_div <= ch2_div + 5'd1;
                    if (ch2_div == 5'd0) ch2_noise_bit <= lfsr[0];
                end else begin
                    ch2_env <= 14'd0;
                end
            end
        end
    end

    // Combine 3 SFX channels into signed 12-bit audio
    wire signed [11:0] s0 = (ch0_env == 12'd0) ? 12'sd0 :
                            (ch0_phase[11] ? $signed({3'b000, ch0_env[11:3]}) : -$signed({3'b000, ch0_env[11:3]}));
    wire signed [11:0] s1 = (ch1_env == 12'd0) ? 12'sd0 :
                            (ch1_phase[11] ? $signed({3'b000, ch1_env[11:3]}) : -$signed({3'b000, ch1_env[11:3]}));
    wire signed [11:0] s2 = (ch2_env == 14'd0) ? 12'sd0 :
                            (ch2_noise_bit ? $signed({2'b00, ch2_env[13:4]}) : -$signed({2'b00, ch2_env[13:4]}));

    assign sfx_audio = s0 + s1 + s2;
    assign credits_bcd = {cred_tens, cred_ones};
endmodule
