// Dual-clock 16-line ring buffer bridging Galaga's 288x224 raster to 720p60 HDMI.
// Three BSRAMs store 128-column strips across all 16 rows. Only 32 columns
// of the last strip are visible, so no fourth bank is needed.
module galaga_linebuffer (
    input  wire       wr_clk,
    input  wire       wr_en,
    input  wire [8:0] wr_x,
    input  wire [3:0] wr_y,
    input  wire [6:0] wr_data,

    input  wire       rd_clk,
    input  wire [8:0] rd_x,
    input  wire [3:0] rd_y,
    output wire [6:0] rd_data
);
    wire [10:0] wr_addr = {wr_y, wr_x[6:0]};
    wire [10:0] rd_addr = {rd_y, rd_x[6:0]};
    reg [2:0] read_bank;
    wire [6:0] bank_data [0:2];

    // Decode the selected bank in parallel with the synchronous RAM read.
    // Keep the bank mux separate from the downstream palette lookup.
    for (genvar bank = 0; bank < 3; bank++) begin : line_bank
        (* syn_ramstyle = "block_ram" *) reg [6:0] mem [0:2047];
        reg [6:0] raw_data;

        always @(posedge wr_clk) begin
            if (wr_en && wr_x[8:7] == 2'(bank))
                mem[wr_addr] <= wr_data;
        end

        always @(posedge rd_clk) begin
            raw_data <= mem[rd_addr];
            read_bank[bank] <= rd_x[8:7] == 2'(bank);
        end

        assign bank_data[bank] = raw_data & {7{read_bank[bank]}};
    end

    assign rd_data = bank_data[0] | bank_data[1] | bank_data[2];
endmodule
