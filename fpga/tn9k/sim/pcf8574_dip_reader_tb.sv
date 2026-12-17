`timescale 1ns/1ps
module pcf8574_dip_reader_tb;
    reg clk = 0, reset = 1, slave_low = 0, hold_clock = 0;
    tri1 scl, sda;
    wire [7:0] swa_switches, swb_switches;
    wire done;
    assign scl = hold_clock ? 1'b0 : 1'bz;
    assign sda = slave_low ? 1'b0 : 1'bz;
    always #5 clk = !clk;
    pcf8574_dip_reader #(.QUARTER_CLOCKS(5)) dut (.*);

    task start_read;
        reset = 1;
        repeat (5) @(negedge clk);
        reset = 0;
    endtask

    task address(input [7:0] expected);
        reg [7:0] value;
        @(negedge sda);
        if (!scl) $fatal(1,"Missing START");

        for (integer i=7; i>=0; i=i-1) begin
            @(posedge scl);
            value[i] = sda;
        end
        if (value !== expected) $fatal(1,"Wrong read address %h",value);
    endtask

    task serve(input [7:0] addr, input [7:0] raw);
        address(addr);
        @(negedge scl); slave_low = 1;
        @(posedge scl);
        for (integer i=7; i>=0; i=i-1) begin
            @(negedge scl); slave_low = !raw[i];
            @(posedge scl);
        end
        @(negedge scl); slave_low = 0;
        @(posedge scl);
        if (!sda) $fatal(1,"Expected final NACK");
        @(posedge sda);
        if (!scl) $fatal(1,"STOP while SCL low");

    endtask

    // Each byte grounds just the PCF input wired to that numbered switch.
    localparam [63:0] ONE_SWITCH = 64'hFE_FB_F7_FD_DF_EF_BF_7F;
    initial begin
        for (integer sw = 0; sw < 8; sw = sw + 1) begin
            start_read();
            serve(8'h41, ONE_SWITCH[sw*8 +: 8]);
            serve(8'h43, ONE_SWITCH[sw*8 +: 8]);
            wait(done);
            if (swa_switches !== (8'h01 << sw) || swb_switches !== (8'h01 << sw))
                $fatal(1,"Wrong mapping for switch %0d", sw+1);
        end
        start_read(); serve(8'h41,8'h69); serve(8'h43,8'h81); wait(done);
        repeat (100) @(negedge clk);
        if (swa_switches !== 8'h55 || swb_switches !== 8'h7E || !scl || !sda)
            $fatal(1,"Bank order, polarity or idle latch");
        start_read(); address(8'h41); @(posedge sda); serve(8'h43,8'h33); wait(done);
        if (swa_switches !== 8'h97 || swb_switches !== 8'h63) $fatal(1,"Missing U5");
        start_read(); serve(8'h41,8'h0F); address(8'h43); wait(done);
        if (swa_switches !== 8'h0F || swb_switches !== 8'hF4) $fatal(1,"Missing U6");
        hold_clock = 1; reset = 1;
        repeat (4) @(negedge clk);
        reset = 0; wait(done); hold_clock = 0; #1;
        if (swa_switches !== 8'h97 || swb_switches !== 8'hF4 || !scl || !sda) $fatal(1,"Stuck bus");
        $display("PASS: address, byte order, manual reset, NACK and bus timeout");
        $finish;
    end
    initial #200000 $fatal(1,"Test timed out");
endmodule
