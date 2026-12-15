// Tang Nano 9K (GW1NR-LV9QN88PC6/I5) 1280x720p60 HDMI transmitter with 48 kHz PCM audio.
// Uses a single rPLL (27 MHz -> 371.25 MHz serial_clk) + CLKDIV (/5 -> 74.25 MHz pixel_clk)
// and OSER10 + ELVDS_OBUF on the onboard HDMI connector.
module tn9k_hdmi_output (
    input  wire        clk,                 // 27 MHz onboard crystal
    input  wire        reset_n,
    input  wire [23:0] rgb,
    input  wire        audio_sample_valid,
    input  wire [15:0] audio_left,
    input  wire [15:0] audio_right,
    output wire        pixel_clk,           // 74.25 MHz pixel clock
    output wire        video_reset,         // active-high synchronous to pixel_clk
    output wire [11:0] pixel_x,
    output wire [10:0] pixel_y,
    output wire        tmds_clk_p,
    output wire        tmds_clk_n,
    output wire [2:0]  tmds_data_p,
    output wire [2:0]  tmds_data_n,
    output wire        pll_locked
);
    wire serial_clk;
    wire [15:0] stereo_pcm [1:0];
    wire [9:0]  symbols    [2:0];
    wire [3:0]  serial_lane;
    wire [9:0]  lane_word  [3:0];

    // 27 MHz * 55 / 4 = 371.25 MHz serial clock (VCO = 742.5 MHz)
    rPLL #(
        .FCLKIN("27"),
        .DYN_IDIV_SEL("false"),
        .IDIV_SEL(3),
        .DYN_FBDIV_SEL("false"),
        .FBDIV_SEL(54),
        .DYN_ODIV_SEL("false"),
        .ODIV_SEL(2),
        .PSDA_SEL("0000"),
        .DYN_DA_EN("true"),
        .DUTYDA_SEL("1000"),
        .CLKOUT_FT_DIR(1'b1),
        .CLKOUTP_FT_DIR(1'b1),
        .CLKOUT_DLY_STEP(0),
        .CLKOUTP_DLY_STEP(0),
        .CLKFB_SEL("internal"),
        .CLKOUT_BYPASS("false"),
        .CLKOUTP_BYPASS("false"),
        .CLKOUTD_BYPASS("false"),
        .DYN_SDIV_SEL(2),
        .CLKOUTD_SRC("CLKOUT"),
        .CLKOUTD3_SRC("CLKOUT"),
        .DEVICE("GW1NR-9C")
    ) hdmi_pll (
        .CLKOUT(serial_clk),
        .LOCK(pll_locked),
        .CLKOUTP(),
        .CLKOUTD(),
        .CLKOUTD3(),
        .RESET(!reset_n),
        .RESET_P(1'b0),
        .CLKIN(clk),
        .CLKFB(1'b0),
        .FBDSEL(6'b0),
        .IDSEL(6'b0),
        .ODSEL(6'b0),
        .PSDA(4'b0),
        .DUTYDA(4'b0),
        .FDLY(4'b0)
    );

    wire enable_video = reset_n && pll_locked;

    CLKDIV #(
        .DIV_MODE("5"),
        .GSREN("false")
    ) pixel_divider (
        .CLKOUT(pixel_clk),
        .HCLKIN(serial_clk),
        .RESETN(enable_video),
        .CALIB(1'b1)
    );

    reg [1:0] video_ready = 2'b00;
    always @(posedge pixel_clk or negedge enable_video) begin
        if (!enable_video)
            video_ready <= 2'b00;
        else
            video_ready <= {video_ready[0], 1'b1};
    end
    assign video_reset = !video_ready[1];

    assign stereo_pcm[0] = audio_left;
    assign stereo_pcm[1] = audio_right;

    // VIC 4: 1280x720p60 (16:9) with 48 kHz 16-bit stereo PCM
    hdmi #(
        .VIDEO_ID_CODE(4),
        .VIDEO_REFRESH_RATE(60.0),
        .BIT_WIDTH(12),
        .BIT_HEIGHT(11),
        .AUDIO_RATE(48000),
        .AUDIO_BIT_WIDTH(16)
    ) encoder (
        .clk_pixel(pixel_clk),
        .audio_sample_valid(audio_sample_valid),
        .reset(video_reset),
        .rgb(rgb),
        .audio_sample_word(stereo_pcm),
        .tmds_internal(symbols),
        .cx(pixel_x),
        .cy(pixel_y),
        .frame_width(),
        .frame_height(),
        .screen_width(),
        .screen_height()
    );

    assign lane_word[0] = symbols[0];
    assign lane_word[1] = symbols[1];
    assign lane_word[2] = symbols[2];
    assign lane_word[3] = 10'b0000011111;

    genvar lane;
    generate
        for (lane = 0; lane < 4; lane = lane + 1) begin : serialize
            OSER10 #(
                .GSREN("false"),
                .LSREN("true")
            ) output_shift (
                .Q(serial_lane[lane]),
                .D0(lane_word[lane][0]),
                .D1(lane_word[lane][1]),
                .D2(lane_word[lane][2]),
                .D3(lane_word[lane][3]),
                .D4(lane_word[lane][4]),
                .D5(lane_word[lane][5]),
                .D6(lane_word[lane][6]),
                .D7(lane_word[lane][7]),
                .D8(lane_word[lane][8]),
                .D9(lane_word[lane][9]),
                .PCLK(pixel_clk),
                .FCLK(serial_clk),
                .RESET(!enable_video)
            );
        end

        for (lane = 0; lane < 3; lane = lane + 1) begin : data_pair
            ELVDS_OBUF output_pair (
                .I(serial_lane[lane]),
                .O(tmds_data_p[lane]),
                .OB(tmds_data_n[lane])
            );
        end
    endgenerate

    ELVDS_OBUF clock_pair (
        .I(serial_lane[3]),
        .O(tmds_clk_p),
        .OB(tmds_clk_n)
    );
endmodule
