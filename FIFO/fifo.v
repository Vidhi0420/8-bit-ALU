module fifo(clk, reset, wr_en,rd_en,din,dout,full,empty);
parameter width = 8;
parameter depth=8;
parameter addr=3;

input clk, reset;
input wr_en, rd_en;
input [width-1:0] din;
output reg [width-1:0] dout;
output full, empty;

reg [width-1:0] mem [0:depth-1];
reg [addr-1:0] wr_ptr;
reg [addr-1:0] rd_ptr;
reg[addr:0] count;

wire do_write;
wire do_read;

assign full=(count==depth);
assign empty=(count==0);

assign do_write=wr_en & ~full;
assign do_read=rd_en & ~empty;

always @(posedge clk) begin
    if (reset) begin
        wr_ptr<=0;
        rd_ptr<=0;
        count<=0;
        dout<=0;
    end

    else begin
        if (do_write) begin
            mem[wr_ptr]<=din;
            wr_ptr<=wr_ptr+1;
        end

        if (do_read) begin
            dout<=mem[rd_ptr];
            rd_ptr<=rd_ptr+1;
        end

        if (do_write & ~do_read)
            count<=count+1;
        else if (do_read & ~do_write)
            count<=count-1;
    end
end

endmodule
