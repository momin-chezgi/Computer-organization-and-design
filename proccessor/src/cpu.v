module cpu (input clk, rst);

    // only supports the add instruction
    wire [31:0] pcOut, pcIn, addressIn, instruction, wrData, rdData1, rdData2, aluOut, aluIn1, aluIn2;
    wire regWrite;
    wire [4:0] rs1, rs2, rd;
    wire [1:0] aluControl;

    assign pcIn = pcOut + 4;
    assign addressIn = pcOut;

    assign rs1 = instruction [19:15];
    assign rs2 = instruction [24:20];
    assign rd = instruction [11:7];
    assign wrData = aluOut;
    
    assign aluIn1 = rdData1;
    assign aluIn2 = rdData2;
    
    // control unit
    assign regWrite = 1'b1;
    assign aluControl = 2'b00;
    // end of control unit

    register PC (.clk(clk), .rst(rst), .d(pcIn), .q(pcOut));

    instructionMemory im (
        .addressIn (addressIn),
        .instruction (instruction)
    );

    RegisterFile rf (
        .rs1(rs1),
        .rs2(rs2),
        .rd(rd),
        .clk(clk),
        .regWrite(regWrite),
        .wrData(wrData),
        .rdData1(rdData1),
        .rdData2(rdData2)
    );

    alu aluInstance (.a(aluIn1), .b(aluIn2), .c(aluControl), .o(aluOut));

endmodule