module alu(A,B,Control,Result);
input [7:0] A,B;
input [2:0] Control;
output [7:0] Result;

wire [7:0] A_and_B;
wire [7:0] A_or_B;
wire [7:0] not_B;

wire [7:0] mux1;
wire [7:0] sum;
wire [7:0] mux2;

assign A_and_B=A&B;
assign A_or_B=A|B;
assign not_B=~B;

assign mux1={Control[0]==1'b0}?B:not_B;
assign sum=A+mux1+Control[0];
assign mux2={Control[1:0]==2'b00} ? sum : 
            {Control[1:0]==2'b01} ? sum : 
            {Control[1:0]==2'b10} ? A_and_B : A_or_B;

assign Result=mux2;

endmodule
