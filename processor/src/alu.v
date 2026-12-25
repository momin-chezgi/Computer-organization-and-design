module alu (input [31:0] a, b, input c, output reg [31:0] o, output zero);
    always @(*) begin // combinational logic
        case (c)
            0:
                o = a + b;
            1: o = a - b;
            default: o = a + b; 
        endcase
    end
    // zero flag = result is exactly zero. For beq, ALUOp=sub, so
    // zero=1 means rs1 - rs2 == 0, i.e. rs1 == rs2.
    assign zero = (o == 32'd0);
endmodule
