// T7 - register file wiring (read/write, x0 hardwiring).
// The provided RegisterFile (registerFile.v, unmodified) has NO x0 guard:
// it reads cells[0] and writes cells[rd] whenever regWrite=1. All x0
// handling therefore lives in cpu.v (rs1Val/rs2Val read masks + rfRegWrite
// write gate), so this test exercises the wiring through the CPU, poking
// dut.rf.cells / dut.im.cells hierarchically like alu_tb.v does.
//
// Program (sequential PC, one posedge per instruction; writes land on the
// edge because rf writes are synchronous - PLAN.md S3):
//   0: add  x1,x2,x3     -> x1 = 13            (T7 exit criterion)
//   1: addi x4,x0,5      -> x4 = 5             (x0 READ mask: cells[0]=999 poison)
//   2: sw   x2,16(x3)    -> x16 unchanged      (regWrite=0 for sw)
//   3: beq  x2,x3,+8     -> x8  unchanged      (regWrite=0 for beq; rd field here is imm bits = 8;
//                                               NOT taken, so PC stays sequential for this
//                                               register-focused test -- taken beq is T10's
//                                               nextPC_tb; with T10 a taken beq would skip #4)
//   4: add  x0,x2,x3     -> cells[0] unchanged (x0 WRITE suppression, rd==0)
//   5: sub  x5,x2,x3     -> x5 = 7
module registerFile_tb;
    reg clk, rst;
    cpu dut (.clk(clk), .rst(rst));
    integer errors;

    task putInstr; input [31:0] addr; input [31:0] instr; begin
        dut.im.cells[addr[9:0]]   = instr[7:0];
        dut.im.cells[addr[9:0]+1] = instr[15:8];
        dut.im.cells[addr[9:0]+2] = instr[23:16];
        dut.im.cells[addr[9:0]+3] = instr[31:24];
    end endtask

    // One clock edge: posedge clk writes rf (and advances PC by 4, T2).
    task step; begin
        #1 clk = 1;
        #5 clk = 0;
        #5;
    end endtask

    task checkCell; input [127:0] name; input integer idx; input [31:0] exp; begin
        if (dut.rf.cells[idx] !== exp) begin
            errors = errors + 1;
            $display("FAIL %0s: x%0d=%0d expected %0d", name, idx, dut.rf.cells[idx], exp);
        end else
            $display("OK   %0s: x%0d=%0d", name, idx, dut.rf.cells[idx]);
    end endtask

    task checkComb; input [127:0] name; input cond; begin
        if (!cond) begin
            errors = errors + 1;
            $display("FAIL %0s (rs1=%0d rs2=%0d rd=%0d regWrite=%b rfRegWrite=%b rdData1=%0d rs1Val=%0d rs2Val=%0d)",
                     name, dut.rs1, dut.rs2, dut.rd, dut.regWrite, dut.rfRegWrite, dut.rdData1, dut.rs1Val, dut.rs2Val);
        end else
            $display("OK   %0s: rs1Val=%0d rs2Val=%0d rfRegWrite=%b", name, dut.rs1Val, dut.rs2Val, dut.rfRegWrite);
    end endtask

    initial begin
        errors = 0; clk = 0; rst = 1; #1; rst = 0;

        // Poison x0 and plant sentinels: any unwanted write/read is visible.
        dut.rf.cells[0]  = 32'd999;
        dut.rf.cells[1]  = 32'd111;
        dut.rf.cells[2]  = 32'd10;
        dut.rf.cells[3]  = 32'd3;
        dut.rf.cells[8]  = 32'd888;
        dut.rf.cells[16] = 32'd777;

        putInstr(4*0, 32'h003100b3); // add  x1,x2,x3
        putInstr(4*1, 32'h00500213); // addi x4,x0,5
        putInstr(4*2, 32'h0021a823); // sw   x2,16(x3)
        putInstr(4*3, 32'h00310463); // beq  x2,x3,+8 (not taken: 10 != 3)
        putInstr(4*4, 32'h00310033); // add  x0,x2,x3
        putInstr(4*5, 32'h403102b3); // sub  x5,x2,x3
        dut.PC.q = 32'd0;

        // 0: add x1,x2,x3 -- combinational reads, then the write lands on posedge
        #1; checkComb("add reads", dut.rs1Val===32'd10 && dut.rs2Val===32'd3 && dut.rfRegWrite===1'b1 && dut.rd===5'd1);
        step; checkCell("add x1,x2,x3", 1, 32'd13);

        // 1: addi x4,x0,5 -- raw rf output is the poison, masked value must be 0
        #1; checkComb("x0 read mask", dut.rdData1===32'd999 && dut.rs1Val===32'd0 && dut.aluIn1===32'd0);
        step; checkCell("addi x4,x0,5", 4, 32'd5);

        // 2: sw -- regWrite=0, so the rd-field bits (imm[4:0]=16) must not write x16
        #1; checkComb("sw no-write", dut.regWrite===1'b0 && dut.rfRegWrite===1'b0 && dut.rd===5'd16);
        step; checkCell("sw leaves x16", 16, 32'd777);

        // 3: beq x2,x3,+8 -- regWrite=0; rd field is imm[4:0]=8, x8 must survive
        #1; checkComb("beq no-write", dut.regWrite===1'b0 && dut.rfRegWrite===1'b0 && dut.rd===5'd8 && dut.rs1Val===32'd10 && dut.rs2Val===32'd3);
        step; checkCell("beq leaves x8", 8, 32'd888);

        // 4: add x0,x2,x3 -- regWrite=1 but rd==0, write must be suppressed entirely
        #1; checkComb("x0 write suppressed", dut.regWrite===1'b1 && dut.rfRegWrite===1'b0 && dut.rd===5'd0);
        step; checkCell("cells[0] poison intact", 0, 32'd999);

        // 5: sub x5,x2,x3
        step; checkCell("sub x5,x2,x3", 5, 32'd7);

        if (errors==0) $display("PASS: registerFile_tb (T7: add/addi/sub writes, x0 read mask + write suppress, sw/beq no-write)");
        else           $display("FAIL: %0d check(s) failed", errors);
        $finish;
    end
endmodule
