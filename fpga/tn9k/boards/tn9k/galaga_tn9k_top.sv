// Full Galaga top-level for the Sipeed Tang Nano 9K (GW1NR-LV9QN88PC6/I5).
// Outputs 1280x720p60 HDMI (3x scaled 288x224 rotated viewport) with 48 kHz stereo PCM audio.
// Uses a frame-locked Bresenham clock (256/3125 of 74.25 MHz) and a 16-line ring buffer
// so the entire core fits within GW1NR-9C's 26 BSRAM blocks.
module galaga_tn9k_top #(
    parameter MAIN_ROM       = "main.hex",
    parameter MOTION_ROM     = "motion.hex",
    parameter SOUND_ROM      = "sound.hex",
    parameter TILE_GFX_ROM   = "tile_gfx.hex",
    parameter SPRITE_GFX_ROM = "sprite_gfx.hex",
    parameter TILE_CLUT_PROM = "tile_clut.hex",
    parameter SPR_CLUT_PROM  = "sprite_clut.hex",
    parameter SOUND_PROM     = "sound_prom.hex",
    parameter PALETTE_PROM   = "palette_prom.hex",
    parameter NAMCO54_ROM    = "54xx.hex",
    // Number of coins inserted per NFC tap (1..15). NFC taps never auto-start;
    // the player presses START 1P or START 2P to play.
    parameter NFC_COINS_PER_TAP = 4'd1
) (
    input  wire       clk,          // 27 MHz crystal (pin 52)
    input  wire       btn_s1_n,     // Onboard S1 (pin 4, active-low): Soft Reset
    input  wire       btn_s2_n,     // Onboard S2 (pin 3, active-low): Coin + Start 1P
    input  wire       nfc_coin_n,   // NFC tap pulse from the PN532 reader circuit
                                    //   (active-low, one pulse per tap): adds
                                    //   NFC_COINS_PER_TAP coins, never auto-starts
    input  wire       left_n,       // External Left (pin 48, active-low, 3.3V pull-up)
    input  wire       right_n,      // External Right (pin 49)
    input  wire       fire_n,       // External Fire (pin 31)
    input  wire       start1_n,     // External Start 1P (pin 32)
    input  wire       coin1_n,      // External Coin 1 (pin 50)
    output wire [5:0] led_n,        // Onboard LEDs (pins 10,11,13,14,15,16, active-low)
    output wire       hdmi_clk_p,
    output wire       hdmi_clk_n,
    output wire [2:0] hdmi_data_p,
    output wire [2:0] hdmi_data_n
);
    // Power-on reset (~19.4 ms at 27 MHz)
    reg [19:0] por_cnt = 20'd0;
    wire       reset_n = por_cnt[19];
    always @(posedge clk) begin
        if (!reset_n) por_cnt <= por_cnt + 20'd1;
    end

    // -------------------------------------------------------------------------
    // HDMI 1280x720p60 Output (74.25 MHz pixel_clk, 371.25 MHz serial_clk)
    // -------------------------------------------------------------------------
    wire        pixel_clk, video_reset, pll_locked;
    wire [11:0] pixel_x;
    wire [10:0] pixel_y;
    wire [23:0] hdmi_rgb;
    wire        audio_sample_valid;
    wire [15:0] aud_sample_pix;

    tn9k_hdmi_output hdmi_output (
        .clk(clk),
        .reset_n(reset_n),
        .rgb(hdmi_rgb),
        .audio_sample_valid(audio_sample_valid),
        .audio_left(aud_sample_pix),
        .audio_right(aud_sample_pix),
        .pixel_clk(pixel_clk),
        .video_reset(video_reset),
        .pixel_x(pixel_x),
        .pixel_y(pixel_y),
        .tmds_clk_p(hdmi_clk_p),
        .tmds_clk_n(hdmi_clk_n),
        .tmds_data_p(hdmi_data_p),
        .tmds_data_n(hdmi_data_n),
        .pll_locked(pll_locked)
    );

    // -------------------------------------------------------------------------
    // Button Debouncing in the 27 MHz domain (~9.7 ms debounce)
    //   btns_db[0]=Left, [1]=Right, [2]=Fire, [3]=Start 1P,
    //   btns_db[4]=S1 (Soft Reset), [5]=S2 (Coin+Start)
    // -------------------------------------------------------------------------
    reg [1:0] controls_ready = 2'b00;
    always @(posedge clk or negedge pll_locked) begin
        if (!pll_locked)
            controls_ready <= 2'b00;
        else
            controls_ready <= {controls_ready[0], reset_n};
    end
    wire controls_reset = !controls_ready[1];

    wire [7:0] btns_raw = {nfc_coin_n, btn_s2_n, btn_s1_n,
                           coin1_n, start1_n, fire_n, right_n, left_n};
    reg  [7:0] btns_s0, btns_s1;
    reg  [5:0] btns_db;
    reg  [17:0] db_cnt;
    wire        db_tick = (db_cnt == 18'd262143);

    // Longer (~48.5 ms, 5 consecutive db_tick samples) stability debouncer for
    // coin1_n (btns_s1[4]) and nfc_coin_n (btns_s1[7]) so noisy switches/wires
    // do not double-trigger credits.
    reg        coin1_db, nfc_db;
    reg  [2:0] coin1_cnt, nfc_cnt;
    wire       coin1_raw = ~btns_s1[4];
    wire       nfc_raw   = ~btns_s1[7];

    always @(posedge clk) begin
        if (controls_reset) begin
            btns_s0   <= 8'hFF;
            btns_s1   <= 8'hFF;
            btns_db   <= 6'h00;
            db_cnt    <= 18'd0;
            coin1_db  <= 1'b0;
            coin1_cnt <= 3'd0;
            nfc_db    <= 1'b0;
            nfc_cnt   <= 3'd0;
        end else begin
            btns_s0 <= btns_raw;
            btns_s1 <= btns_s0;
            db_cnt  <= db_cnt + 1'b1;
            if (db_tick) begin
                btns_db <= ~{btns_s1[6], btns_s1[5], btns_s1[3:0]};
                if (coin1_raw != coin1_db) begin
                    if (coin1_cnt == 3'd4) begin
                        coin1_db  <= coin1_raw;
                        coin1_cnt <= 3'd0;
                    end else begin
                        coin1_cnt <= coin1_cnt + 3'd1;
                    end
                end else begin
                    coin1_cnt <= 3'd0;
                end

                if (nfc_raw != nfc_db) begin
                    if (nfc_cnt == 3'd4) begin
                        nfc_db  <= nfc_raw;
                        nfc_cnt <= 3'd0;
                    end else begin
                        nfc_cnt <= nfc_cnt + 3'd1;
                    end
                end else begin
                    nfc_cnt <= 3'd0;
                end
            end
        end
    end

    // Auto Coin -> Start 1P sequencer triggered by onboard S2.
    reg        s2_d;
    reg [22:0] start_seq_cnt;
    reg        start_seq_active;

    always @(posedge clk) begin
        if (controls_reset || btns_db[4]) begin
            s2_d             <= 1'b0;
            start_seq_cnt    <= 23'd0;
            start_seq_active <= 1'b0;
        end else begin
            s2_d <= btns_db[5];
            if (btns_db[5] && !s2_d && !start_seq_active) begin
                start_seq_active <= 1'b1;
                start_seq_cnt    <= 23'd0;
            end else if (start_seq_active) begin
                if (start_seq_cnt == 23'd8100000) begin
                    start_seq_active <= 1'b0;
                    start_seq_cnt    <= 23'd0;
                end else begin
                    start_seq_cnt <= start_seq_cnt + 1'b1;
                end
            end
        end
    end

    wire seq_coin1  = start_seq_active && (start_seq_cnt < 23'd1350000);
    wire seq_start1 = start_seq_active && (start_seq_cnt >= 23'd4050000) && (start_seq_cnt < 23'd5850000);

    // NFC coin: each tap (rising edge of ~48.5 ms stability-debounced nfc_db)
    // emits NFC_COINS_PER_TAP coin pulses: 50 ms asserted with a 250 ms
    // lockout window (re-trigger blocked while nfc_coins_left != 0).
    reg        nfc_d;
    reg [3:0]  nfc_coins_left;
    reg [23:0] nfc_timer;
    wire       nfc_tap = nfc_db & ~nfc_d & (nfc_coins_left == 4'd0);

    always @(posedge clk) begin
        if (controls_reset) begin
            nfc_d          <= 1'b0;
            nfc_coins_left <= 4'd0;
            nfc_timer      <= 24'd0;
        end else begin
            nfc_d <= nfc_db;
            if (nfc_tap) begin
                nfc_coins_left <= NFC_COINS_PER_TAP;
                nfc_timer      <= 24'd0;
            end else if (nfc_coins_left != 4'd0) begin
                if (nfc_timer == 24'd6750000 - 1'b1) begin
                    nfc_coins_left <= nfc_coins_left - 4'd1;
                    nfc_timer      <= 24'd0;
                end else begin
                    nfc_timer <= nfc_timer + 1'b1;
                end
            end
        end
    end

    wire nfc_coin1 = (nfc_coins_left != 4'd0) && (nfc_timer < 24'd1350000);

    // Synchronize the debounced controls before use by the HDMI and core clocks.
    reg [5:0] controls_27m;
    always @(posedge clk) begin
        if (controls_reset)
            controls_27m <= 6'd0;
        else
            controls_27m <= {btns_db[4], coin1_db || nfc_coin1 || seq_coin1,
                             btns_db[3] || seq_start1, btns_db[2:0]};
    end
    reg [5:0] controls_sync, controls_pixel;
    always @(posedge pixel_clk) begin
        if (video_reset) begin
            controls_sync  <= 6'd0;
            controls_pixel <= 6'd0;
        end else begin
            controls_sync  <= controls_27m;
            controls_pixel <= controls_sync;
        end
    end
    wire soft_reset, ctrl_coin1, ctrl_start1, ctrl_fire, ctrl_right, ctrl_left;
    assign {soft_reset, ctrl_coin1, ctrl_start1, ctrl_fire, ctrl_right, ctrl_left} = controls_pixel;

    // -------------------------------------------------------------------------
    // DIP switches disabled for now: factory defaults (ON = 1), see
    // docs/dip-switches.md.
    //   NOTE: port names follow the FPGA core, not the original board silk:
    //   dip_a = original DIPSW B, dip_b = original DIPSW A.
    //   dip_a = 8'hF4 (B: Medium, attract sound on, normal, upright)
    //   dip_b = 8'h97 (A: 1 coin 1 play, bonus 20K/70K, 3 fighters)
    // -------------------------------------------------------------------------
    wire [7:0] dip_a_l = 8'hF4;
    wire [7:0] dip_b_l = 8'h97;   // coinage switches 1-3 on = 1 coin 1 play

    // -------------------------------------------------------------------------
    // Frame-Locked Galaga Clock Generation (exact 256/3125 of 74.25 MHz)
    //   video_clk = 6.08256 MHz (384 * 264 = 101,376 cycles per HDMI frame)
    //   cpu_clk   = 3.04128 MHz (192 * 264 =  50,688 cycles per HDMI frame)
    // Start four HDMI lines before the viewport. The producer stays about
    // 1..15 native lines ahead while the consumer repeats each row three times.
    // -------------------------------------------------------------------------
    reg        galaga_sync_run = 1'b0;
    reg [11:0] nco_acc         = 12'd0;
    reg        video_clk_raw   = 1'b0;
    reg        cpu_clk_raw     = 1'b0;

    // 512 toggles per 3125 pixel clocks, or 256 complete video clock cycles.
    localparam [11:0] NCO_STEP = 12'd512;
    localparam [11:0] NCO_WRAP = 12'd3125 - NCO_STEP;

    always @(posedge pixel_clk) begin
        if (video_reset || soft_reset) begin
            galaga_sync_run <= 1'b0;
            nco_acc         <= 12'd0;
            video_clk_raw   <= 1'b0;
            cpu_clk_raw     <= 1'b0;
        end else if (!galaga_sync_run) begin
            if (pixel_x == 12'd0 && pixel_y == 11'd20) begin
                galaga_sync_run <= 1'b1;
                nco_acc         <= 12'd0;
                video_clk_raw   <= 1'b0;
                cpu_clk_raw     <= 1'b0;
            end
        end else begin
            if (nco_acc >= NCO_WRAP) begin
                nco_acc       <= nco_acc - NCO_WRAP;
                video_clk_raw <= ~video_clk_raw;
                // Toggle cpu_clk on negedge video_clk so negedge cpu_clk falls
                // half a video_clk (~82 ns) away from posedge video_clk.
                if (video_clk_raw)
                    cpu_clk_raw <= ~cpu_clk_raw;
            end else begin
                nco_acc <= nco_acc + NCO_STEP;
            end
        end
    end

    wire galaga_video_clk, galaga_cpu_clk;
    BUFG video_clk_bufg (.I(video_clk_raw), .O(galaga_video_clk));
    BUFG cpu_clk_bufg   (.I(cpu_clk_raw),   .O(galaga_cpu_clk));

    wire galaga_reset_n = galaga_sync_run;

    // -------------------------------------------------------------------------
    // Galaga Arcade Core
    // -------------------------------------------------------------------------
    wire               fb_wr_en;
    wire [8:0]         fb_wr_x;
    /* verilator lint_off UNUSEDSIGNAL */
    wire [7:0]         fb_wr_y;
    /* verilator lint_on UNUSEDSIGNAL */
    wire [6:0]         fb_wr_code;
    wire signed [15:0] core_audio_pcm;
    wire               core_vblank;

    galaga_core #(
        .MAIN_ROM(MAIN_ROM),
        .MOTION_ROM(MOTION_ROM),
        .SOUND_ROM(SOUND_ROM),
        .TILE_GFX_ROM(TILE_GFX_ROM),
        .SPRITE_GFX_ROM(SPRITE_GFX_ROM),
        .TILE_CLUT_PROM(TILE_CLUT_PROM),
        .SPR_CLUT_PROM(SPR_CLUT_PROM),
        .SOUND_PROM(SOUND_PROM),
        .NAMCO54_ROM(NAMCO54_ROM)
    ) core (
        .cpu_clk(galaga_cpu_clk),
        .video_clk(galaga_video_clk),
        .reset_n(galaga_reset_n),
        // DIP banks from real switches, latched at reset (see DIP block above);
        // defaults with all switches as shipped: attract sound on, 3 lives,
        // medium difficulty
        .dip_a(dip_a_l),
        .dip_b(dip_b_l),
        .coin1(ctrl_coin1),
        .coin2(1'b0),
        .start1(ctrl_start1),
        .start2(1'b0),
        .p1_left(ctrl_left),
        .p1_right(ctrl_right),
        .p1_fire(ctrl_fire),
        .p2_left(1'b0),
        .p2_right(1'b0),
        .p2_fire(1'b0),
        .test_sw(1'b0),
        .pixel_valid(fb_wr_en),
        .pixel_x(fb_wr_x),
        .pixel_y(fb_wr_y),
        .pixel_code(fb_wr_code),
        .audio_pcm(core_audio_pcm),
        .stat_vblank(core_vblank)
    );

    // -------------------------------------------------------------------------
    // 16-Line Ring Buffer and Palette
    // -------------------------------------------------------------------------
    wire        vp_active;
    wire [8:0]  vp_native_x;
    /* verilator lint_off UNUSEDSIGNAL */
    wire [7:0]  vp_native_y;
    /* verilator lint_on UNUSEDSIGNAL */
    wire [6:0]  fb_rd_code;
    wire [23:0] pal_rgb;
    reg         vp_active_d, vp_active_dd;
    reg  [6:0]  pal_code;

    rotated_viewport viewport (
        .pixel_clk(pixel_clk),
        .video_reset(video_reset),
        .pixel_x(pixel_x),
        .pixel_y(pixel_y),
        .active(vp_active),
        .native_x(vp_native_x),
        .native_y(vp_native_y)
    );

    galaga_linebuffer linebuffer (
        .wr_clk(galaga_video_clk),
        .wr_en(fb_wr_en),
        .wr_x(fb_wr_x),
        .wr_y(fb_wr_y[3:0]),
        .wr_data(fb_wr_code),
        .rd_clk(pixel_clk),
        .rd_x(vp_native_x),
        .rd_y(vp_native_y[3:0]),
        .rd_data(fb_rd_code)
    );

    galaga_palette #(
        .PALETTE_PROM(PALETTE_PROM)
    ) palette (
        .pixel_code(pal_code),
        .rgb(pal_rgb)
    );

    always @(posedge pixel_clk) begin
        vp_active_d <= !video_reset && galaga_sync_run && vp_active;
        vp_active_dd <= !video_reset && galaga_sync_run && vp_active_d;
        pal_code <= fb_rd_code;
    end

    assign hdmi_rgb = vp_active_dd ? pal_rgb : 24'h000000;

    // -------------------------------------------------------------------------
    // Audio CDC (cpu_clk -> pixel_clk) & 48 kHz HDMI Audio Sample Generator
    // -------------------------------------------------------------------------
    reg        aud_req_pix = 1'b0;
    reg [1:0]  aud_req_cpu = 2'b00;
    reg        aud_req_cpu_d = 1'b0;
    reg [15:0] aud_hold_cpu = 16'd0;
    reg        aud_ack_cpu = 1'b0;
    reg [1:0]  aud_ack_pix = 2'b00;
    reg [15:0] aud_sample_reg = 16'd0;

    always @(posedge galaga_cpu_clk or negedge galaga_reset_n) begin
        if (!galaga_reset_n) begin
            aud_req_cpu   <= 2'b00;
            aud_req_cpu_d <= 1'b0;
            aud_hold_cpu  <= 16'd0;
            aud_ack_cpu   <= 1'b0;
        end else begin
            aud_req_cpu   <= {aud_req_cpu[0], aud_req_pix};
            aud_req_cpu_d <= aud_req_cpu[1];
            if (aud_req_cpu[1] != aud_req_cpu_d) begin
                aud_hold_cpu <= core_audio_pcm;
                aud_ack_cpu  <= aud_req_cpu[1];
            end
        end
    end

    // 74.25 MHz / 48 kHz = 1546.875: one 1546-cycle and seven 1547-cycle intervals.
    reg [10:0] sample_clk_cnt;
    reg [2:0]  sample_phase;
    reg        audio_sample_valid_r;
    wire sample_tick = sample_clk_cnt == 11'd1546 ||
                       (sample_clk_cnt == 11'd1545 && sample_phase == 3'd0);

    always @(posedge pixel_clk) begin
        if (video_reset) begin
            sample_clk_cnt       <= 11'd0;
            sample_phase         <= 3'd0;
            audio_sample_valid_r <= 1'b0;
            aud_req_pix          <= 1'b0;
            aud_ack_pix          <= 2'b00;
            aud_sample_reg       <= 16'd0;
        end else begin
            aud_ack_pix          <= {aud_ack_pix[0], aud_ack_cpu};
            audio_sample_valid_r <= 1'b0;
            if (aud_ack_pix[1] == aud_req_pix) begin
                aud_sample_reg <= aud_hold_cpu;
            end
            if (sample_tick) begin
                sample_clk_cnt       <= 11'd0;
                sample_phase         <= sample_phase + 1'b1;
                audio_sample_valid_r <= 1'b1;
                aud_req_pix          <= ~aud_req_pix;
            end else begin
                sample_clk_cnt <= sample_clk_cnt + 1'b1;
            end
        end
    end

    assign audio_sample_valid = audio_sample_valid_r;
    assign aud_sample_pix     = aud_sample_reg;

    // Audio is HDMI-only (48 kHz stereo PCM directly to the HDMI LCD monitor; no I2S output).
    // -------------------------------------------------------------------------
    // Onboard Active-Low LEDs
    //   [0]=PLL Lock, [1]=Left, [2]=Right, [3]=Fire, [4]=Coin/Start, [5]=Heartbeat
    // -------------------------------------------------------------------------
    reg [5:0] vblank_div = 6'd0;
    reg [1:0] vb_sync    = 2'b00;
    always @(posedge pixel_clk) begin
        vb_sync <= {vb_sync[0], core_vblank};
        if (vb_sync == 2'b01)
            vblank_div <= vblank_div + 6'd1;
    end

    assign led_n = ~{vblank_div[5], (ctrl_coin1 || ctrl_start1), ctrl_fire, ctrl_right, ctrl_left, pll_locked};
endmodule
