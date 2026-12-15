module alu(A,B,Control,Result,Zero,Negative,Carry,Overflow);
input [7:0] A,B;
input [2:0] Control;
output [7:0] Result;
output Zero,Negative,Carry,Overflow;

wire [7:0] A_and_B;
wire [7:0] A_or_B;
wire [7:0] A_xor_B;
wire [7:0] not_B;
wire [7:0] slt;
wire [7:0] sll;
wire [7:0] srl;

wire [7:0] mux1;
wire [7:0] sum;
wire cout;
wire [7:0] mux2;
wire add_sub;

assign A_and_B=A&B;
assign A_or_B=A|B;
assign A_xor_B=A^B;
assign not_B=~B;
assign slt=($signed(A)<$signed(B)) ? 8'd1 : 8'd0;
assign sll=A<<B[2:0];
assign srl=A>>B[2:0];

assign mux1=(Control[0]==1'b0) ? B : not_B;
assign {cout,sum} = {1'b0,A} + {1'b0,mux1} + Control[0];
assign mux2=(Control==3'b000) ? sum :
            (Control==3'b001) ? sum :
            (Control==3'b010) ? A_and_B :
            (Control==3'b011) ? A_or_B :
            (Control==3'b100) ? A_xor_B :
            (Control==3'b101) ? slt :
            (Control==3'b110) ? sll : srl;

assign Result=mux2;

// flags
assign add_sub=(Control[2:1]==2'b00);
assign Zero=(Result==8'd0);
assign Negative=Result[7];
assign Carry=add_sub & cout;
assign Overflow=add_sub & ~(A[7]^B[7]^Control[0]) & (A[7]^sum[7]);

endmodule
