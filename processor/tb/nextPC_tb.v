//   A  0: addi x1,x0,1      beq-not-taken fall-through, then
//      12: beq x1,x1,+8     taken forward -> 20 (16 skipped)
//   B  24: jal x1,+8        -> 32, x1 = link 28 (28 skipped)
//   C  36: addi x2,x0,49    jalr x1,x2,0 at 40 -> (49)&~1 = 48, x1 = link 44
//   D  52: addi x2,x0,60    jalr x1,x2,+4 at 56 -> 64, x1 = link 60
//   E  68: addi x7,x0,3     loop: 72 addi x7,x7,-1 / 76 beq x7,x0,+8 (exit 84)
//                             80 jal x0,-8 -> 72 (backward, x0 link suppressed)
module nextPC_tb;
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

    task checkPC; input [8*32-1:0] name; input [31:0] exp; begin
        if (dut.pcOut !== exp) begin
            errors = errors + 1;
            $display("FAIL %0s: PC=%0d expected %0d (nextPC=%0d branchTaken=%b isJal=%b isJalr=%b)",
                     name, dut.pcOut, exp, dut.nextPC, dut.branchTaken, dut.isJal, dut.isJalr);
        end else
            $display("OK   %0s: PC=%0d nextPC=%0d", name, dut.pcOut, dut.nextPC);
    end endtask

    task checkCell; input [8*32-1:0] name; input integer idx; input [31:0] exp; begin
        if (dut.rf.cells[idx] !== exp) begin
            errors = errors + 1;
            $display("FAIL %0s: x%0d=%0d expected %0d", name, idx, dut.rf.cells[idx], exp);
        end else
            $display("OK   %0s: x%0d=%0d", name, idx, dut.rf.cells[idx]);
    end endtask

    task checkComb; input [8*32-1:0] name; input cond; begin
        if (!cond) begin
            errors = errors + 1;
            $display("FAIL %0s (pc=%0d nextPC=%0d pcPlusImmB=%0d pcPlusImmJ=%0d jalrTarget=%0d wrData=%0d aluOut=%0d branch=%b zero=%b branchTaken=%b isJal=%b isJalr=%b)",
                     name, dut.pcOut, dut.nextPC, dut.pcPlusImmB, dut.pcPlusImmJ, dut.jalrTarget,
                     dut.wrData, dut.aluOut, dut.branch, dut.zero, dut.branchTaken, dut.isJal, dut.isJalr);
        end else
            $display("OK   %0s: nextPC=%0d wrData=%0d branchTaken=%b", name, dut.nextPC, dut.wrData, dut.branchTaken);
    end endtask

    initial begin
        errors = 0; clk = 0; rst = 1; #1; rst = 0;

        putInstr(4*0,  32'h00100093); // addi x1,x0,1
        putInstr(4*1,  32'h00008463); // beq  x1,x0,+8  (not taken: 1 != 0)
        putInstr(4*2,  32'h00100113); // addi x2,x0,1
        putInstr(4*3,  32'h00108463); // beq  x1,x1,+8  (taken -> 20)
        putInstr(4*4,  32'h06300113); // addi x2,x0,99  (skipped sentinel)
        putInstr(4*5,  32'h00700193); // addi x3,x0,7   (beq landing)
        putInstr(4*6,  32'h008000ef); // jal  x1,+8     (-> 32, link 28)
        putInstr(4*7,  32'h06300213); // addi x4,x0,99  (skipped sentinel)
        putInstr(4*8,  32'h00700213); // addi x4,x0,7   (jal landing)
        putInstr(4*9,  32'h03100113); // addi x2,x0,49
        putInstr(4*10, 32'h000100e7); // jalr x1,x2,0   (-> 49&~1=48, link 44)
        putInstr(4*11, 32'h06300293); // addi x5,x0,99  (skipped sentinel)
        putInstr(4*12, 32'h00700293); // addi x5,x0,7   (jalr landing)
        putInstr(4*13, 32'h03c00113); // addi x2,x0,60
        putInstr(4*14, 32'h004100e7); // jalr x1,x2,+4  (-> 64, link 60)
        putInstr(4*15, 32'h06300313); // addi x6,x0,99  (skipped sentinel)
        putInstr(4*16, 32'h00700313); // addi x6,x0,7   (jalr+imm landing)
        putInstr(4*17, 32'h00300393); // addi x7,x0,3
        putInstr(4*18, 32'hfff38393); // addi x7,x7,-1  (loop head 72)
        putInstr(4*19, 32'h00038463); // beq  x7,x0,+8  (exit -> 84 when x7==0)
        putInstr(4*20, 32'hff9ff06f); // jal  x0,-8     (back -> 72)
        putInstr(4*21, 32'h00900413); // addi x8,x0,9   (loop exit landing)

        // ---- A: beq not-taken, then taken forward ----
        dut.rf.cells[2] = 32'd0; dut.rf.cells[3] = 32'd0;
        dut.PC.q = 32'd0;
        step; checkPC("A addi", 32'd4); checkCell("A addi x1", 1, 32'd1);
        #1; checkComb("A beq not-taken comb", dut.branch===1'b1 && dut.zero===1'b0 &&
                      dut.branchTaken===1'b0 && dut.nextPC===32'd8 && dut.pcPlusImmB===32'd12);
        step; checkPC("A beq not-taken fallthrough", 32'd8);
        step; checkPC("A fallthrough addi", 32'd12); checkCell("A x2=1 (not 99)", 2, 32'd1);
        #1; checkComb("A beq taken comb", dut.branchTaken===1'b1 && dut.zero===1'b1 &&
                     dut.nextPC===32'd20 && dut.pcPlusImmB===32'd20);
        step; checkPC("A beq taken ->20 (16 skipped)", 32'd20);
        step; checkCell("A landing x3=7, x2 still 1", 3, 32'd7); checkCell("A x2 not 99", 2, 32'd1);

        // ---- B: jal forward, link = PC+4 ----
        dut.PC.q = 32'd24;
        #1; checkComb("B jal comb", dut.isJal===1'b1 && dut.isJalr===1'b0 && dut.jump===1'b1 &&
                     dut.nextPC===32'd32 && dut.pcPlusImmJ===32'd32 && dut.wrData===32'd28);
        step; checkPC("B jal ->32 (28 skipped)", 32'd32); checkCell("B link x1=PC+4=28", 1, 32'd28);
        step; checkCell("B landing x4=7 (not 99)", 4, 32'd7);

        // ---- C: jalr odd target, bit0 cleared, link != target ----
        dut.PC.q = 32'd36;
        step; checkPC("C addi x2=49", 32'd40); checkCell("C x2=49", 2, 32'd49);
        #1; checkComb("C jalr comb (&~1)", dut.isJalr===1'b1 && dut.aluOut===32'd49 &&
                     dut.jalrTarget===32'd48 && dut.nextPC===32'd48 && dut.wrData===32'd44);
        step; checkPC("C jalr ->48 (44 skipped)", 32'd48); checkCell("C link x1=44", 1, 32'd44);
        step; checkCell("C landing x5=7 (not 99)", 5, 32'd7);

        // ---- D: jalr with immediate offset ----
        dut.PC.q = 32'd52;
        step; checkCell("D x2=60", 2, 32'd60);
        #1; checkComb("D jalr+imm comb", dut.isJalr===1'b1 && dut.jalrTarget===32'd64 &&
                     dut.nextPC===32'd64 && dut.wrData===32'd60);
        step; checkPC("D jalr ->64 (60 skipped)", 32'd64); checkCell("D link x1=60", 1, 32'd60);
        step; checkCell("D landing x6=7 (not 99)", 6, 32'd7);

        // ---- E: backward loop (negative immB exit + negative immJ back-edge) ----
        dut.rf.cells[7] = 32'd0; dut.rf.cells[8] = 32'd0;
        dut.PC.q = 32'd68;
        step; checkPC("E init", 32'd72); checkCell("E x7=3", 7, 32'd3);
        step; checkPC("E iter1 head", 32'd76); checkCell("E x7=2", 7, 32'd2);
        #1; checkComb("E beq not-taken comb", dut.branchTaken===1'b0 && dut.nextPC===32'd80);
        step; checkPC("E iter1 jalr0", 32'd80);
        #1; checkComb("E jal x0,-8 comb", dut.isJal===1'b1 && dut.nextPC===32'd72 && dut.pcPlusImmJ===32'd72);
        step; checkPC("E iter1 back-edge ->72", 32'd72); checkCell("E jal x0 writes nothing", 0, dut.rf.cells[0]);
        step; checkCell("E x7=1", 7, 32'd1);
        step; checkPC("E iter2 jalr0", 32'd80);
        step; checkPC("E iter2 back-edge ->72", 32'd72);
        step; checkCell("E x7=0", 7, 32'd0);
        #1; checkComb("E beq exit comb", dut.branchTaken===1'b1 && dut.nextPC===32'd84);
        step; checkPC("E beq exit ->84", 32'd84);
        step; checkCell("E landing x8=9", 8, 32'd9); checkCell("E final x7=0", 7, 32'd0);

        if (errors==0) $display("PASS: nextPC_tb (T10: PC+4, beq taken/not-taken/backward, jal fwd/back + link, jalr &~1 + imm + link)");
        else           $display("FAIL: %0d check(s) failed", errors);
        $finish;
    end
endmodule
