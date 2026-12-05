`timescale 1ns/1ps

module galaga_rom_boot_tb;
    reg clk = 0;
    reg reset_n = 1;
    always #5 clk = ~clk;

    wire io_control, io_write, peripherals_reset_n;
    wire [7:0] io_write_data, raster_pair;
    wire [8:0] raster_line;
    string rom_dir;
    integer frames = 0, frames_to_run, tile_reads = 0, tile_writes = 0;
    reg motion_checksum_ok = 0;
    reg sound_checksum_ok = 0;

    galaga_cpu_board dut (
        .cpu_clk(clk), .reset_n(reset_n), .dip_a(8'hf7), .dip_b(8'h97),
        .io_nmi_n(1'b1), .io_read_data(8'hff), .io_control(io_control),
        .io_read(), .io_write(io_write), .io_write_data(io_write_data),
        .sound_write(), .sound_addr(), .sound_data(), .video_latch(),
        .peripherals_reset_n(peripherals_reset_n), .video_clk(clk),
        .video_ram_addr(13'h0000), .video_ram_data(),
        .raster_pair(raster_pair), .raster_line(raster_line)
    );

    initial begin
        if (!$value$plusargs("rom_dir=%s", rom_dir)) $fatal(1, "Provide +rom_dir=<hex directory>");
        if (!$value$plusargs("frames=%d", frames_to_run)) frames_to_run = 12;
        $readmemh({rom_dir, "/main.hex"}, dut.main_rom);
        $readmemh({rom_dir, "/motion.hex"}, dut.motion_rom);
        $readmemh({rom_dir, "/sound.hex"}, dut.sound_rom);
        #1 reset_n = 0;
        repeat (3) @(posedge clk);
        #1 reset_n = 1;
    end

    always @(negedge clk) if (reset_n) begin
        if (dut.watchdog_reset) $fatal(1, "Watchdog reset during ROM boot");
        if (dut.tile_select && dut.bus_read) tile_reads <= tile_reads + 1;
        if (dut.tile_select && dut.bus_write) tile_writes <= tile_writes + 1;
        if (dut.bus_write && dut.bus_out == 8'hff) begin
            if (dut.owner == 1 && dut.bus_addr == 16'h9100) motion_checksum_ok <= 1;
            if (dut.owner == 2 && dut.bus_addr == 16'h9101) sound_checksum_ok <= 1;
        end
        if (io_write && io_control && io_write_data[7:5] != 0) begin
            if (!peripherals_reset_n || !motion_checksum_ok || !sound_checksum_ok)
                $fatal(1, "06xx transfer started before the secondary ROM checksums completed");
            $display("PASS: motion and sound ROM checksums completed, first 06xx transfer %02h at frame %0d",
                     io_write_data, frames);
            $finish;
        end
        if (raster_line == 224 && raster_pair == 0) begin
            frames = frames + 1;
            if (frames % 20 == 0) $display("ROM boot reached frame %0d", frames);
            if (frames == frames_to_run) begin
                if (tile_reads == 0 || tile_writes == 0) $fatal(1, "ROM did not exercise tile RAM");
                $display("PASS: %0d frames of early boot, %0d tile RAM writes and %0d reads, no watchdog reset",
                         frames, tile_writes, tile_reads);
                $display("06xx transfer checkpoint not reached in this run");
                $finish;
            end
        end
    end
endmodule
