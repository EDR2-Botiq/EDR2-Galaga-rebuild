`timescale 1ns/1ps

module galaga_credits_tb;
    reg clk = 0, reset_n = 0;
    reg control = 0, wr = 0, rd = 0;
    reg coin = 0, start1 = 0, start2 = 0, free_play = 0;
    reg [7:0] data;
    wire [7:0] result;
    always #5 clk = ~clk;

    galaga_io_06xx dut (
        .cpu_clk(clk), .reset_n(reset_n),
        .io_control(control), .io_read(rd), .io_write(wr),
        .io_write_data(data), .io_read_data(result), .io_nmi_n(),
        .dip_free_play(free_play), .coin1(coin), .coin2(1'b0),
        .start1(start1), .start2(start2),
        .p1_left(1'b0), .p1_right(1'b0), .p1_fire(1'b0),
        .p2_left(1'b0), .p2_right(1'b0), .p2_fire(1'b0),
        .test_sw(1'b0), .sfx_audio()
    );

    task automatic send(input bit is_control, input [7:0] value);
        control = is_control;
        data = value;
        wr = 1;
        @(posedge clk);
        wr = 0;
        control = 0;
    endtask

    task automatic enable_starts;
        send(1, 8'he1);
        send(0, 8'h02);
    endtask

    task automatic check_credits(input [7:0] expected);
        send(1, 8'hb1);
        rd = 1;
        #1;
        if (result !== expected)
            $fatal(1, "Expected credit byte %02h, got %02h", expected, result);
        repeat (3) @(posedge clk);
        rd = 0;
    endtask

    task automatic press(input [2:0] buttons);
        {start2, start1, coin} = buttons;
        repeat (6) @(posedge clk);
        {start2, start1, coin} = 0;
        repeat (6) @(posedge clk);
    endtask

    initial begin
        repeat (3) @(posedge clk);
        reset_n = 1;
        enable_starts();
        // S2 at the title screen. The first read after START must show
        // the debit immediately, or the ROM will queue spurious chimes.
        press(3'b001);
        check_credits(8'h01);
        press(3'b010);
        check_credits(8'h00);

        // During play S2 adds one credit and its delayed START is ignored.
        press(3'b001);
        check_credits(8'h01);
        press(3'b010);
        check_credits(8'h01);
        press(3'b001);
        press(3'b100);
        check_credits(8'h02);
        enable_starts();
        press(3'b100);
        check_credits(8'h00);

        free_play = 1;
        enable_starts();
        check_credits(8'ha0);
        press(3'b010);
        check_credits(8'h99);
        check_credits(8'ha0);
        press(3'b010);
        check_credits(8'ha0);
        $display("PASS: S2 credit reporting, start lockout, rearm and free play");
        $finish;
    end
endmodule
