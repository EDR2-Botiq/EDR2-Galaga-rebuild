`timescale 1ns/1ps

module galaga_cpu_board_tb;
    reg cpu_clk = 0;
    reg video_clk = 0;
    always #10 cpu_clk = ~cpu_clk;
    always #5 video_clk = ~video_clk;

    reg reset_n = 1;
    reg [12:0] video_addr = 0;
    wire [7:0] video_data, video_latch, io_write_data;
    wire [7:0] raster_pair;
    wire [8:0] raster_line;
    wire io_control, io_read, io_write, sound_write, periph_reset_n;
    wire [4:0] sound_addr;
    wire [3:0] sound_data;
    integer io_writes = 0, io_reads = 0, sound_writes = 0, sound_nmis = 0;
    reg saw_contention = 0;

    galaga_cpu_board dut (
        .cpu_clk(cpu_clk), .reset_n(reset_n), .dip_a(8'h04), .dip_b(8'h04),
        .io_nmi_n(1'b1), .io_read_data(8'hc3), .io_control(io_control),
        .io_read(io_read), .io_write(io_write), .io_write_data(io_write_data),
        .sound_write(sound_write), .sound_addr(sound_addr), .sound_data(sound_data),
        .video_latch(video_latch), .peripherals_reset_n(periph_reset_n),
        .video_clk(video_clk), .video_ram_addr(video_addr), .video_ram_data(video_data),
        .raster_pair(raster_pair), .raster_line(raster_line)
    );

    always @(negedge cpu_clk) begin
        if (io_write) begin
            if (!io_control || io_write_data !== 8'h01) $fatal(1, "Wrong 06xx control write");
            io_writes <= io_writes + 1;
        end
        if (io_read) begin
            if (io_control) $fatal(1, "Wrong 06xx read register");
            io_reads <= io_reads + 1;
        end
        if (sound_write) begin
            if (sound_addr !== 5'h15 || sound_data !== 4'hb) $fatal(1, "Wrong sound write");
            sound_writes <= sound_writes + 1;
        end
        if (dut.request == 3'b011 || dut.request == 3'b101 ||
            dut.request == 3'b110 || dut.request == 3'b111) saw_contention <= 1;
        if (dut.sound_nmi) begin
            if ((raster_line != 64 && raster_line != 192) || raster_pair != 0)
                $fatal(1, "Wrong sound NMI timing");
            sound_nmis <= sound_nmis + 1;
        end
    end

    task check_video_byte(input [12:0] addr, input [7:0] expected);
        begin
            @(negedge video_clk);
            video_addr = addr;
            @(negedge video_clk);
            if (video_data !== expected) $fatal(1, "RAM[%h] = %h, expected %h", addr, video_data, expected);
        end
    endtask

    initial begin
        #1 reset_n = 0;
        // Main: release both CPUs, write 06xx control, read 06xx data and DIP bits into VRAM.
        {dut.main_rom[0],dut.main_rom[1]} = 16'h3e01;
        {dut.main_rom[2],dut.main_rom[3],dut.main_rom[4]} = 24'h322368;
        {dut.main_rom[5],dut.main_rom[6],dut.main_rom[7]} = 24'h320071;
        {dut.main_rom[8],dut.main_rom[9],dut.main_rom[10]} = 24'h3a0070;
        {dut.main_rom[11],dut.main_rom[12],dut.main_rom[13]} = 24'h320080;
        {dut.main_rom[14],dut.main_rom[15],dut.main_rom[16]} = 24'h3a0268;
        {dut.main_rom[17],dut.main_rom[18],dut.main_rom[19]} = 24'h320180;
        {dut.main_rom[20],dut.main_rom[21],dut.main_rom[22]} = 24'h322068;
        {dut.main_rom[23],dut.main_rom[24],dut.main_rom[25]} = 24'h3205a0;
        // LD R,80h via A, then LD A,R. Two opcode fetches increment R.
        {dut.main_rom[26],dut.main_rom[27]} = 16'h3e80;
        {dut.main_rom[28],dut.main_rom[29]} = 16'hed4f;
        {dut.main_rom[30],dut.main_rom[31]} = 16'hed5f;
        {dut.main_rom[32],dut.main_rom[33],dut.main_rom[34]} = 24'h320280;
        dut.main_rom[35] = 8'h76;

        // Motion: write and read shared work RAM, then copy the result into the next bank.
        {dut.motion_rom[0],dut.motion_rom[1],dut.motion_rom[2]} = 24'h31ff90;
        {dut.motion_rom[3],dut.motion_rom[4]} = 16'h3e55;
        {dut.motion_rom[5],dut.motion_rom[6],dut.motion_rom[7]} = 24'h320088;
        {dut.motion_rom[8],dut.motion_rom[9],dut.motion_rom[10]} = 24'h3a0088;
        {dut.motion_rom[11],dut.motion_rom[12],dut.motion_rom[13]} = 24'h320090;
        dut.motion_rom[14] = 8'h76;

        // Sound: write shared work RAM and a sound register. The NMI handler returns immediately.
        {dut.sound_rom[0],dut.sound_rom[1],dut.sound_rom[2]} = 24'h31ff98;
        {dut.sound_rom[3],dut.sound_rom[4]} = 16'h3eab;
        {dut.sound_rom[5],dut.sound_rom[6],dut.sound_rom[7]} = 24'h320098;
        {dut.sound_rom[8],dut.sound_rom[9],dut.sound_rom[10]} = 24'h321568;
        dut.sound_rom[11] = 8'h76;
        {dut.sound_rom[12],dut.sound_rom[13],dut.sound_rom[14]} = 24'hc30b00;
        {dut.sound_rom[102],dut.sound_rom[103]} = 16'hed45;

        repeat (3) @(posedge cpu_clk);
        #1;
        if (periph_reset_n !== 0) $fatal(1, "Peripheral reset was not asserted");
        reset_n = 1;
        repeat (200) @(posedge cpu_clk);
        check_video_byte(13'h0000, 8'hc3);
        check_video_byte(13'h0001, 8'h03);
        check_video_byte(13'h0002, 8'h82);
        check_video_byte(13'h0800, 8'h55);
        check_video_byte(13'h0c00, 8'h55);
        check_video_byte(13'h1000, 8'hab);
        if (!periph_reset_n || video_latch !== 8'h20 || !saw_contention ||
            io_writes != 1 || io_reads != 1 || sound_writes != 1)
            $fatal(1, "Peripheral reset=%b latch=%h contention=%b I/O writes=%0d reads=%0d sound writes=%0d",
                   periph_reset_n, video_latch, saw_contention, io_writes, io_reads, sound_writes);

        wait (raster_line == 224);
        @(posedge cpu_clk);
        if (dut.irq_pending !== 2'b01 || sound_nmis != 2)
            $fatal(1, "Unexpected raster interrupt behavior");
        $display("PASS: ROM execution, shared arbitration, RAM, DIP, peripheral strobes, IRQ and NMI");
        $finish;
    end

    initial #1000000 $fatal(1, "CPU board simulation timed out");
endmodule
