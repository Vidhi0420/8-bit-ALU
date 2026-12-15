
`timescale 1ns / 1ps

module tb_fifo;

reg clk, reset;
reg wr_en, rd_en;
reg [7:0] din;

wire [7:0] dout;
wire full, empty;


fifo uut (
    .clk(clk),
    .reset(reset),
    .wr_en(wr_en),
    .rd_en(rd_en),
    .din(din),
    .dout(dout),
    .full(full),
    .empty(empty)
);


initial begin
    clk = 0;
    forever #5 clk = ~clk;
end


initial begin

    
    reset = 1;
    wr_en = 0;
    rd_en = 0;
    din = 0;

    
    @(posedge clk);
    #1;
    reset = 0;

    $display("FIFO RESET");
    $display("Empty = %b, Full = %b", empty, full);

    $display("\nTEST 1: WRITE OPERATION");

    @(negedge clk);
    wr_en = 1;
    din = 8'd10;

    @(negedge clk);
    din = 8'd20;

    @(negedge clk);
    din = 8'd30;

    @(negedge clk);
    wr_en = 0;

    $display("Three elements written");
    $display("Empty = %b, Full = %b", empty, full);

    $display("\nTEST 2: READ OPERATION");

    @(negedge clk);
    rd_en = 1;

    @(posedge clk);
    #1;
    $display("Data read = %d", dout);

    @(posedge clk);
    #1;
    $display("Data read = %d", dout);

    @(posedge clk);
    #1;
    $display("Data read = %d", dout);

    @(negedge clk);
    rd_en = 0;

    $display("Empty = %b", empty);

    $display("\nTEST 3: FULL CONDITION");

    @(negedge clk);
    wr_en = 1;

    din = 8'd1;
    @(negedge clk);

    din = 8'd2;
    @(negedge clk);

    din = 8'd3;
    @(negedge clk);

    din = 8'd4;
    @(negedge clk);

    din = 8'd5;
    @(negedge clk);

    din = 8'd6;
    @(negedge clk);

    din = 8'd7;
    @(negedge clk);

    din = 8'd8;
    @(negedge clk);

    wr_en = 0;
    #1;

    $display("Full = %b", full);

    $display("\nTEST 4: WRITE WHEN FULL");

    @(negedge clk);
    wr_en = 1;
    din = 8'd99;

    @(posedge clk);
    #1;

    wr_en = 0;

    $display("Full = %b", full);

    $display("\nTEST 5: READ ALL DATA");

    @(negedge clk);
    rd_en = 1;

    repeat(8) begin
        @(posedge clk);
        #1;
        $display("Data read = %d", dout);
    end

    @(negedge clk);
    rd_en = 0;

    $display("Empty = %b", empty);

    $display("\nTEST 6: SIMULTANEOUS READ AND WRITE");

    @(negedge clk);
    wr_en = 1;
    din = 8'd50;

    @(negedge clk);
    din = 8'd60;

    @(negedge clk);
    wr_en = 0;
    rd_en = 1;
    wr_en = 1;
    din = 8'd70;

    @(posedge clk);
    #1;

    $display("Data read = %d", dout);
    $display("Empty = %b, Full = %b", empty, full);

    @(negedge clk);
    rd_en = 0;
    wr_en = 0;

    $display("\nFIFO TESTING COMPLETE");

    #20;
    $finish;

end

endmodule
