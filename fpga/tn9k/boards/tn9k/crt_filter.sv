// Seven pixel clocks from the first read slot to the first filtered pixel.
// The line phase is constant across the viewport and both horizontal margins.
module crt_filter (
    input  wire        pixel_clk,
    input  wire        reset,
    input  wire        active,
    input  wire        vertical_tap,
    input  wire        load_pixel,
    input  wire        scanline,
    input  wire [23:0] rgb_in,
    output wire [23:0] rgb_out
);
    // Q0.8 beam intensity. The surrounding glow adds back some brightness.
    localparam [7:0] BRIGHT_GAIN = 8'd230, DARK_GAIN = 8'd140;
    reg [7:0] gain;
    reg adjacent_valid;
    reg [6:0] valid;
    always @(posedge pixel_clk) begin
        gain <= scanline ? DARK_GAIN : BRIGHT_GAIN;
        adjacent_valid <= vertical_tap;
        valid <= reset ? 7'd0 : {valid[5:0], active};
    end

    for (genvar c = 0; c < 3; c++) begin : color
        wire [7:0] sample = rgb_in[8*c +: 8];
        reg [3:0] adjacent_row, vertical;
        reg [7:0] beam;

        // Capture the adjacent row first, then hold both samples for three
        // output pixels. Pad the horizontal filter with black at each edge.
        always @(posedge pixel_clk) begin
            adjacent_row <= sample[7:4];
            if (!valid[0]) begin
                beam <= 8'd0;
                vertical <= 4'd0;
            end else if (load_pixel) begin
                beam <= sample;
                vertical <= adjacent_valid ? adjacent_row : 4'd0;
            end
        end

        // A symmetric five-pixel window gives a short, color-preserving
        // halo. Retain only the bits needed for the outer weights.
        reg [7:0] right, center;
        reg [3:0] left;
        reg [2:0] far_left;
        reg [3:0] vertical_d, vertical_center;
        always @(posedge pixel_clk) begin
            right <= beam;
            center <= right;
            left <= center[7:4];
            far_left <= left[3:1];
            vertical_d <= vertical;
            vertical_center <= vertical_d;
        end

        // Weight immediate neighbors by 1/16, outer neighbors by 1/32,
        // and the adjacent row by 1/16. Apply scanline gain to the center.
        (* syn_multstyle = "dsp" *) wire [15:0] product = center * gain;
        reg [7:0] intensity, intensity_d;
        reg [4:0] near_sum, outer_sum;
        reg [5:0] glow;
        reg [8:0] total;
        always @(posedge pixel_clk) begin
            intensity <= product[15:8];
            near_sum <= {1'b0, left} + {1'b0, right[7:4]};
            outer_sum <= {2'b0, far_left} + {2'b0, beam[7:5]} + {1'b0, vertical_center};
            intensity_d <= intensity;
            glow <= {1'b0, near_sum} + {1'b0, outer_sum};
            total <= {1'b0, intensity_d} + {3'b0, glow};
        end

        assign rgb_out[8*c +: 8] = !valid[6] ? 8'd0 : total[8] ? 8'hff : total[7:0];
    end
endmodule
