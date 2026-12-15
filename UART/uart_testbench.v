`timescale 1ns / 1ps

module tb_uart;

reg clk;
reg reset;

reg tx_start;
reg [7:0] tx_data;

wire tx;
wire tx_busy;
wire tx_done;

wire [7:0] rx_data;
wire rx_valid;

// Transmitter
uart_tx #(
    .CLK_FREQ(1600000),
    .BAUD_RATE(100000)
) transmitter (
    .clk(clk),
    .reset(reset),
    .tx_start(tx_start),
    .tx_data(tx_data),
    .tx(tx),
    .tx_busy(tx_busy),
    .tx_done(tx_done)
);

// Receiver
uart_rx #(
    .CLK_FREQ(1600000),
    .BAUD_RATE(100000)
) receiver (
    .clk(clk),
    .reset(reset),
    .rx(tx),
    .rx_data(rx_data),
    .rx_valid(rx_valid)
);

// Clock generation
initial begin
    clk = 0;
    forever #5 clk = ~clk;
end

// Task to transmit a byte and verify it
task send_byte;
    input [7:0] data_to_send;

    begin

        wait(tx_busy == 1'b0);   // wait until transmitter is free

        @(negedge clk);
        tx_data = data_to_send;
        tx_start = 1;

        @(negedge clk);
        tx_start = 0;

        wait(rx_valid == 1'b1);
        #1;

        if (rx_data === data_to_send) begin
            $display("PASS: Sent = %h, Received = %h",
                     data_to_send, rx_data);
        end
        else begin
            $display("FAIL: Sent = %h, Received = %h",
                     data_to_send, rx_data);
        end

        wait(rx_valid == 1'b0);

    end
endtask

// Main test
initial begin

    reset = 1;
    tx_start = 0;
    tx_data = 0;

    #20;
    reset = 0;

    #20;

    $display("UART LOOPBACK TEST STARTED");

    send_byte(8'h55);
    send_byte(8'hAA);
    send_byte(8'hF0);
    send_byte(8'h0F);
    send_byte(8'hA5);
    send_byte(8'hFF);
    send_byte(8'h00);

    $display("UART TEST COMPLETED");

    #100;
    $finish;

end

endmodule