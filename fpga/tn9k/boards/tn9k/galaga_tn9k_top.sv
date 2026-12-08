// Full Galaga top-level for the Sipeed Tang Nano 9K (GW1NR-LV9QN88PC6/I5).
// Outputs 720x480p59.94 HDMI (2x scaled 288x224 rotated viewport) with 48 kHz stereo PCM audio.
// Uses a frame-locked Bresenham clock (512/2275 of 27 MHz) and a 4-line (1 BSRAM) ring buffer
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
    input  wire       vol_a_n,      // External VOL switch line A (IDC 37, active-low):
                                    //   3-position LOW / MED / HIGH volume switch
    input  wire       vol_b_n,      // External VOL switch line B (IDC 38, active-low)
    input  wire       btn_start2_n, // External START 2P button (active-low, 3.3V pull-up)
    input  wire [7:0] dip_a_n,      // Physical DIP bank A (active-low: ON = 1)
    input  wire [7:0] dip_b_n,      // Physical DIP bank B (active-low: ON = 1)
    input  wire [4:0] joy_n,        // External GPIO buttons (active-low, 3.3V pull-up):
                                    //   [0]=Left (48), [1]=Right (49), [2]=Fire (31),
                                    //   [3]=Start 1P (32), [4]=Coin 1 (50)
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
    // HDMI 720x480p59.94 Output (27 MHz pixel_clk, 135 MHz serial_clk)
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
    // Button Debouncing in pixel_clk (27 MHz) domain (~9.7 ms debounce)
    //   btns_db[0]=Left, [1]=Right, [2]=Fire, [3]=Start 1P, [4]=Coin 1,
    //   btns_db[5]=S1 (Soft Reset), [6]=S2 (Coin+Start),
    //   btns_db[7]=NFC tap, [8]=VOL B, [9]=VOL A, [10]=START 2P
    // -------------------------------------------------------------------------
    wire [10:0] btns_raw = {btn_start2_n, vol_a_n, vol_b_n, nfc_coin_n,
                            btn_s2_n, btn_s1_n, joy_n};
    reg  [10:0] btns_s0, btns_s1, btns_db;
    reg [17:0] db_cnt;
    wire       db_tick = (db_cnt == 18'd262143);

    always @(posedge pixel_clk) begin
        if (video_reset) begin
            btns_s0 <= 11'h7FF;
            btns_s1 <= 11'h7FF;
            btns_db <= 11'h000;
            db_cnt  <= 18'd0;
        end else begin
            btns_s0 <= btns_raw;
            btns_s1 <= btns_s0;
            db_cnt  <= db_cnt + 18'd1;
            if (db_tick) begin
                btns_db <= ~btns_s1;
            end
        end
    end

    // Auto Coin -> Start 1P sequencer triggered by onboard S2.
    reg        s2_d;
    reg [22:0] start_seq_cnt;
    reg        start_seq_active;

    always @(posedge pixel_clk) begin
        if (video_reset || soft_reset) begin
            s2_d             <= 1'b0;
            start_seq_cnt    <= 23'd0;
            start_seq_active <= 1'b0;
        end else begin
            s2_d <= btns_db[6];
            if (btns_db[6] && !s2_d && !start_seq_active) begin
                start_seq_active <= 1'b1;
                start_seq_cnt    <= 23'd0;
            end else if (start_seq_active) begin
                if (start_seq_cnt == 23'd8100000) begin
                    start_seq_active <= 1'b0;
                    start_seq_cnt    <= 23'd0;
                end else begin
                    start_seq_cnt <= start_seq_cnt + 23'd1;
                end
            end
        end
    end

    wire seq_coin1  = start_seq_active && (start_seq_cnt < 23'd1350000);
    wire seq_start1 = start_seq_active && (start_seq_cnt >= 23'd4050000) && (start_seq_cnt < 23'd5850000);

    // NFC coin: each tap (falling edge of debounced nfc_coin) emits
    // NFC_COINS_PER_TAP coin pulses, 50 ms asserted every 100 ms — the same
    // pulse shape the S2 sequencer uses. Taps never assert Start.
    reg        nfc_d;
    reg [3:0]  nfc_coins_left;
    reg [23:0] nfc_timer;
    wire       nfc_tap = btns_db[7] & ~nfc_d;

    always @(posedge pixel_clk) begin
        if (video_reset) begin
            nfc_d          <= 1'b0;
            nfc_coins_left <= 4'd0;
            nfc_timer      <= 24'd0;
        end else begin
            nfc_d <= btns_db[7];
            if (nfc_tap) begin
                nfc_coins_left <= NFC_COINS_PER_TAP;
                nfc_timer      <= 24'd0;
            end else if (nfc_coins_left != 4'd0) begin
                if (nfc_timer == 24'd2700000 - 24'd1) begin
                    nfc_coins_left <= nfc_coins_left - 4'd1;
                    nfc_timer      <= 24'd0;
                end else begin
                    nfc_timer <= nfc_timer + 24'd1;
                end
            end
        end
    end

    wire nfc_coin1 = (nfc_coins_left != 4'd0) && (nfc_timer < 24'd1350000);

    wire ctrl_left   = btns_db[0];
    wire ctrl_right  = btns_db[1];
    wire ctrl_fire   = btns_db[2];
    wire ctrl_start1 = btns_db[3] || seq_start1;
    wire ctrl_start2 = btns_db[10];
    wire ctrl_coin1  = btns_db[4] || nfc_coin1 || seq_coin1;
    // 3-position cabinet VOL switch (LOW / MED / HIGH) on two active-low
    // lines. Confirmed by the team: when neither line is grounded the switch
    // sits in the middle position = MEDIUM volume. Each extreme grounds
    // exactly one line; which of A/B is LOW vs HIGH is still unconfirmed
    // (trace open item) — swap the two equations after the bench test if
    // positions come out reversed. The both-grounded combination is treated
    // as MEDIUM defensively. Reserved for digital volume control. The current I2S transmitter
    // sends the unscaled PCM sample.
    wire ctrl_vol_a = btns_db[9];   // IDC 37
    wire ctrl_vol_b = btns_db[8];   // IDC 38
    wire ctrl_vol_low  =  ctrl_vol_a && !ctrl_vol_b;
    wire ctrl_vol_med  = !ctrl_vol_a && !ctrl_vol_b;
    wire ctrl_vol_high = !ctrl_vol_a &&  ctrl_vol_b;
    wire soft_reset  = btns_db[5];

    // -------------------------------------------------------------------------
    // Physical DIP switches (2x8, active-low)
    //   Double-synchronized into the pixel domain, inverted (ON = 1), then
    //   latched while the core is in reset: flips only apply after power-on or
    //   Soft Reset (S1), never mid-game.
    //   NOTE: the port names follow the FPGA core, not the original board
    //   silk: dip_a = original DIPSW B (difficulty/demo sound/freeze/rack
    //   test/cabinet), dip_b = original DIPSW A (coinage/bonus/lives).
    //   Switch-by-switch settings: docs/handbook.md#section-dip-switches
    //   Factory defaults: dip_a = 8'hF4 (B: Medium, attract sound on,
    //   normal, upright), dip_b = 8'h97 (A: 1 coin 1 play, bonus 20K/70K,
    //   3 fighters).
    // -------------------------------------------------------------------------
    reg [7:0] dip_a_s0, dip_a_s1, dip_b_s0, dip_b_s1;
    reg [7:0] dip_a_l, dip_b_l;

    always @(posedge pixel_clk) begin
        dip_a_s0 <= dip_a_n;
        dip_a_s1 <= dip_a_s0;
        dip_b_s0 <= dip_b_n;
        dip_b_s1 <= dip_b_s0;
    end

    always @(posedge pixel_clk) begin
        if (video_reset || soft_reset) begin
            dip_a_l <= ~dip_a_s1;
            dip_b_l <= ~dip_b_s1;
        end
    end

    // -------------------------------------------------------------------------
    // Frame-Locked Galaga Clock Generation (exact 512/2275 of 27 MHz)
    //   video_clk = 6.07648 MHz (384 * 264 = 101,376 cycles per HDMI frame)
    //   cpu_clk   = 3.03824 MHz (192 * 264 =  50,688 cycles per HDMI frame)
    // Released at HDMI (x=0, y=14) so Galaga's raster stays 1.0..2.3 lines
    // ahead of HDMI active video (y=16..463) with zero drift or tearing.
    // -------------------------------------------------------------------------
    reg        galaga_sync_run = 1'b0;
    reg [11:0] nco_acc         = 12'd0;
    reg        video_clk_raw   = 1'b0;
    reg        cpu_clk_raw     = 1'b0;

    wire [12:0] nco_next = {1'b0, nco_acc} + 13'd1024;

    always @(posedge pixel_clk) begin
        if (video_reset || soft_reset) begin
            galaga_sync_run <= 1'b0;
            nco_acc         <= 12'd0;
            video_clk_raw   <= 1'b0;
            cpu_clk_raw     <= 1'b0;
        end else if (!galaga_sync_run) begin
            if (pixel_x == 12'd0 && pixel_y == 11'd14) begin
                galaga_sync_run <= 1'b1;
                nco_acc         <= 12'd0;
                video_clk_raw   <= 1'b0;
                cpu_clk_raw     <= 1'b0;
            end
        end else begin
            if (nco_next >= 13'd2275) begin
                nco_acc       <= nco_next[11:0] - 12'd2275;
                video_clk_raw <= ~video_clk_raw;
                if (!video_clk_raw)
                    cpu_clk_raw <= ~cpu_clk_raw;
            end else begin
                nco_acc <= nco_next[11:0];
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
    wire [7:0]         fb_wr_y;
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
        .SOUND_PROM(SOUND_PROM)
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
        .stat_vblank(core_vblank),
        .stat_star_en(),
        .stat_credits_bcd()
    );

    // -------------------------------------------------------------------------
    // 4-Line Ring Buffer, Palette, and 50% CRT Scanlines
    // -------------------------------------------------------------------------
    wire        vp_active;
    wire [8:0]  vp_native_x;
    wire [7:0]  vp_native_y;
    wire [6:0]  fb_rd_code;
    wire [23:0] pal_rgb;
    reg         vp_active_d;
    reg         scanline_d;

    rotated_viewport viewport (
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
        .wr_y(fb_wr_y),
        .wr_data(fb_wr_code),
        .rd_clk(pixel_clk),
        .rd_x(vp_native_x),
        .rd_y(vp_native_y),
        .rd_data(fb_rd_code)
    );

    galaga_palette #(
        .PALETTE_PROM(PALETTE_PROM)
    ) palette (
        .pixel_code(fb_rd_code),
        .rgb(pal_rgb)
    );

    always @(posedge pixel_clk) begin
        vp_active_d <= !video_reset && vp_active;
        scanline_d  <= pixel_y[0];
    end

    wire [23:0] scan_rgb = scanline_d
        ? {1'b0, pal_rgb[23:17], 1'b0, pal_rgb[15:9], 1'b0, pal_rgb[7:1]}
        : pal_rgb;
    assign hdmi_rgb = vp_active_d ? scan_rgb : 24'h000000;

    // -------------------------------------------------------------------------
    // Audio CDC (cpu_clk -> 27 MHz) & 48 kHz HDMI Audio Sample Generator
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

    // 27 MHz / 48 kHz = 562.5 -> alternate 562 and 563 cycles
    reg [9:0]  sample_clk_cnt;
    reg        sample_half;
    reg        audio_sample_valid_r;
    wire [9:0] sample_limit = sample_half ? 10'd562 : 10'd561;

    always @(posedge pixel_clk) begin
        if (video_reset) begin
            sample_clk_cnt       <= 10'd0;
            sample_half          <= 1'b0;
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
            if (sample_clk_cnt == sample_limit) begin
                sample_clk_cnt       <= 10'd0;
                sample_half          <= ~sample_half;
                audio_sample_valid_r <= 1'b1;
                aud_req_pix          <= ~aud_req_pix;
            end else begin
                sample_clk_cnt <= sample_clk_cnt + 10'd1;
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

    assign led_n = ~{vblank_div[5], (ctrl_coin1 || ctrl_start1 || ctrl_start2), ctrl_fire, ctrl_right, ctrl_left, pll_locked};
endmodule
