
module uart_rx #(
    parameter integer CLK_FREQ = 100000000,
    parameter integer BAUD_RATE = 9600
)(
    input clk,
    input reset,
    input rx,

    output reg [7:0] rx_data,
    output reg rx_valid
);

localparam integer CLKS_PER_BIT = CLK_FREQ / BAUD_RATE;

localparam IDLE  = 2'b00;
localparam START = 2'b01;
localparam DATA  = 2'b10;
localparam STOP  = 2'b11;

reg [1:0] state;

reg [31:0] clk_count;
reg [2:0] bit_index;

reg rx_sync1, rx_sync2;

always @(posedge clk) begin
    if (reset) begin
        rx_sync1 <= 1'b1;
        rx_sync2 <= 1'b1;
    end
    else begin
        rx_sync1 <= rx;
        rx_sync2 <= rx_sync1;
    end
end

always @(posedge clk) begin

    if (reset) begin
        state <= IDLE;
        rx_data <= 0;
        rx_valid <= 0;
        clk_count <= 0;
        bit_index <= 0;
    end

    else begin

        rx_valid <= 1'b0;

        case(state)

            IDLE: begin
                clk_count <= 0;
                bit_index <= 0;

                if (rx_sync2 == 1'b0) begin
                    state <= START;
                end
            end

            START: begin

                if (clk_count < (CLKS_PER_BIT/2)-1) begin
                    clk_count <= clk_count + 1;
                end

                else begin
                    clk_count <= 0;

                    if (rx_sync2 == 1'b0) begin
                        state <= DATA;
                    end
                    else begin
                        state <= IDLE;
                    end
                end
            end

            DATA: begin

                if (clk_count < CLKS_PER_BIT-1) begin
                    clk_count <= clk_count + 1;
                end

                else begin
                    clk_count <= 0;

                    rx_data[bit_index] <= rx_sync2;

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

                if (clk_count < CLKS_PER_BIT-1) begin
                    clk_count <= clk_count + 1;
                end

                else begin
                    clk_count <= 0;
                    state <= IDLE;
                    rx_valid <= 1'b1;
                end
            end

            default: begin
                state <= IDLE;
            end

        endcase
    end
end

endmodule