// Dual-clock 4-line ring buffer bridging Galaga's 288x224 raster to 720x480p HDMI.
// Uses a single 18 Kb BSRAM (2048 x 7 bits = 4 lines x 512 slots) with zero DSPs.
// Requires Galaga's video_clk to be frame-locked to HDMI pixel_clk (512/2275 of 27 MHz)
// and released at HDMI line y=14 so the write pointer stays 1.0..2.3 lines ahead of read.
module galaga_linebuffer (
    input  wire       wr_clk,
    input  wire       wr_en,
    input  wire [8:0] wr_x,
    input  wire [7:0] wr_y,
    input  wire [6:0] wr_data,

    input  wire       rd_clk,
    input  wire [8:0] rd_x,
    input  wire [7:0] rd_y,
    output reg  [6:0] rd_data
);
    (* syn_ramstyle = "block_ram" *) reg [6:0] mem [0:2047];

    wire [10:0] wr_addr = {wr_y[1:0], wr_x};
    wire [10:0] rd_addr = {rd_y[1:0], rd_x};

    always @(posedge wr_clk) begin
        if (wr_en)
            mem[wr_addr] <= wr_data;
    end

    always @(posedge rd_clk) begin
        rd_data <= mem[rd_addr];
    end
endmodule
