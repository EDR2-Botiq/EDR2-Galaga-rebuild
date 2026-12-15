module rotated_viewport #(
    parameter integer FETCH_LEAD = 1
) (
    input  wire        pixel_clk,
    input  wire        video_reset,
    input  wire [11:0] pixel_x,
    input  wire [10:0] pixel_y,
    output wire        active,
    output reg  [8:0]  native_x,
    output reg  [7:0]  native_y,
    output wire [3:0]  read_row,
    output wire        vertical_tap,
    output wire        load_pixel,
    output wire        scanline
);
    // Center the 288x224 scan-order image at 3x scale (864x672).
    localparam [11:0] LEFT = 12'd208 - FETCH_LEAD, RIGHT = LEFT + 12'd864;
    localparam [10:0] TOP = 11'd24, BOTTOM = 11'd696;
    wire x_active = pixel_x >= LEFT && pixel_x < RIGHT;
    wire y_active = pixel_y >= TOP && pixel_y < BOTTOM;
    assign active = x_active && y_active;

    reg [1:0] x_repeat, y_repeat;
    reg reset_row, advance_row;

    // Use the first of three read slots for the adjacent row. The middle
    // slot supplies the main pixel. Never wrap across the image edges.
    wire above = y_repeat == 0 && native_y != 0;
    wire below = y_repeat == 2 && native_y != 223;
    // Prepare the alternate address during the left border. Only the
    // horizontal repeat counter needs to select the RAM address at speed.
    reg [3:0] alternate_row;
    reg has_neighbor;
    always @(posedge pixel_clk) begin
        has_neighbor <= above || below;
        alternate_row <= native_y[3:0] + (above ? 4'hf : below ? 4'd1 : 4'd0);
    end
    assign vertical_tap = active && x_repeat == 0 && has_neighbor;
    assign read_row = x_repeat == 0 ? alternate_row : native_y[3:0];
    assign load_pixel = active && x_repeat == 1;
    assign scanline = y_repeat == 2;

    // Repeat each source pixel and line three times without a pixel-rate divider.
    always @(posedge pixel_clk) begin
        if (video_reset || pixel_x == LEFT - 1'b1) begin
            native_x <= 9'd0;
            x_repeat <= 2'd0;
        end else if (x_active) begin
            x_repeat <= x_repeat == 2'd2 ? 2'd0 : x_repeat + 1'b1;
            if (x_repeat == 2'd2)
                native_x <= native_x + 1'b1;
        end

        // Update the row while the raster is still in the left border.
        reset_row <= pixel_x == 0 && pixel_y == TOP;
        advance_row <= pixel_x == 0 && y_active;
        if (video_reset || reset_row) begin
            native_y <= 8'd0;
            y_repeat <= 2'd0;
        end else if (advance_row) begin
            y_repeat <= y_repeat == 2'd2 ? 2'd0 : y_repeat + 1'b1;
            if (y_repeat == 2'd2)
                native_y <= native_y + 1'b1;
        end
    end
endmodule
