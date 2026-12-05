// Converts Galaga 7-bit framebuffer pixel codes to 24-bit RGB888.
//   code[6] == 0: 5-bit palette index into prom-5.5n (8-bit BBGGGRRR)
//   code[6] == 1: 6-bit starfield/background RGB222 {B[1:0], G[1:0], R[1:0]}
module galaga_palette #(
    parameter PALETTE_PROM = ""
) (
    input  wire [6:0]  pixel_code,
    output reg  [23:0] rgb
);
    reg [7:0] palette_prom [0:31];
    initial begin
        if (PALETTE_PROM != "") $readmemh(PALETTE_PROM, palette_prom);
    end

    // Galaga DAC resistor weights (1k, 470, 220 ohm for R/G; 470, 220 ohm for B)
    function [7:0] expand3(input [2:0] v);
        case (v)
            3'd0: expand3 = 8'h00;
            3'd1: expand3 = 8'h21;
            3'd2: expand3 = 8'h47;
            3'd3: expand3 = 8'h68;
            3'd4: expand3 = 8'h97;
            3'd5: expand3 = 8'hB8;
            3'd6: expand3 = 8'hDE;
            3'd7: expand3 = 8'hFF;
        endcase
    endfunction

    function [7:0] expand2(input [1:0] v);
        case (v)
            2'd0: expand2 = 8'h00;
            2'd1: expand2 = 8'h51;
            2'd2: expand2 = 8'hAE;
            2'd3: expand2 = 8'hFF;
        endcase
    endfunction

    wire [7:0] prom_entry = palette_prom[pixel_code[4:0]];

    always @* begin
        if (pixel_code[6]) begin
            // Starfield (or pure black when pixel_code[5:0] == 0)
            rgb = {expand2(pixel_code[1:0]), expand2(pixel_code[3:2]), expand2(pixel_code[5:4])};
        end else begin
            // prom-5.5n format: bits [2:0] = R, bits [5:3] = G, bits [7:6] = B
            rgb = {expand3(prom_entry[2:0]), expand3(prom_entry[5:3]), expand2(prom_entry[7:6])};
        end
    end
endmodule
