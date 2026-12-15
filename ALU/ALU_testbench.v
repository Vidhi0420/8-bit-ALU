module alu_tb;

    reg  [7:0] A, B;
    reg  [2:0] Control;
    wire [7:0] Result;
    wire       Zero, Negative, Carry, Overflow;

    alu dut(.A(A), .B(B), .Control(Control), .Result(Result), .Zero(Zero),
            .Negative(Negative), .Carry(Carry), .Overflow(Overflow));

    initial begin
        $dumpfile("alu_tb.vcd");
        $dumpvars(0, alu_tb);
        $display("Ctrl  A   B  | Result Z N C V");
        $monitor("%b  %h  %h |   %h   %b %b %b %b", Control, A, B, Result, Zero, Negative, Carry, Overflow);

        A = 8'd10;  B = 8'd5;   Control = 3'b000; #10; // ADD: 15
        A = 8'd255; B = 8'd1;   Control = 3'b000; #10; // ADD wraps: 0, Zero=1, Carry=1
        A = 8'd127; B = 8'd1;   Control = 3'b000; #10; // ADD: 127+1 = 80, Overflow=1, Negative=1
        A = 8'd10;  B = 8'd5;   Control = 3'b001; #10; // SUB: 5
        A = 8'd5;   B = 8'd5;   Control = 3'b001; #10; // SUB equal: 0, Zero=1
        A = 8'd3;   B = 8'd5;   Control = 3'b001; #10; // SUB: 3-5 = FE, Negative=1, Carry=0 (borrow)
        A = 8'h80;  B = 8'd1;   Control = 3'b001; #10; // SUB: -128-1 = 7F, Overflow=1
        A = 8'hAA;  B = 8'h0F;  Control = 3'b010; #10; // AND: 0A
        A = 8'hAA;  B = 8'h0F;  Control = 3'b011; #10; // OR:  AF
        A = 8'hAA;  B = 8'h0F;  Control = 3'b100; #10; // XOR: A5
        A = 8'hFF;  B = 8'd1;   Control = 3'b101; #10; // SLT: -1 < 1 -> 1
        A = 8'd1;   B = 8'hFF;  Control = 3'b101; #10; // SLT: 1 < -1 -> 0
        A = 8'h01;  B = 8'd3;   Control = 3'b110; #10; // SLL: 08
        A = 8'h80;  B = 8'd3;   Control = 3'b111; #10; // SRL: 10

        $finish;
    end

endmodule