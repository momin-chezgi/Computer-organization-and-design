module cpu (input clk, rst);

    // only supports the add instruction
    wire [31:0] pcOut, pcIn, instruction, wrData, rdData1, rdData2, aluOut, aluIn1, aluIn2, dmDataOut;
    wire [31:0] immI, immS, immB, immJ, imm; // T4: generated here, consumed in T5/T6 (ALU) and T10 (next-PC)
    wire regWrite, aluSrc, memWrite, memRead, memToReg, jump, branch, aluSub, zero;
    wire rfRegWrite; 
    wire [31:0] rs1Val, rs2Val;
    wire [4:0] rs1, rs2, rd;
    wire [6:0] opcode, funct7;
    wire [2:0] funct3;
    wire aluControl;
    wire [31:0] pcPlus4, pcPlusImmB, pcPlusImmJ, jalrTarget, nextPC; 
    wire isJal, isJalr, branchTaken;

    // dedicated PC+4 and branch-target
    // adders feed an explicit priority mux chain, never additive
    // double-counting. immB/immJ arrive pre-shifted from immGen, so no
    // re-shift here. jalr clears bit 0 of (rs1_val + immI);
    // rs1Val is already x0-masked.
    assign isJalr = (opcode == 7'b1100111);   // jalr
    assign isJal  = (opcode == 7'b1101111);   // jal
    assign branchTaken = branch & zero;       // beq: ALUOp=sub, so zero means rs1 == rs2
    assign pcPlus4     = pcOut + 32'd4;
    assign pcPlusImmB  = pcOut + immB;
    assign pcPlusImmJ  = pcOut + immJ;
    assign jalrTarget  = (rs1Val + immI) & 32'hFFFFFFFE;
    assign nextPC = isJalr       ? jalrTarget   : // 1. jalr
                    isJal        ? pcPlusImmJ  : // 2. jal
                    branchTaken  ? pcPlusImmB  : // 3. taken beq
                                   pcPlus4;      // 4. default sequential
    assign pcIn = nextPC;

    assign rs1 = instruction [19:15];
    assign rs2 = instruction [24:20];
    assign rd = instruction [11:7];

    assign opcode = instruction[6:0];
    assign funct3 = instruction[14:12];
    assign funct7 = instruction[31:25];

    // T9 - write-back mux (PLAN.md S2.3), 3 sources:
    //   jump (jal/jalr) -> pcPlus4 (link)   [T10 slice, kept]
    //   lw (MemToReg)   -> dmDataOut        [new in T9]
    //   else            -> aluOut (add/sub/addi)
    // Jump and MemToReg are opcode-exclusive (jal/jalr vs lw), so priority
    // between them never actually arbitrates; jump first keeps intent clear.
    assign wrData = jump ? pcPlus4 : memToReg ? dmDataOut : aluOut;

    // T7 - x0 hardwiring, done here in cpu because the provided RegisterFile
    // does not do it (PLAN.md S3): it reads/writes cells[0] like any other
    // register. RISC-V requires x0 to always read as 0 and ignore writes.
    //   read : rs1/rs2 == 0 -> masked value 0 (raw rdData* may hold garbage)
    //   write: rd == 0 -> rfRegWrite = 0, so cells[0] is never updated
    assign rs1Val = (rs1 == 5'd0) ? 32'd0 : rdData1;
    assign rs2Val = (rs2 == 5'd0) ? 32'd0 : rdData2;
    assign rfRegWrite = regWrite && (rd != 5'd0);

    assign aluIn1 = rs1Val;
    // ALUSrc mux - imm is the 2nd operand when ALUSrc=1
    // (addi, lw/sw address, jalr target), otherwise rs2_val (add/sub/beq).
    assign aluIn2 = aluSrc ? imm : rs2Val;
    
    assign regWrite = (opcode == 7'b0110011) || // add, sub
                      (opcode == 7'b0010011) || // addi
                      (opcode == 7'b0000011) || // lw
                      (opcode == 7'b1101111) || // jal
                      (opcode == 7'b1100111);   // jalr (sw, beq: 0)
    assign aluSrc   = (opcode == 7'b0010011) || // addi: imm is 2nd operand
                      (opcode == 7'b0000011) || // lw:   rs1 + immI = address
                      (opcode == 7'b0100011) || // sw:   rs1 + immS = address
                      (opcode == 7'b1100111);   // jalr: rs1 + immI = target
    assign memWrite = (opcode == 7'b0100011);   // sw only
    assign memRead  = (opcode == 7'b0000011);   // lw only (see PLAN.md S2.5)
    assign memToReg = (opcode == 7'b0000011);   // lw only (0 for sw: deterministic don't-care)
    assign jump     = (opcode == 7'b1101111) || // jal
                      (opcode == 7'b1100111);   // jalr
    assign branch   = (opcode == 7'b1100011);   // beq only
    // ALUOp: sub for beq (zero flag then means rs1 == rs2) and for the
    // R-type sub, which shares opcode/funct3 with add and differs only in
    // funct7[5] (instr[30]: 0100000 vs 0000000).
    assign aluSub   = (opcode == 7'b1100011) ||
                      ((opcode == 7'b0110011) && (funct3 == 3'b000) && funct7[5]);
    assign aluControl = aluSub ? 1'b1 : 1'b0; // alu.v encoding: 0 = add, 1 = sub
    // end of control unit

    register PC (.clk(clk), .rst(rst), .d(pcIn), .q(pcOut));

    instructionMemory im (
        .addressIn (pcOut),
        .instruction (instruction)
    );

    // T8 - data memory wiring. dm is byte-addressed (PLAN.md S3), so
    // aluResult goes in unshifted; rs2Val is the stored data. Writes are
    // synchronous inside dm (posedge clk, only while memWrite=sw); reads
    // are combinational but gated by memRead=lw, else dmDataOut=0 (S2.5).
    dataMemory dm (
        .clk (clk),
        .addressIn (aluOut),
        .dataIn (rs2Val),
        .memWrite (memWrite),
        .memRead (memRead),
        .dataOut (dmDataOut)
    );

    RegisterFile rf (
        .rs1(rs1),
        .rs2(rs2),
        .rd(rd),
        .clk(clk),
        .regWrite(rfRegWrite), // T7: x0-gated; raw regWrite would let rd==0 write cells[0]
        .wrData(wrData),
        .rdData1(rdData1),
        .rdData2(rdData2)
    );

    alu aluInstance (.a(aluIn1), .b(aluIn2), .c(aluControl), .o(aluOut), .zero(zero));

    immGen immGenInstance (.instruction(instruction),
                           .immI(immI), .immS(immS), .immB(immB), .immJ(immJ), .imm(imm));

endmodule