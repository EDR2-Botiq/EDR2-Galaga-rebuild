// Implementation of HDMI packet ECC calculation.
// By Sameer Puri https://github.com/sameer

module packet_assembler (
    input logic clk_pixel,
    input logic reset,
    input logic data_island_period,
    input logic [23:0] header, // See Table 5-8 Packet Types
    input logic [55:0] sub [3:0],
    output logic [8:0] packet_data, // See Figure 5-4 Data Island Packet and ECC Structure
    output logic [4:0] counter
);

// 32 pixel wrap-around counter. See Section 5.2.3.4 for further information.
always_ff @(posedge clk_pixel)
begin
    if (reset)
        counter <= 5'd0;
    else if (data_island_period)
        counter <= counter + 5'd1;
end
// Pipeline the packet bit selection. Each lane selects one bit per eight-bit
// group before the register, then selects the group and appends ECC.
logic [4:0] counter_d;
logic island_d;
logic [7:0] parity [4:0];

always_ff @(posedge clk_pixel) begin
    if (reset) begin
        counter_d <= 5'd0;
        island_d <= 1'b0;
    end else begin
        counter_d <= counter;
        island_d <= data_island_period;
    end
end

function automatic [7:0] next_ecc(input logic [7:0] ecc, input logic payload_bit);
    next_ecc = (ecc >> 1) ^ ((ecc[0] ^ payload_bit) ? 8'b10000011 : 8'd0);
endfunction

wire [8:0] payload_bits;
for (genvar lane = 0; lane < 9; lane++) begin : packet_lane
    wire [31:0] payload;
    if (lane == 0)
        assign payload = {8'd0, header};
    else begin
        for (genvar bit_index = 0; bit_index < 28; bit_index++) begin : lane_bit
            assign payload[bit_index] = sub[(lane - 1) % 4][2 * bit_index + (lane - 1) / 4];
        end
        assign payload[31:28] = 4'd0;
    end

    logic [3:0] group_bits;
    for (genvar group = 0; group < 4; group++) begin : bit_group
        wire [7:0] group_payload = payload[8 * group +: 8];
        always_ff @(posedge clk_pixel)
            group_bits[group] <= group_payload[counter[2:0]];
    end
    assign payload_bits[lane] = group_bits[counter_d[4:3]];
end

assign packet_data[0] = counter_d < 5'd24 ? payload_bits[0] : parity[4][counter_d[2:0]];
always_ff @(posedge clk_pixel) begin
    if (reset || !island_d || counter_d == 5'd31)
        parity[4] <= 8'd0;
    else if (counter_d < 5'd24)
        parity[4] <= next_ecc(parity[4], payload_bits[0]);
end

for (genvar channel = 0; channel < 4; channel++) begin : packet_ecc
    wire [7:0] ecc = parity[channel];
    wire [2:0] ecc_index = {counter_d[1:0], 1'b0};
    wire [7:0] ecc_first = next_ecc(ecc, payload_bits[channel + 1]);

    assign packet_data[channel + 1] = counter_d < 5'd28 ? payload_bits[channel + 1] : ecc[ecc_index];
    assign packet_data[channel + 5] = counter_d < 5'd28 ? payload_bits[channel + 5] : ecc[ecc_index + 3'd1];

    always_ff @(posedge clk_pixel) begin
        if (reset || !island_d || counter_d == 5'd31)
            parity[channel] <= 8'd0;
        else if (counter_d < 5'd28)
            parity[channel] <= next_ecc(ecc_first, payload_bits[channel + 5]);
    end
end

endmodule
