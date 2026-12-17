`timescale 1ns/1ps
module direct_dip_reader_tb;
    reg clk = 0, reset = 1;
    reg [7:0] swa_n, swb_n;
    wire [7:0] swa_switches, swb_switches;
    wire done;
    direct_dip_reader dut (.*);
    always #5 clk = ~clk;

    task automatic check_switches(input [15:0] settings);
        begin
            reset = 1;
            {swb_n, swa_n} = ~settings;
            @(negedge clk);
            if (done !== 0) $fatal(1, "Reset did not rearm capture");
            reset = 0;
            repeat (3) @(negedge clk);
            if (done !== 1 || {swb_switches, swa_switches} !== settings)
                $fatal(1, "Incorrect switch capture %h", settings);
            {swb_n, swa_n} = settings;
            repeat (5) @(negedge clk);
            if (done !== 1 || {swb_switches, swa_switches} !== settings)
                $fatal(1, "DIP changed without reset");
        end
    endtask

    initial begin
        check_switches(16'hF497);
        check_switches(16'h0000);
        check_switches(16'hFFFF);
        for (integer i = 0; i < 16; i = i + 1)
            check_switches(16'h0001 << i);
        $display("PASS direct DIP capture and reset");
        $finish;
    end
endmodule
