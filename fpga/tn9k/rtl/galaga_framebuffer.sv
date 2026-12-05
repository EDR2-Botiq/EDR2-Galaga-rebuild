// Dual-clock 288x224 framebuffer bridging Galaga's 6.144 MHz raster (60.606 Hz)
// to the 27 MHz HDMI 480p output (59.94 Hz). Stores 7-bit pixel codes (28 BSRAMs).
// Address generation (y * 288 + x) is offloaded to hard DSP MAC slices.
module galaga_framebuffer (
    input  wire        wr_clk,
    input  wire        wr_en,
    input  wire [8:0]  wr_x,
    input  wire [7:0]  wr_y,
    input  wire [6:0]  wr_data,

    input  wire        rd_clk,
    input  wire [8:0]  rd_x,
    input  wire [7:0]  rd_y,
    output reg  [6:0]  rd_data
);
    // 288 * 224 = 64512 entries (< 65536)
    (* syn_ramstyle = "block_ram" *) reg [6:0] mem [0:65535];

    (* syn_multstyle = "dsp" *) wire [16:0] wr_mul = wr_y * 9'd288;
    (* syn_multstyle = "dsp" *) wire [16:0] rd_mul = rd_y * 9'd288;
    wire [15:0] wr_addr = wr_mul[15:0] + {7'd0, wr_x};
    wire [15:0] rd_addr = rd_mul[15:0] + {7'd0, rd_x};

    always @(posedge wr_clk) begin
        if (wr_en)
            mem[wr_addr] <= wr_data;
    end

    always @(posedge rd_clk) begin
        rd_data <= mem[rd_addr];
    end
endmodule
