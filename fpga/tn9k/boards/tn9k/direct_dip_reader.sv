// Each switch grounds its input when ON. Capture only after both synchronizer
// stages have sampled the physical pins following reset.
module direct_dip_reader (
    input wire clk, reset,
    input wire [7:0] swa_n, swb_n,
    output reg [7:0] swa_switches, swb_switches,
    output reg done
);
    reg [15:0] dip_meta, dip_sync;
    reg [1:0] valid;

    always @(posedge clk) begin
        dip_meta <= {swb_n, swa_n};
        dip_sync <= dip_meta;
        if (reset) begin
            valid <= 2'b00;
            done <= 1'b0;
            swa_switches <= 8'h97;
            swb_switches <= 8'hF4;
        end else if (!done) begin
            valid <= {valid[0], 1'b1};
            if (valid[1]) begin
                {swb_switches, swa_switches} <= ~dip_sync;
                done <= 1'b1;
            end
        end
    end
endmodule
