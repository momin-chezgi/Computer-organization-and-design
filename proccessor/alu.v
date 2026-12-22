module alu (input [31:0] a, b, input [1:0] c, output reg [31:0] o);
    always @(*) begin // combinational logic
        case (c)
            0: begin
                o = a + b;
            end
            1: o = a - b;
            2: o = a & b;
            3: o = (a == b);
            // default:
        endcase
    end
endmodule

    