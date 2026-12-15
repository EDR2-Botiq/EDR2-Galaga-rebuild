// Namco 3-channel Waveform Sound Generator (WSG) + 54xx SFX mixer for Galaga.
// Updates phase accumulators at cpu_clk / 32.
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
    // Kept in LUT-ROM to preserve BSRAM headroom.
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
    reg signed [9:0]  wsg_acc;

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

    // Three voices at [-8,7] * [0,15] sum to [-360,315]. After scaling
    // and smoothing, WSG stays in [-11520,10080]. Even with 12-bit SFX
    // at 4x gain the mix fits signed 16 bits.
    reg signed [15:0] wsg_filt;
    wire signed [15:0] wsg_scaled = {wsg_acc[9], wsg_acc, 5'd0};
    wire signed [15:0] filt_delta = wsg_scaled - wsg_filt;
    wire signed [15:0] sfx_scaled = {{2{sfx_audio[11]}}, sfx_audio, 2'd0};

    always @(posedge cpu_clk or negedge reset_n) begin
        if (!reset_n) begin
            sample_div <= 5'd0;
            acc0       <= 20'd0;
            acc1       <= 20'd0;
            acc2       <= 20'd0;
            wsg_acc    <= 10'sd0;
            wsg_filt   <= 16'sd0;
            audio_pcm  <= 16'sd0;
        end else begin
            sample_div <= sample_div + 5'd1;

            case (sample_div)
                5'd0: begin
                    acc0    <= acc0 + freq0;
                    acc1    <= acc1 + {freq1, 4'd0};
                    acc2    <= acc2 + {freq2, 4'd0};
                    wsg_acc <= 10'sd0;
                end
                5'd1, 5'd2, 5'd3: begin
                    wsg_acc <= wsg_acc + voice_prod;
                end
                5'd4: begin
                    // Equivalent to floor((3 * previous + sample) / 4).
                    wsg_filt <= wsg_filt + (filt_delta >>> 2);
                end
                5'd5: begin
                    audio_pcm <= wsg_filt + sfx_scaled;
                end
                default: ;
            endcase
        end
    end
endmodule
