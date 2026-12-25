// T9 - write-back mux: wrData = jump ? pcPlus4 : memToReg ? dmDataOut : aluOut.
// Each source is made distinguishable from the other two, and observed both
// combinationally (wrData before the edge) and architecturally (rf.cells[rd]
// after it). Jump-vs-MemToReg priority cannot be exercised: jal/jalr and lw
// are different opcodes, so Jump and MemToReg are never 1 together; the
// mux order only documents intent (PLAN.md S2.3).
//
//   0: add  x1,x2,x3   -> wrData=aluOut=13          (ALU source)
//   4: lw   x4,0(x5)   -> wrData=dmDataOut=77        (MEM source; aluOut=32 addr)
//   8: jal  x6,+8      -> wrData=pcPlus4=12, PC->16  (LINK source; 12 skipped)
//  16: jalr x7,x8,0    -> wrData=pcPlus4=20, PC->28  (LINK; x8=28 target, 20/24 skipped)
//  28: addi x9,x0,7    -> wrData=aluOut=7            (landing; ALU source again)
module writeBack_tb;
    reg clk, rst;
    cpu dut (.clk(clk), .rst(rst));
    integer errors;

    task putInstr; input [31:0] addr; input [31:0] instr; begin
        dut.im.cells[addr[9:0]]   = instr[7:0];
        dut.im.cells[addr[9:0]+1] = instr[15:8];
        dut.im.cells[addr[9:0]+2] = instr[23:16];
        dut.im.cells[addr[9:0]+3] = instr[31:24];
    end endtask

    task step; begin
        #1 clk = 1;
        #5 clk = 0;
        #5;
    end endtask

    task checkReg; input [8*32-1:0] name; input integer idx; input [31:0] exp; begin
        if (dut.rf.cells[idx] !== exp) begin
            errors = errors + 1;
            $display("FAIL %0s: x%0d=%0d expected %0d", name, idx, dut.rf.cells[idx], exp);
        end else
            $display("OK   %0s: x%0d=%0d", name, idx, dut.rf.cells[idx]);
    end endtask

    task checkComb; input [8*32-1:0] name; input cond; begin
        if (!cond) begin
            errors = errors + 1;
            $display("FAIL %0s (pc=%0d wrData=%0d aluOut=%0d dmDataOut=%0d pcPlus4=%0d jump=%b memToReg=%b aluSrc=%b)",
                     name, dut.pcOut, dut.wrData, dut.aluOut, dut.dmDataOut, dut.pcPlus4, dut.jump, dut.memToReg, dut.aluSrc);
        end else
            $display("OK   %0s: wrData=%0d (aluOut=%0d dmDataOut=%0d pcPlus4=%0d)", name, dut.wrData, dut.aluOut, dut.dmDataOut, dut.pcPlus4);
    end endtask

    initial begin
        errors = 0; clk = 0; rst = 1; #1; rst = 0;

        dut.rf.cells[2] = 32'd10;
        dut.rf.cells[3] = 32'd3;
        dut.rf.cells[5] = 32'd32;   // lw base address
        dut.rf.cells[8] = 32'd28;   // jalr target
        dut.rf.cells[1] = 32'd111;  // sentinels: overwritten only by the right source
        dut.rf.cells[4] = 32'd111;
        dut.rf.cells[6] = 32'd111;
        dut.rf.cells[7] = 32'd111;
        dut.dm.cells[32] = 8'd77;   // lw read data (byte cell, value <= 255)

        putInstr(4*0, 32'h003100b3); // add  x1,x2,x3
        putInstr(4*1, 32'h0002a203); // lw   x4,0(x5)
        putInstr(4*2, 32'h0080036f); // jal  x6,+8
        putInstr(4*3, 32'h06300313); // addi x6,x0,99 (skipped by jal)
        putInstr(4*4, 32'h000403e7); // jalr x7,x8,0
        putInstr(4*5, 32'h06300493); // addi x9,x0,99 (skipped by jalr)
        putInstr(4*6, 32'h06300493); // addi x9,x0,99 (skipped by jalr)
        putInstr(4*7, 32'h00700493); // addi x9,x0,7  (jalr landing)
        dut.PC.q = 32'd0;

        // 1. ALU source: wrData must be the adder result, nothing else is live.
        #1; checkComb("add WB=aluOut", dut.jump===1'b0 && dut.memToReg===1'b0 &&
                     dut.aluOut===32'd13 && dut.wrData===32'd13);
        step; checkReg("add x1=13 (aluOut)", 1, 32'd13);

        // 2. MEM source: aluOut is the address (32) -- if the mux wrongly
        //    picked aluOut here, x4 would become 32, not the stored 77.
        #1; checkComb("lw WB=dmDataOut", dut.memToReg===1'b1 && dut.jump===1'b0 &&
                     dut.aluOut===32'd32 && dut.dmDataOut===32'd77 && dut.wrData===32'd77);
        step; checkReg("lw x4=77 (dmDataOut, not 32)", 4, 32'd77);

        // 3. LINK source (jal): wrData = PC+4 = 12, distinct from both the
        //    ALU result and the jump target (16). x6 must get 12, PC goes 16.
        #1; checkComb("jal WB=pcPlus4", dut.jump===1'b1 && dut.memToReg===1'b0 &&
                     dut.pcPlus4===32'd12 && dut.wrData===32'd12 && dut.wrData!==dut.aluOut && dut.wrData!==dut.nextPC);
        step; checkReg("jal x6=12 (link)", 6, 32'd12);
        if (dut.pcOut !== 32'd16) begin errors = errors + 1; $display("FAIL jal PC=%0d expected 16", dut.pcOut); end
        else $display("OK   jal PC=16 (target, x6 kept link 12)");

        // 4. LINK source (jalr): aluOut = target (28) -- if the mux wrongly
        //    picked aluOut, x7 would become 28, not the link 20.
        #1; checkComb("jalr WB=pcPlus4", dut.jump===1'b1 && dut.aluOut===32'd28 &&
                     dut.pcPlus4===32'd20 && dut.wrData===32'd20 && dut.wrData!==dut.aluOut);
        step; checkReg("jalr x7=20 (link, not 28)", 7, 32'd20);
        if (dut.pcOut !== 32'd28) begin errors = errors + 1; $display("FAIL jalr PC=%0d expected 28", dut.pcOut); end
        else $display("OK   jalr PC=28 (target, x7 kept link 20)");

        // 5. Landing addi: ALU source again (99s at 20/24 were skipped).
        #1; checkComb("addi WB=aluOut", dut.jump===1'b0 && dut.memToReg===1'b0 &&
                     dut.aluOut===32'd7 && dut.wrData===32'd7);
        step; checkReg("addi x9=7 (landing, not 99)", 9, 32'd7);

        if (errors==0) $display("PASS: writeBack_tb (T9: aluOut / dmDataOut / pcPlus4 all observable, pre- and post-edge)");
        else           $display("FAIL: %0d check(s) failed", errors);
        $finish;
    end
endmodule
