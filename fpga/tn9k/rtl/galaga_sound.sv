// Namco 3-channel Waveform Sound Generator (WSG) + 54xx SFX mixer for Galaga.
// Clocked at cpu_clk (3.072 MHz); updates phase accumulators at 96 kHz (cpu_clk / 32).
module galaga_sound #(
    parameter SOUND_PROM = ""
) (
    input  wire               cpu_clk,
    input  wire               reset_n,
    input  wire               sound_write,
    input  wire [4:0]         sound_addr,
    input  wire [3:0]         sound_data,
    input  wire signed [11:0] sfx_audio,
    output reg  signed [15:0] audio_pcm
);
    // 256 x 8-bit waveform PROM (lower 4 bits used: 8 waveforms x 32 samples)
    // Kept in LUT-ROM to preserve BSRAM headroom on GW5A-25.
    (* syn_romstyle = "logic" *) reg [7:0] wave_prom [0:255];
    initial begin
        if (SOUND_PROM != "") $readmemh(SOUND_PROM, wave_prom);
    end

    // WSG registers
    reg [19:0] freq0;
    reg [15:0] freq1, freq2;
    reg [2:0]  wave0, wave1, wave2;
    reg [3:0]  vol0, vol1, vol2;

    // 20-bit phase accumulators
    reg [19:0] acc0, acc1, acc2;
    reg [4:0]  sample_div;

    // Sample writes on negedge cpu_clk to match galaga_cpu_board peripheral timing
    always @(negedge cpu_clk or negedge reset_n) begin
        if (!reset_n) begin
            freq0 <= 20'd0;
            freq1 <= 16'd0;
            freq2 <= 16'd0;
            wave0 <= 3'd0;
            wave1 <= 3'd0;
            wave2 <= 3'd0;
            vol0  <= 4'd0;
            vol1  <= 4'd0;
            vol2  <= 4'd0;
        end else if (sound_write) begin
            case (sound_addr)
                5'h05: wave0        <= sound_data[2:0];
                5'h0A: wave1        <= sound_data[2:0];
                5'h0F: wave2        <= sound_data[2:0];
                5'h10: freq0[3:0]   <= sound_data;
                5'h11: freq0[7:4]   <= sound_data;
                5'h12: freq0[11:8]  <= sound_data;
                5'h13: freq0[15:12] <= sound_data;
                5'h14: freq0[19:16] <= sound_data;
                5'h15: vol0         <= sound_data;
                5'h16: freq1[3:0]   <= sound_data;
                5'h17: freq1[7:4]   <= sound_data;
                5'h18: freq1[11:8]  <= sound_data;
                5'h19: freq1[15:12] <= sound_data;
                5'h1A: vol1         <= sound_data;
                5'h1B: freq2[3:0]   <= sound_data;
                5'h1C: freq2[7:4]   <= sound_data;
                5'h1D: freq2[11:8]  <= sound_data;
                5'h1E: freq2[15:12] <= sound_data;
                5'h1F: vol2         <= sound_data;
                default: ;
            endcase
        end
    end

    // Time-multiplexed combinational PROM lookup (LUT-ROM, saves 1 BSRAM) + shared DSP MAC
    reg [7:0]         prom_addr;
    reg [3:0]         cur_vol;
    reg signed [10:0] wsg_acc;

    always @* begin
        case (sample_div[1:0])
            2'd1:    begin prom_addr = {wave0, acc0[19:15]}; cur_vol = vol0; end
            2'd2:    begin prom_addr = {wave1, acc1[19:15]}; cur_vol = vol1; end
            2'd3:    begin prom_addr = {wave2, acc2[19:15]}; cur_vol = vol2; end
            default: begin prom_addr = 8'd0;                 cur_vol = 4'd0; end
        endcase
    end

    wire [3:0]        prom_val      = wave_prom[prom_addr][3:0];
    wire signed [4:0] sample_signed = $signed({1'b0, prom_val}) - 5'sd8;
    wire signed [4:0] cur_vol_s     = {1'b0, cur_vol};
    (* syn_multstyle = "dsp" *) wire signed [9:0] voice_prod = sample_signed * cur_vol_s;

    // 1-pole IIR low-pass smoothing filter on WSG only (y[n] = (3*y[n-1] + x[n]) / 4),
    // then sum with already-bandpass-filtered 54xx SFX and saturate to 16-bit signed.
    reg  signed [15:0] wsg_filt;
    wire signed [15:0] wsg_scaled = {wsg_acc, 5'd0};
    (* syn_multstyle = "dsp" *) wire signed [17:0] filt_prev = wsg_filt * 3'sd3;
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [17:0] filt_next = filt_prev + {{2{wsg_scaled[15]}}, wsg_scaled};
    /* verilator lint_on UNUSEDSIGNAL */
    wire signed [16:0] pcm_sum   = {wsg_filt[15], wsg_filt} + {{3{sfx_audio[11]}}, sfx_audio, 2'd0};
    wire signed [15:0] pcm_sat   = (pcm_sum > 17'sd32767)  ?  16'sd32767 :
                                   (pcm_sum < -17'sd32768) ? -16'sd32768 :
                                   pcm_sum[15:0];

    always @(posedge cpu_clk or negedge reset_n) begin
        if (!reset_n) begin
            sample_div <= 5'd0;
            acc0       <= 20'd0;
            acc1       <= 20'd0;
            acc2       <= 20'd0;
            wsg_acc    <= 11'sd0;
            wsg_filt   <= 16'sd0;
            audio_pcm  <= 16'sd0;
        end else begin
            sample_div <= sample_div + 5'd1;

            case (sample_div)
                5'd0: begin
                    acc0    <= acc0 + freq0;
                    acc1    <= acc1 + {freq1, 4'd0};
                    acc2    <= acc2 + {freq2, 4'd0};
                    wsg_acc <= 11'sd0;
                end
                5'd1, 5'd2, 5'd3: begin
                    wsg_acc <= wsg_acc + {{1{voice_prod[9]}}, voice_prod};
                end
                5'd4: begin
                    wsg_filt <= filt_next[17:2];
                end
                5'd5: begin
                    audio_pcm <= pcm_sat;
                end
                default: ;
            endcase
        end
    end
endmodule
