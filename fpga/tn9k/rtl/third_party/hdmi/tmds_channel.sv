// Implementation of HDMI Spec v1.4a Section 5.4: Encoding, Section 5.2.2.1: Video Guard Band, Section 5.2.3.3: Data Island Guard Bands.
// By Sameer Puri https://github.com/sameer

module tmds_channel
#(
    // TMDS Channel number.
    // There are only 3 possible channel numbers in HDMI 1.4a: 0, 1, 2.
    parameter int CN = 0
)
(
    input logic clk_pixel,
    input logic [7:0] video_data,
    input logic [3:0] data_island_data,
    input logic [1:0] control_data,
    input logic [2:0] mode,  // Mode select (0 = control, 1 = video, 2 = video guard, 3 = island, 4 = island guard)
    output logic [9:0] tmds
);

function automatic [3:0] ones_in_byte(input logic [7:0] value);
    logic [2:0] low, high;
    begin
        low  = ({1'b0, value[0]} + {1'b0, value[1]}) + ({1'b0, value[2]} + {1'b0, value[3]});
        high = ({1'b0, value[4]} + {1'b0, value[5]}) + ({1'b0, value[6]} + {1'b0, value[7]});
        ones_in_byte = {1'b0, low} + {1'b0, high};
    end
endfunction

// Reduce transitions, then count the resulting bits in a separate cycle.
wire [3:0] input_ones = ones_in_byte(video_data);
wire use_xnor = input_ones > 4 || (input_ones == 4 && !video_data[0]);
logic [8:0] transition_word, qm_stage1, qm_stage2;
logic [2:0] mode_stage1 = 3'd0, mode_stage2 = 3'd0;
logic [1:0] control_stage1, control_stage2;
logic [3:0] island_stage1, island_stage2;
logic balance_zero, balance_negative;
logic signed [3:0] delta_inverted, delta_normal;

assign transition_word[8] = !use_xnor;
for (genvar bit_index = 0; bit_index < 8; bit_index++) begin : prefix
    // XNOR complements the odd prefix positions only.
    assign transition_word[bit_index] = (^video_data[bit_index:0]) ^ (use_xnor && (bit_index % 2 != 0));
end

wire [3:0] encoded_ones = ones_in_byte(qm_stage1[7:0]);

always_ff @(posedge clk_pixel) begin
    qm_stage1 <= transition_word;
    mode_stage1 <= mode;
    control_stage1 <= control_data;
    island_stage1 <= data_island_data;

    qm_stage2 <= qm_stage1;
    mode_stage2 <= mode_stage1;
    control_stage2 <= control_stage1;
    island_stage2 <= island_stage1;
    balance_zero <= encoded_ones == 4;
    balance_negative <= encoded_ones < 4;
    // Running disparity is measured in pairs of bits.
    delta_inverted <= 4'sd4 - $signed(encoded_ones) + $signed({3'b0, qm_stage1[8]});
    delta_normal <= $signed(encoded_ones) - 4'sd4 - $signed({3'b0, !qm_stage1[8]});
end

logic signed [3:0] disparity = 4'sd0;
wire invert_word = (disparity == 0 || balance_zero) ? !qm_stage2[8] :
                   (disparity[3] == balance_negative);
wire [9:0] video_coding = {invert_word, qm_stage2[8], qm_stage2[7:0] ^ {8{invert_word}}};

always_ff @(posedge clk_pixel)
    disparity <= mode_stage2 != 3'd1 ? 4'sd0 :
                 (invert_word ? disparity + delta_inverted : disparity + delta_normal);

// See Section 5.4.2
logic [9:0] control_coding;
always_comb
begin
    unique case(control_stage2)
        2'b00: control_coding = 10'b1101010100;
        2'b01: control_coding = 10'b0010101011;
        2'b10: control_coding = 10'b0101010100;
        2'b11: control_coding = 10'b1010101011;
    endcase
end

// See Section 5.4.3
logic [9:0] terc4_coding;
always_comb
begin
    unique case(island_stage2)
        4'b0000 : terc4_coding = 10'b1010011100;
        4'b0001 : terc4_coding = 10'b1001100011;
        4'b0010 : terc4_coding = 10'b1011100100;
        4'b0011 : terc4_coding = 10'b1011100010;
        4'b0100 : terc4_coding = 10'b0101110001;
        4'b0101 : terc4_coding = 10'b0100011110;
        4'b0110 : terc4_coding = 10'b0110001110;
        4'b0111 : terc4_coding = 10'b0100111100;
        4'b1000 : terc4_coding = 10'b1011001100;
        4'b1001 : terc4_coding = 10'b0100111001;
        4'b1010 : terc4_coding = 10'b0110011100;
        4'b1011 : terc4_coding = 10'b1011000110;
        4'b1100 : terc4_coding = 10'b1010001110;
        4'b1101 : terc4_coding = 10'b1001110001;
        4'b1110 : terc4_coding = 10'b0101100011;
        4'b1111 : terc4_coding = 10'b1011000011;
    endcase
end

// See Section 5.2.2.1
logic [9:0] video_guard_band;
generate
    if (CN == 0 || CN == 2)
        assign video_guard_band = 10'b1011001100;
    else
        assign video_guard_band = 10'b0100110011;
endgenerate

// See Section 5.2.3.3
logic [9:0] data_guard_band;
generate
    if (CN == 1 || CN == 2)
        assign data_guard_band = 10'b0100110011;
    else
        assign data_guard_band = control_stage2 == 2'b00 ? 10'b1010001110
            : control_stage2 == 2'b01 ? 10'b1001110001
            : control_stage2 == 2'b10 ? 10'b0101100011
            : 10'b1011000011;
endgenerate

// Select the 10-bit symbol for video, control, a data island, or a guard band.
always @(posedge clk_pixel)
begin
    case (mode_stage2)
        3'd0: tmds <= control_coding;
        3'd1: tmds <= video_coding;
        3'd2: tmds <= video_guard_band;
        3'd3: tmds <= terc4_coding;
        3'd4: tmds <= data_guard_band;
    endcase
end

endmodule
