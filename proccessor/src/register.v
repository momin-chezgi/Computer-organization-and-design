module register (input clk, rst, input [31:0] d, output reg [31:0] q); // 32-bit register
    always @(posedge clk, posedge rst) begin // asynchronous reset
        if (rst == 1) // active high
            q <= 0;
        else
            q <= d;
    end
endmodule
