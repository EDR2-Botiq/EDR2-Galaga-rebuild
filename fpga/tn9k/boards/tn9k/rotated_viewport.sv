module rotated_viewport (
    input  wire        pixel_clk,
    input  wire        video_reset,
    input  wire [11:0] pixel_x,
    input  wire [10:0] pixel_y,
    output wire        active,
    output reg  [8:0]  native_x,
    output reg  [7:0]  native_y
);
    // Center the 288x224 scan-order image at 3x scale (864x672).
    // Fetch one pixel early for the registered palette input.
    localparam [11:0] LEFT = 12'd207, RIGHT = 12'd1071;
    localparam [10:0] TOP = 11'd24, BOTTOM = 11'd696;
    wire x_active = pixel_x >= LEFT && pixel_x < RIGHT;
    wire y_active = pixel_y >= TOP && pixel_y < BOTTOM;
    assign active = x_active && y_active;

    reg [1:0] x_repeat, y_repeat;
    reg reset_row, advance_row;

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
