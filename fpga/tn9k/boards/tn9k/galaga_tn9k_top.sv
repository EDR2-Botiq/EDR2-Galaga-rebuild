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
    // the player presses START 1P separately.
    parameter NFC_COINS_PER_TAP = 4'd1
) (
    input  wire       clk,          // 27 MHz crystal (pin 52)
    input  wire       btn_s1_n,     // Onboard S1 (pin 4, active-low): Soft Reset
    input  wire       btn_s2_n,     // Onboard S2 (pin 3, active-low): Coin + Start 1P
    input  wire       nfc_coin_n,   // J5 Coin 1 strobe from the ESP32
                                    //   (active-low, one pulse per tap): adds
                                    //   NFC_COINS_PER_TAP coins, never auto-starts
    input  wire       left_n,       // External Left (pin 34, active-low, 3.3V pull-up)
    input  wire       right_n,      // External Right (pin 33)
    input  wire       fire_n,       // External Fire (pin 29)
    input  wire       start1_n,     // External Start 1P (pin 42)
    input  wire       coin1_n,      // Spare bench Coin 1 input (pin 50). The
                                    //   carrier has no coin switch; J5 NFC is
                                    //   Coin 1.
    input  wire       btn_start2_n, // External START 2P button (pin 51, active-low, 3.3V pull-up)
    input  wire       vol_a_n,      // External VOL switch line A (pin 25, active-low):
                                    //   3-position LOW / MED / HIGH volume switch
    input  wire       vol_b_n,      // External VOL switch line B (pin 26, active-low)
    inout  wire       save_scl, save_sda, // Shared open-drain bus for U4 EEPROM and U5/U6 DIP expanders
    output wire [5:0] led_n,        // Onboard LEDs (pins 10,11,13,14,15,16, active-low)
    output wire       i2s_bclk,     // I2S bit clock to carrier MAX98357A (2.25 MHz)
    output wire       i2s_lrclk,    // I2S word select (46.875 kHz frame)
    output wire       i2s_dout,     // I2S serial data (16-bit, MSB first)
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
    //   [4]=S1 (Soft Reset), [5]=S2 (Coin+Start),
    //   [6]=NFC tap, [7]=VOL B, [8]=VOL A, [9]=START 2P
    // -------------------------------------------------------------------------
    reg [1:0] controls_ready = 2'b00;
    always @(posedge clk or negedge pll_locked) begin
        if (!pll_locked)
            controls_ready <= 2'b00;
        else
            controls_ready <= {controls_ready[0], reset_n};
    end
    wire controls_reset = !controls_ready[1];

    // Raw active-low switch levels. Index order matches the btns_db layout
    // above except for coin1_n, which has its own slower debouncer below.
    wire [10:0] btns_raw = {btn_start2_n, vol_a_n, vol_b_n, nfc_coin_n,
                            btn_s2_n, btn_s1_n, coin1_n, start1_n,
                            fire_n, right_n, left_n};
    reg  [10:0] btns_s0, btns_s1;
    reg  [9:0]  btns_db;
    reg  [17:0] db_cnt;
    wire        db_tick = (db_cnt == 18'd262143);

    // Longer (~48.5 ms, 5 consecutive db_tick samples) stability debouncer for
    // coin1_n (btns_s1[4]) and nfc_coin_n (btns_s1[7]) so noisy switches/wires
    // do not double-trigger credits.
    wire [1:0] credit_raw = ~{btns_s1[7], btns_s1[4]};
    reg  [1:0] credit_db;
    reg  [2:0] stable_count [0:1];
    wire coin1_db = credit_db[0];
    wire nfc_db = credit_db[1];

    always @(posedge clk) begin
        if (controls_reset) begin
            btns_s0   <= 11'h7FF;
            btns_s1   <= 11'h7FF;
            btns_db   <= 10'h000;
            db_cnt    <= 18'd0;
        end else begin
            btns_s0 <= btns_raw;
            btns_s1 <= btns_s0;
            db_cnt  <= db_cnt + 1'b1;
            if (db_tick)
                btns_db <= ~{btns_s1[10:8], btns_s1[7], btns_s1[6],
                             btns_s1[5], btns_s1[3:0]};
        end
    end

    for (genvar i = 0; i < 2; i++) begin : debounce_credit
        always @(posedge clk) begin
            if (controls_reset) begin
                credit_db[i] <= 1'b0;
                stable_count[i] <= 3'd0;
            end else if (db_tick) begin
                if (credit_raw[i] == credit_db[i]) begin
                    stable_count[i] <= 3'd0;
                end else if (stable_count[i] == 3'd4) begin
                    credit_db[i] <= credit_raw[i];
                    stable_count[i] <= 3'd0;
                end else begin
                    stable_count[i] <= stable_count[i] + 1'b1;
                end
            end
        end
    end

    // S2 sends coin then START 1P. The 51xx ignores START during play.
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
    reg [22:0] nfc_timer;
    wire       nfc_tap = nfc_db & ~nfc_d & (nfc_coins_left == 4'd0);

    always @(posedge clk) begin
        if (controls_reset) begin
            nfc_d          <= 1'b0;
            nfc_coins_left <= 4'd0;
            nfc_timer      <= 23'd0;
        end else begin
            nfc_d <= nfc_db;
            if (nfc_tap) begin
                nfc_coins_left <= NFC_COINS_PER_TAP;
                nfc_timer      <= 23'd0;
            end else if (nfc_coins_left != 4'd0) begin
                if (nfc_timer == 23'd6750000 - 1'b1) begin
                    nfc_coins_left <= nfc_coins_left - 4'd1;
                    nfc_timer      <= 23'd0;
                end else begin
                    nfc_timer <= nfc_timer + 1'b1;
                end
            end
        end
    end

    wire nfc_coin1 = (nfc_coins_left != 4'd0) && (nfc_timer < 23'd1350000);

    // Synchronize the debounced controls before use by the HDMI and core clocks.
    //   controls_pixel[8]=START 2P, [7]=VOL A, [6]=VOL B, [5]=Soft Reset,
    //   [4]=Coin 1, [3]=START 1P, [2]=Fire, [1]=Right, [0]=Left
    reg [8:0] controls_27m;
    always @(posedge clk) begin
        if (controls_reset)
            controls_27m <= 9'd0;
        else
            controls_27m <= {btns_db[9:7], btns_db[4],
                             coin1_db || nfc_coin1 || seq_coin1,
                             btns_db[3] || seq_start1, btns_db[2:0]};
    end
    reg [8:0] controls_sync, controls_pixel;
    always @(posedge pixel_clk) begin
        if (video_reset) begin
            controls_sync  <= 9'd0;
            controls_pixel <= 9'd0;
        end else begin
            controls_sync  <= controls_27m;
            controls_pixel <= controls_sync;
        end
    end
    wire ctrl_start2, ctrl_vol_a, ctrl_vol_b;
    wire soft_reset, ctrl_coin1, ctrl_start1, ctrl_fire, ctrl_right, ctrl_left;
    assign {ctrl_start2, ctrl_vol_a, ctrl_vol_b,
            soft_reset, ctrl_coin1, ctrl_start1,
            ctrl_fire, ctrl_right, ctrl_left} = controls_pixel;

    // 3-position cabinet VOL switch (LOW / MED / HIGH) on two active-low
    // lines. Confirmed by the team: when neither line is grounded the switch
    // sits in the middle position = MEDIUM volume. Each extreme grounds
    // exactly one line; which of A/B is LOW vs HIGH is still unconfirmed
    // (trace open item) - swap the two equations after the bench test if
    // positions come out reversed. The both-grounded combination is treated
    // as MEDIUM defensively. Reserved for digital volume control. The current
    // I2S transmitter sends the unscaled PCM sample.
    /* verilator lint_off UNUSEDSIGNAL */
    wire ctrl_vol_low  =  ctrl_vol_a && !ctrl_vol_b;
    wire ctrl_vol_med  = !ctrl_vol_a && !ctrl_vol_b;
    wire ctrl_vol_high = !ctrl_vol_a &&  ctrl_vol_b;
    /* verilator lint_on UNUSEDSIGNAL */

    // -------------------------------------------------------------------------
    // Physical DIP switches (2x8, active-low)
    //   Read over I2C in the pixel domain, inverted (ON = 1), then
    //   latched while the core is in reset: flips only apply after power-on or
    //   Soft Reset (S1), never mid-game. If the expanders do not answer (bare
    //   bench board), the reader times out and keeps its factory defaults.
    //   NOTE: the port names follow the FPGA core, not the original board
    //   silk: dip_a = original DIPSW B (difficulty/demo sound/freeze/rack
    //   test/cabinet), dip_b = original DIPSW A (coinage/bonus/lives).
    //   Switch-by-switch settings: docs/handbook.md#section-dip-switches
    //   Factory defaults: dip_a = 8'hF4 (B: Medium, attract sound on,
    //   normal, upright), dip_b = 8'h97 (A: 1 coin 1 play, bonus 20K/70K,
    //   3 fighters). Free play is coinage 0 coins/credit (dip_b[2:0]=000).
    // -------------------------------------------------------------------------
    wire [7:0] dip_a_l, dip_b_l;
    wire dips_ready;
    pcf8574_dip_reader dip_reader (
        .clk(pixel_clk), .reset(video_reset || soft_reset),
        .scl(save_scl), .sda(save_sda),
        .swa_switches(dip_b_l), .swb_switches(dip_a_l), .done(dips_ready)
    );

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
        if (video_reset || soft_reset || !dips_ready) begin
            galaga_sync_run <= 1'b0;
            nco_acc         <= 12'd0;
            video_clk_raw   <= 1'b0;
            cpu_clk_raw     <= 1'b0;
        end else if (!galaga_sync_run) begin
            galaga_sync_run <= pixel_x == 12'd0 && pixel_y == 11'd20;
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
        .dip_a(dip_a_l),
        .dip_b(dip_b_l & 8'hF8), // ponytail: free play forced (coinage bits 0) until DIP switches are fitted; drop the mask then
        .coin1(ctrl_coin1),
        .coin2(1'b0),  // J5 NFC is Coin 1; there is no second coin input.
        .start1(ctrl_start1),
        .start2(ctrl_start2),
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
    wire [3:0]  vp_read_row;
    wire        vp_vertical, vp_load, vp_scanline;
    wire [6:0]  fb_rd_code;
    wire [23:0] pal_rgb;
    reg [2:0]   vp_flags_d, vp_flags_dd;
    reg  [6:0]  pal_code;

    // One extra clock for the palette and seven for CRT processing. The
    // encoder already expects one synchronous read clock after pixel_x.
    rotated_viewport #(.FETCH_LEAD(8)) viewport (
        .pixel_clk(pixel_clk),
        .video_reset(video_reset),
        .pixel_x(pixel_x),
        .pixel_y(pixel_y),
        .active(vp_active),
        .native_x(vp_native_x),
        .native_y(),
        .read_row(vp_read_row),
        .vertical_tap(vp_vertical),
        .load_pixel(vp_load),
        .scanline(vp_scanline)
    );

    galaga_linebuffer linebuffer (
        .wr_clk(galaga_video_clk),
        .wr_en(fb_wr_en),
        .wr_x(fb_wr_x),
        .wr_y(fb_wr_y[3:0]),
        .wr_data(fb_wr_code),
        .rd_clk(pixel_clk),
        .rd_x(vp_native_x),
        .rd_y(vp_read_row),
        .rd_data(fb_rd_code)
    );

    galaga_palette #(
        .PALETTE_PROM(PALETTE_PROM)
    ) palette (
        .pixel_code(pal_code),
        .rgb(pal_rgb)
    );

    always @(posedge pixel_clk) begin
        vp_flags_d <= {vp_active, vp_vertical, vp_load};
        vp_flags_dd <= vp_flags_d;
        pal_code <= fb_rd_code;
    end

    crt_filter crt (
        .pixel_clk(pixel_clk),
        .reset(video_reset || !galaga_sync_run),
        .active(vp_flags_dd[2]),
        .vertical_tap(vp_flags_dd[1]),
        .load_pixel(vp_flags_dd[0]),
        .scanline(vp_scanline),
        .rgb_in(pal_rgb),
        .rgb_out(hdmi_rgb)
    );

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

    // -------------------------------------------------------------------------
    // I2S Audio Output for the carrier's MAX98357A mono amplifier (HDMI carries audio too)
    //   BCLK = 27 MHz / 12 = 2.25 MHz, frame = 48 BCLK -> LRCLK = 46.875 kHz
    //   (both divide 27 MHz exactly). Philips I2S: MSB first with the 1-BCLK
    //   delay after the LRCLK edge, 16 data bits then zero LSBs, so the
    //   MAX98357A's auto-detected 24-bit mode receives our word MSB-aligned.
    //   The MAX98357A uses BCLK and LRCLK without a separate master clock.
    //   The stream is free-running from the latest PCM word, so its
    //   46.875 kHz vs the HDMI path's 48 kHz just re-times samples harmlessly.
    //   Bit slots: 0..23 = left (LRCLK low), 24..47 = right (LRCLK high);
    //   data in slots 1..16 of each half-frame.
    // -------------------------------------------------------------------------
    reg [2:0]  i2s_div   = 3'd0;    // 6 pixel clocks per BCLK half-period
    reg        i2s_bclk_r = 1'b0;
    reg [5:0]  i2s_cnt   = 6'd0;    // BCLK slot within the LRCLK frame (0..47)
    reg [15:0] i2s_sr    = 16'd0;
    reg        i2s_lrclk_r = 1'b0;
    reg        i2s_dout_r = 1'b0;

    always @(posedge pixel_clk) begin
        if (video_reset) begin
            i2s_div     <= 3'd0;
            i2s_bclk_r  <= 1'b0;
            i2s_cnt     <= 6'd0;
            i2s_sr      <= 16'd0;
            i2s_lrclk_r <= 1'b0;
            i2s_dout_r  <= 1'b0;
        end else begin
            if (i2s_div == 3'd5) begin
                i2s_div    <= 3'd0;
                i2s_bclk_r <= ~i2s_bclk_r;
                if (i2s_bclk_r) begin // falling BCLK edge: advance one slot
                    if (i2s_cnt == 6'd47) begin
                        // left half-frame: load the sample, WS low, 1-bit delay
                        i2s_cnt     <= 6'd0;
                        i2s_sr      <= aud_sample_reg;
                        i2s_lrclk_r <= 1'b0;
                        i2s_dout_r  <= 1'b0;
                    end else if (i2s_cnt == 6'd23) begin
                        // right half-frame: same mono sample, WS high, 1-bit delay
                        i2s_cnt     <= 6'd24;
                        i2s_sr      <= aud_sample_reg;
                        i2s_lrclk_r <= 1'b1;
                        i2s_dout_r  <= 1'b0;
                    end else begin
                        i2s_cnt    <= i2s_cnt + 6'd1;
                        i2s_dout_r <= i2s_sr[15];
                        i2s_sr     <= {i2s_sr[14:0], 1'b0};
                    end
                end
            end else begin
                i2s_div <= i2s_div + 3'd1;
            end
        end
    end

    assign i2s_bclk  = i2s_bclk_r;
    assign i2s_lrclk = i2s_lrclk_r;
    assign i2s_dout  = i2s_dout_r;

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
