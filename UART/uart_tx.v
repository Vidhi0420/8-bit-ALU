
module uart_tx #(
    parameter integer CLK_FREQ = 100000000,
    parameter integer BAUD_RATE = 9600
)(
    input clk,
    input reset,
    input tx_start,
    input [7:0] tx_data,

    output reg tx,
    output reg tx_busy,
    output reg tx_done
);

localparam integer CLKS_PER_BIT = CLK_FREQ / BAUD_RATE;

localparam IDLE  = 2'b00;
localparam START = 2'b01;
localparam DATA  = 2'b10;
localparam STOP  = 2'b11;

reg [1:0] state;
reg [31:0] clk_count;
reg [2:0] bit_index;

always @(posedge clk) begin

    if (reset) begin
        state <= IDLE;
        tx <= 1'b1;
        tx_busy <= 1'b0;
        tx_done <= 1'b0;
        clk_count <= 0;
        bit_index <= 0;
    end

    else begin

        tx_done <= 1'b0;

        case(state)

            IDLE: begin
                tx <= 1'b1;
                tx_busy <= 1'b0;
                clk_count <= 0;
                bit_index <= 0;

                if (tx_start) begin
                    state <= START;
                    tx_busy <= 1'b1;
                    tx <= 1'b0;
                end
            end

            START: begin
                tx <= 1'b0;

                if (clk_count < CLKS_PER_BIT-1) begin
                    clk_count <= clk_count + 1;
                end
                else begin
                    clk_count <= 0;
                    state <= DATA;
                end
            end

            DATA: begin
                tx <= tx_data[bit_index];

                if (clk_count < CLKS_PER_BIT-1) begin
                    clk_count <= clk_count + 1;
                end
                else begin
                    clk_count <= 0;

                    if (bit_index < 7) begin
                        bit_index <= bit_index + 1;
                    end
                    else begin
                        bit_index <= 0;
                        state <= STOP;
                    end
                end
            end

            STOP: begin
                tx <= 1'b1;

                if (clk_count < CLKS_PER_BIT-1) begin
                    clk_count <= clk_count + 1;
                end
                else begin
                    clk_count <= 0;
                    state <= IDLE;
                    tx_busy <= 1'b0;
                    tx_done <= 1'b1;
                end
            end

            default: begin
                state <= IDLE;
            end

        endcase
    end
end

endmodule