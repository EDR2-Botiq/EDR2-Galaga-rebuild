// Read the power-on input latches of SWA and SWB once per reset.
// At 27 MHz, 75 clocks per quarter period gives a 90 kHz I2C clock.
module pcf8574_dip_reader #(parameter integer QUARTER_CLOCKS = 75) (
    input wire clk, reset,
    inout wire scl, sda,
    output reg [7:0] swa_switches, swb_switches,
    output wire done
);
    localparam [3:0] IDLE=0, START=1, LOW=2, SET_DATA=3, RAISE=4,
                     SAMPLE=5, STOP_LOW=6, STOP_DATA=7, STOP_HIGH=8,
                     RELEASE=9, FINISHED=10, BUS_FREE=11;
    reg second_bank;
    wire [7:0] address_read = second_bank ? 8'h43 : 8'h41;
    reg [3:0] state;
    reg [4:0] bit_index;
    reg [7:0] received;
    // Physical switches 1..8 use P7, P6, P4, P5, P1, P3, P2, P0.
    // A closed switch pulls its input low. Logical bit 0 is switch 1.
    wire [7:0] switch_settings = ~{received[0], received[2], received[3], received[1],
                                   received[5], received[4], received[6], received[7]};
    reg acknowledged;
    reg scl_low, sda_low;
    reg [1:0] scl_sync, sda_sync;
    reg [$clog2(QUARTER_CLOCKS+1)-1:0] divider;
    reg [9:0] timeout_ticks;
    assign scl = scl_low ? 1'b0 : 1'bz;
    assign sda = sda_low ? 1'b0 : 1'bz;
    assign done = state == FINISHED;

    always @(posedge clk) begin
        scl_sync <= {scl_sync[0], scl};
        sda_sync <= {sda_sync[0], sda};
        if (reset) begin
            state <= IDLE;
            divider <= 0;
            timeout_ticks <= 0;
            bit_index <= 0;
            received <= 0;
            acknowledged <= 0;
            second_bank <= 0;
            swa_switches <= 8'h97;
            swb_switches <= 8'hF4;
            scl_low <= 0;
            sda_low <= 0;
        end else if (!done) begin
            if (divider != QUARTER_CLOCKS-1) divider <= divider + 1'b1;
            else begin
                divider <= 0;
                timeout_ticks <= timeout_ticks + 1'b1;
                if (&timeout_ticks) begin
                    scl_low <= 0;
                    sda_low <= 0;
                    state <= FINISHED;
                end else case (state)
                    IDLE: if (scl_sync[1] && sda_sync[1]) begin
                        sda_low <= 1;
                        state <= START;
                    end
                    START, LOW: begin scl_low <= 1; state <= SET_DATA; end
                    SET_DATA: begin
                        // Release SDA for the address ACK, data byte and final NACK.
                        sda_low <= bit_index < 8 && !address_read[7-bit_index[2:0]];
                        state <= RAISE;
                    end
                    RAISE: begin scl_low <= 0; state <= SAMPLE; end
                    SAMPLE: if (scl_sync[1]) begin
                        if (bit_index == 8) acknowledged <= !sda_sync[1];
                        if (bit_index >= 9 && bit_index <= 16)
                            received <= {received[6:0], sda_sync[1]};
                        bit_index <= bit_index + 1'b1;
                        state <= bit_index == 17 || (bit_index == 8 && sda_sync[1])
                                 ? STOP_LOW : LOW;
                    end
                    STOP_LOW: begin scl_low <= 1; state <= STOP_DATA; end
                    STOP_DATA: begin sda_low <= 1; state <= STOP_HIGH; end
                    STOP_HIGH: begin scl_low <= 0; state <= RELEASE; end
                    RELEASE: if (scl_sync[1]) begin
                        sda_low <= 0;
                        if (second_bank) begin
                            if (acknowledged) swb_switches <= switch_settings;
                            state <= FINISHED;
                        end else begin
                            if (acknowledged) swa_switches <= switch_settings;
                            second_bank <= 1;
                            bit_index <= 0;
                            acknowledged <= 0;
                            timeout_ticks <= 0;
                            state <= BUS_FREE;
                        end
                    end
                    BUS_FREE: state <= IDLE;
                    default: state <= FINISHED;
                endcase
            end
        end
    end
endmodule
