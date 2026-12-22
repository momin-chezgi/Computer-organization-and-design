module registerFile_tb;
    reg [4:0] rs1, rs2, rd;
    reg clk, regWrite;
    reg [31:0] wrData;
    wire [31:0] rdData1, rdData2;

    RegisterFile myInstance ();
    initial #1;

endmodule