`timescale 1ns/1ps

// Verify the shared filter finishes before the mixer takes each sample.
// Drive the three DACs directly so this test needs no game ROMs.
module galaga_audio_tb;
    reg clk = 0;
    reg reset_n = 1;
    reg [3:0] high_dac;
    reg [7:0] mid_low_dac;
    wire signed [11:0] sfx;
    wire signed [15:0] pcm;
    always #5 clk = ~clk;

    galaga_54xx effects (
        .cpu_clk(clk), .reset_n(reset_n), .irq(1'b0),
        .cmd_data(8'd0), .sfx_audio(sfx)
    );
    galaga_sound mixer (
        .cpu_clk(clk), .reset_n(reset_n), .sound_write(1'b0),
        .sound_addr(5'd0), .sound_data(4'd0), .sfx_audio(sfx), .audio_pcm(pcm)
    );

    task automatic check_sample(input [11:0] dac, input signed [15:0] expected);
        begin
            // Capture at count 63, then change the live DACs during the sweep.
            while (effects.filt_div != 6'd63) @(negedge clk);
            {high_dac, mid_low_dac} = dac;
            @(negedge clk);
            {high_dac, mid_low_dac} = ~dac;
            repeat (6) @(negedge clk);
            if (pcm !== expected)
                $fatal(1, "DAC %h produced %0d, expected %0d", dac, pcm, expected);
        end
    endtask

    initial begin
        for (integer i = 0; i < 256; i++)
            mixer.wave_prom[i] = 8'd8;
        force effects.mcu_r1 = high_dac;
        force effects.mcu_o = mid_low_dac;
        #1 reset_n = 0;
        @(negedge clk);
        reset_n = 1;

        // Q2.16 reference response to positive, negative and mixed steps.
        check_sample(12'hfff, 144);
        check_sample(12'h000, 96);
        check_sample(12'h08f, -188);
        check_sample(12'hfff, -92);
        check_sample(12'h888, 100);
        check_sample(12'h888, 124);
        check_sample(12'h888, 144);
        check_sample(12'h888, 156);
        $display("PASS: simultaneous DAC capture, filter history and PCM timing");
        $finish;
    end

    initial #10000 $fatal(1, "Audio simulation timed out");
endmodule
