`timescale 1ns/1ps

module galaga_full_tb;
    reg video_clk = 0;
    reg cpu_clk   = 0;
    reg reset_n   = 1;

    always #5 video_clk = ~video_clk;
    always @(posedge video_clk) cpu_clk <= ~cpu_clk;

    wire               pixel_valid;
    wire [8:0]         pixel_x;
    wire [7:0]         pixel_y;
    wire [6:0]         pixel_code;
    wire [23:0]        rgb;
    wire signed [15:0] audio_pcm;

    galaga_core dut (
        .cpu_clk(cpu_clk),
        .video_clk(video_clk),
        .reset_n(reset_n),
        .dip_a(8'hF7),
        .dip_b(8'h97),
        .coin1(1'b0),
        .coin2(1'b0),
        .start1(1'b0),
        .start2(1'b0),
        .p1_left(1'b0),
        .p1_right(1'b0),
        .p1_fire(1'b0),
        .p2_left(1'b0),
        .p2_right(1'b0),
        .p2_fire(1'b0),
        .test_sw(1'b0),
        .pixel_valid(pixel_valid),
        .pixel_x(pixel_x),
        .pixel_y(pixel_y),
        .pixel_code(pixel_code),
        .audio_pcm(audio_pcm),
        .stat_vblank(),
        .stat_star_en(),
        .stat_credits_bcd()
    );

    galaga_palette pal (
        .pixel_code(pixel_code),
        .rgb(rgb)
    );

    string rom_dir;
    integer frames_to_run = 30;
    integer frames = 0;
    integer io_ctrl_writes = 0;
    integer io_reads = 0;
    integer io_nmis = 0;
    integer sound_writes = 0;
    integer non_black_pixels = 0;
    integer star_pixels = 0;
    integer sprite_pixels = 0;
    integer tile_pixels = 0;
    integer x_pixels = 0;
    reg     motion_ok = 0;
    reg     sound_ok = 0;
    reg     io_nmi_d = 1;

    initial begin
        if (!$value$plusargs("rom_dir=%s", rom_dir)) $fatal(1, "Provide +rom_dir=<hex directory>");
        if (!$value$plusargs("frames=%d", frames_to_run)) frames_to_run = 30;

        $readmemh({rom_dir, "/main.hex"},         dut.cpu_board.main_rom);
        $readmemh({rom_dir, "/motion.hex"},       dut.cpu_board.motion_rom);
        $readmemh({rom_dir, "/sound.hex"},        dut.cpu_board.sound_rom);
        $readmemh({rom_dir, "/tile_gfx.hex"},     dut.video.tile_gfx);
        $readmemh({rom_dir, "/sprite_gfx.hex"},   dut.video.sprite_gfx);
        $readmemh({rom_dir, "/tile_clut.hex"},    dut.video.tile_clut);
        $readmemh({rom_dir, "/sprite_clut.hex"},  dut.video.sprite_clut);
        $readmemh({rom_dir, "/sound_prom.hex"},   dut.sound.wave_prom);
        $readmemh({rom_dir, "/palette_prom.hex"}, pal.palette_prom);
        $readmemh({rom_dir, "/54xx.hex"},         dut.io_06xx.u_54xx.u_mcu.rom);

        #1 reset_n = 0;
        repeat (6) @(posedge cpu_clk);
        #1 reset_n = 1;
    end

    always @(negedge cpu_clk) if (reset_n) begin
        if (dut.cpu_board.watchdog_reset)
            $fatal(1, "Watchdog reset at frame %0d", frames);
        if (dut.cpu_board.bus_write && dut.cpu_board.bus_out == 8'hFF) begin
            if (dut.cpu_board.owner == 1 && dut.cpu_board.bus_addr == 16'h9100) motion_ok <= 1;
            if (dut.cpu_board.owner == 2 && dut.cpu_board.bus_addr == 16'h9101) sound_ok <= 1;
        end
        if (dut.io_write && dut.io_control) io_ctrl_writes <= io_ctrl_writes + 1;
        if (dut.io_read) io_reads <= io_reads + 1;
        if (dut.sound_write) sound_writes <= sound_writes + 1;
        io_nmi_d <= dut.io_nmi_n;
        if (io_nmi_d && !dut.io_nmi_n) io_nmis <= io_nmis + 1;

        if (dut.raster_line == 9'd224 && dut.raster_pair == 8'd0) begin
            frames = frames + 1;
            if (frames % 10 == 0)
                $display("Frame %0d: io_ctrl=%0d io_nmis=%0d io_reads=%0d snd_wr=%0d tiles=%0d spr=%0d stars=%0d",
                         frames, io_ctrl_writes, io_nmis, io_reads, sound_writes,
                         tile_pixels, sprite_pixels, star_pixels);
            if (frames >= frames_to_run) begin
                if (x_pixels != 0) $fatal(1, "Detected %0d X pixels!", x_pixels);
                if (non_black_pixels == 0) $fatal(1, "No non-black pixels rendered!");
                $display("PASS: %0d frames simulated cleanly (motion_ok=%0d sound_ok=%0d io_ctrl=%0d io_nmis=%0d io_reads=%0d snd_wr=%0d non_black=%0d)",
                         frames, motion_ok, sound_ok, io_ctrl_writes, io_nmis, io_reads, sound_writes, non_black_pixels);
                $finish;
            end
        end
    end

    always @(posedge video_clk) if (reset_n && pixel_valid) begin
        if (^rgb === 1'bx) x_pixels <= x_pixels + 1;
        if (rgb != 24'h000000) non_black_pixels <= non_black_pixels + 1;
        if (pixel_code[6] && pixel_code[5:0] != 6'd0) star_pixels <= star_pixels + 1;
        else if (!pixel_code[6] && pixel_code[4]) tile_pixels <= tile_pixels + 1;
        else if (!pixel_code[6] && !pixel_code[4]) sprite_pixels <= sprite_pixels + 1;
    end
endmodule
