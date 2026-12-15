module rotated_viewport (
    input  wire [11:0] pixel_x,
    input  wire [10:0] pixel_y,
    output wire        active,
    output wire [8:0]  native_x,
    output wire [7:0]  native_y
);
    // Center the 288x224 scan-order image, doubled to 576x448, in 720x480.
    localparam [11:0] LEFT = 12'd72, RIGHT = 12'd648;
    localparam [10:0] TOP = 11'd16, BOTTOM = 11'd464;
    assign active = pixel_x >= LEFT && pixel_x < RIGHT && pixel_y >= TOP && pixel_y < BOTTOM;
    assign native_x = active ? (pixel_x[9:1] - 9'd36) : 9'd0;
    assign native_y = active ? (pixel_y[8:1] - 8'd8)  : 8'd0;
endmodule
