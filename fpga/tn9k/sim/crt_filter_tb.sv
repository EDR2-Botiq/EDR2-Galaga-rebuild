`timescale 1ns/1ps

// Exercise the viewport and CRT pipeline with a synthetic RGB raster.
module crt_filter_tb;
    reg clk = 0, reset = 1;
    reg [11:0] x = 0;
    reg [10:0] y = 0;
    wire active, vertical, load, scanline;
    wire [8:0] native_x;
    wire [3:0] read_row;
    wire [23:0] rgb;
    reg [23:0] ram_rgb, palette_rgb;
    reg [2:0] flags_d, flags_dd;
    always #5 clk = !clk;

    rotated_viewport #(.FETCH_LEAD(8)) viewport (
        .pixel_clk(clk), .video_reset(reset), .pixel_x(x), .pixel_y(y),
        .active(active), .native_x(native_x), .native_y(), .read_row(read_row),
        .vertical_tap(vertical), .load_pixel(load), .scanline(scanline)
    );

    function automatic [23:0] pattern(input integer col, row);
        if (col < 0 || col >= 288 || row < 0 || row >= 224)
            pattern = 0;
        else if (col == 0 || col == 287 || col == 128)
            pattern = 24'hffffff;
        else if (col == 64 && row % 16 == 1)
            pattern = 24'hff0000;
        else if (col >= 160 && col < 192)
            pattern = {8'(row % 16 * 17), 8'(col), 8'hff};
        else
            pattern = 0;
    endfunction

    always @(posedge clk) begin
        ram_rgb <= pattern(native_x, read_row);
        palette_rgb <= ram_rgb;
        flags_d <= {active, vertical, load};
        flags_dd <= flags_d;
    end

    crt_filter filter (
        .pixel_clk(clk), .reset(reset), .active(flags_dd[2]),
        .vertical_tap(flags_dd[1]), .load_pixel(flags_dd[0]),
        .scanline(scanline), .rgb_in(palette_rgb), .rgb_out(rgb)
    );

    // Reference the intended screen coordinates directly, independent of
    // the shift registers and modulo-16 line buffer addresses.
    function automatic [23:0] expected(input integer px, py);
        integer value, row, phase;
        reg [23:0] taps [-2:2];
        reg [23:0] adjacent;
        begin
            expected = 0;
            if (px >= 0 && px < 864 && py >= 0 && py < 672) begin
                row = py / 3;
                phase = py % 3;
                for (integer i = -2; i <= 2; i++)
                    taps[i] = px+i < 0 ? 0 : pattern((px+i)/3, row);
                adjacent = phase == 1 ? 0 : pattern(px/3, row + phase - 1);
                for (integer c = 0; c < 24; c += 8) begin
                    value = taps[0][c +: 8] * (phase == 2 ? 140 : 230) / 256
                          + taps[-1][c +: 8] / 16 + taps[1][c +: 8] / 16
                          + taps[-2][c +: 8] / 32 + taps[2][c +: 8] / 32
                          + adjacent[c +: 8] / 16;
                    expected[c +: 8] = value > 255 ? 255 : value;
                end
            end
        end
    endfunction

    initial begin
        repeat (10) @(negedge clk);
        reset = 0;
        for (integer line = 23; line <= 696; line++) begin
            y = line;
            for (integer pixel = 0; pixel < 1650; pixel++) begin
                x = pixel;
                @(negedge clk);
                // The encoder samples RGB one clock after issuing a coordinate.
                if (rgb !== expected(pixel - 208, line - 24))
                    $fatal(1, "Pixel (%0d,%0d) got %h, expected %h",
                           pixel, line, rgb, expected(pixel - 208, line - 24));
            end
        end
        $display("PASS: CRT gain, glow, saturation, viewport alignment and black borders");
        $finish;
    end
endmodule
