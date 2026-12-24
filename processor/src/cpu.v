module cpu (input clk, rst);

    // only supports the add instruction
    wire [31:0] pcOut, pcIn, instruction, wrData, rdData1, rdData2, aluOut, aluIn1, aluIn2, dmDataOut;
    wire [31:0] immI, immS, immB, immJ, imm; // T4: generated here, consumed in T5/T6 (ALU) and T10 (next-PC)
    wire regWrite;
    wire [4:0] rs1, rs2, rd;
    wire [6:0] opcode, funct7;
    wire [2:0] funct3;
    wire [1:0] aluControl;

    assign pcIn = pcOut + 4; // T2 skeleton: sequential fetch only; next-PC logic is T10

    assign rs1 = instruction [19:15];
    assign rs2 = instruction [24:20];
    assign rd = instruction [11:7];

    assign opcode = instruction[6:0];
    assign funct3 = instruction[14:12];
    assign funct7 = instruction[31:25];

    assign wrData = aluOut;
    
    assign aluIn1 = rdData1;
    assign aluIn2 = rdData2;
    
    // control unit
    assign regWrite = 1'b1;
    assign aluControl = 2'b00;
    // end of control unit

    register PC (.clk(clk), .rst(rst), .d(pcIn), .q(pcOut));

    instructionMemory im (
        .addressIn (pcOut),
        .instruction (instruction)
    );

    // T2 skeleton: dm instantiated as-is but held inactive (no reads/writes).
    // Address/data/control wiring is implemented in T8.
    dataMemory dm (
        .clk (clk),
        .addressIn (32'd0),
        .dataIn (32'd0),
        .memWrite (1'b0),
        .memRead (1'b0),
        .dataOut (dmDataOut)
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

    immGen immGenInstance (.instruction(instruction),
                           .immI(immI), .immS(immS), .immB(immB), .immJ(immJ), .imm(imm));

endmodule