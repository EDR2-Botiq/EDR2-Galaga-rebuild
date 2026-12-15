// Namco 54xx custom sound effects processor + Galaga discrete analog MFB
// bandpass filter bank:
//   - Fujitsu MB8844 4-bit MCU executing the 1 KiB 54xx firmware
//   - K input  <- cmd_data[7:4]
//   - R0 input <- cmd_data[3:0]
//   - OUT0 (O[3:0])  -> CH3 low-freq bandpass  (f0 = 167 Hz, Q = 2.47, Rmix = 10k)
//   - OUT1 (O[7:4])  -> CH2 mid-freq bandpass  (f0 = 450 Hz, Q = 2.12, Rmix = 33k)
//   - OUT2 (R1[3:0]) -> CH1 high-freq bandpass (f0 = 2521 Hz, Q = 1.74, Rmix = 33k)
//   - 3 MFB biquads sharing one datapath, updated at cpu_clk / 64 (~47.5 kHz) with
//     exact 10k/33k resistor mixer weights absorbed into b0 coefficients.
module galaga_54xx #(
    parameter NAMCO54_ROM = ""
) (
    input  wire               cpu_clk,
    input  wire               reset_n,
    input  wire               irq,       // Active-high pulse from 06xx on 54xx write
    input  wire [7:0]         cmd_data,
    output reg  signed [11:0] sfx_audio
);
    wire [7:0] mcu_o;
    wire [3:0] mcu_r1;

    mb8844 #(
        .ROM_FILE(NAMCO54_ROM)
    ) u_mcu (
        .clk(cpu_clk),
        .reset_n(reset_n),
        .irq(irq),
        .in_k(cmd_data[7:4]),
        .in_r0(cmd_data[3:0]),
        .out_o(mcu_o),
        .out_r1(mcu_r1)
    );

    // 4-bit DAC centered samples [-8..+7] (channel 0 = CH1 hi, 1 = CH2 mid, 2 = CH3 lo)
    wire signed [3:0] x_in [0:2];
    assign x_in[0] = {~mcu_r1[3], mcu_r1[2:0]}; // CH1: out2 (R1)
    assign x_in[1] = {~mcu_o[7],  mcu_o[6:4]};  // CH2: out1 (O[7:4])
    assign x_in[2] = {~mcu_o[3],  mcu_o[2:0]};  // CH3: out0 (O[3:0])

    reg [5:0]         filt_div;
    reg signed [3:0]  x1   [0:2];
    reg signed [3:0]  x2   [0:2];
    reg signed [17:0] y1   [0:2];
    reg signed [17:0] y2   [0:2];

    wire filt_tick = (filt_div == 6'd63);

    // Q2.16 biquad coefficients designed at 47,472.53 Hz (720p runs at 47,520 Hz),
    // with exact 10k / 33k mixer weights pre-absorbed into CH1_B0 and CH2_B0:
    //   CH1: b0 = 0.09134 * (10/33) -> 1814, -a1 = 1.73048, -a2 = -0.82956
    //   CH2: b0 = 0.02090 * (10/33) ->  415, -a1 = 1.96883, -a2 = -0.97232
    //   CH3: b0 = 0.00687 * (10/10) ->  450, -a1 = 1.99059, -a2 = -0.99107
    localparam signed [11:0]
        CH1_B0  =  12'sd1814,   CH2_B0  =  12'sd415,    CH3_B0  =  12'sd450;
    localparam signed [17:0]
        CH1_NA1 =  18'sd113409, CH1_NA2 = -18'sd54366,
        CH2_NA1 =  18'sd129029, CH2_NA2 = -18'sd63722,
        CH3_NA1 =  18'sd130455, CH3_NA2 = -18'sd64951;

    // Capture all DACs together at the end of each 64-clock period. Evaluate
    // one channel per clock on counts 0..2, then latch the sum on count 3.
    // The WSG mixer consumes the result on count 5 of the same period.
    reg signed [3:0] sample_in [0:2];
    wire [1:0] channel = filt_div < 6'd3 ? filt_div[1:0] : 2'd0;
    reg signed [11:0] b0;
    reg signed [17:0] na1, na2;
    always @* begin
        case (channel)
            2'd0:    begin b0 = CH1_B0; na1 = CH1_NA1; na2 = CH1_NA2; end
            2'd1:    begin b0 = CH2_B0; na1 = CH2_NA1; na2 = CH2_NA2; end
            default: begin b0 = CH3_B0; na1 = CH3_NA1; na2 = CH3_NA2; end
        endcase
    end

    wire signed [4:0] xdiff = $signed(sample_in[channel]) - $signed(x2[channel]);
    (* syn_multstyle = "dsp" *) wire signed [16:0] b0_p = xdiff * b0;
    (* syn_multstyle = "dsp" *) wire signed [35:0] p1 = $signed(y1[channel]) * na1;
    (* syn_multstyle = "dsp" *) wire signed [35:0] p2 = $signed(y2[channel]) * na2;

    wire signed [36:0] acc = {p1[35], p1} + {p2[35], p2} + {{8{b0_p[16]}}, b0_p, 12'd0};
    // Round toward zero to avoid fixed-point limit cycles at silence.
    wire signed [20:0] y_wide = acc[36:16] + {20'd0, (acc[36] && (acc[15:0] != 16'd0))};
    wire signed [17:0] y_next = (y_wide > 21'sd131071)  ?  18'sd131071 :
                                (y_wide < -21'sd131072) ? -18'sd131072 :
                                y_wide[17:0];

    reg signed [19:0] raw_sum;
    wire signed [19:0] mix_sum = raw_sum >>> 5;
    wire signed [11:0] mix_sat = (mix_sum > 20'sd2047)  ?  12'sd2047 :
                                 (mix_sum < -20'sd2048) ? -12'sd2048 :
                                 mix_sum[11:0];

    integer i;
    always @(posedge cpu_clk or negedge reset_n) begin
        if (!reset_n) begin
            filt_div  <= 6'd0;
            raw_sum   <= 20'sd0;
            sfx_audio <= 12'sd0;
            for (i = 0; i < 3; i = i + 1) begin
                sample_in[i] <= 4'sd0;
                x1[i] <= 4'sd0;
                x2[i] <= 4'sd0;
                y1[i] <= 18'sd0;
                y2[i] <= 18'sd0;
            end
        end else begin
            filt_div <= filt_div + 6'd1;
            if (filt_tick) begin
                raw_sum <= 20'sd0;
                for (i = 0; i < 3; i = i + 1)
                    sample_in[i] <= x_in[i];
            end else if (filt_div < 6'd3) begin
                x2[channel] <= x1[channel];
                x1[channel] <= sample_in[channel];
                y2[channel] <= y1[channel];
                y1[channel] <= y_next;
                raw_sum <= raw_sum + {{2{y_next[17]}}, y_next};
            end else if (filt_div == 6'd3) begin
                sfx_audio <= mix_sat;
            end
        end
    end
endmodule
