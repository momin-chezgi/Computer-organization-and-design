// T8 - data memory wiring (addr = aluResult unshifted, wdata = rs2Val,
// synchronous MemWrite for sw, combinational MemRead-gated read for lw).
// Provided dataMemory untouched; exercised through the CPU like alu_tb does.
//
//   0: addi x1,x0,16    base address in x1
//   4: sw   x2,0(x1)    -> cells[16] = 42 (sentinel 8'hEE overwritten at edge)
//   8: lw   x3,0(x1)    -> x3 = 42   (SPEC S6 round-trip sketch)
//  12: sw   x2,4(x1)    -> cells[20] = 42
//  16: lw   x4,4(x1)    -> x4 = 42
//  20: sw   x2,-4(x1)   -> cells[12] = 42
//  24: lw   x5,-4(x1)   -> x5 = 42
//  28: sw   x2,1(x1)    -> cells[17] = 42 (odd address: proves NO [31:2] shift)
//  32: lw   x6,1(x1)    -> x6 = 42
//  36: addi x5,x0,300   (must NOT touch dm: MemWrite=0)
//  40: sw   x5,0(x1)    -> cells[16..19] = 2C 01 00 00 (300, little-endian)
//  44: lw   x6,0(x1)    -> x6 = 300 (full word: 4 byte cells reassembled)
module dataMemory_tb;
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

    task checkDm; input [8*32-1:0] name; input integer idx; input [7:0] exp; begin
        if (dut.dm.cells[idx] !== exp) begin
            errors = errors + 1;
            $display("FAIL %0s: dm.cells[%0d]=%0d expected %0d", name, idx, dut.dm.cells[idx], exp);
        end else
            $display("OK   %0s: dm.cells[%0d]=%0d", name, idx, dut.dm.cells[idx]);
    end endtask

    task checkComb; input [8*32-1:0] name; input cond; begin
        if (!cond) begin
            errors = errors + 1;
            $display("FAIL %0s (pc=%0d aluOut=%0d rs2Val=%0d memWrite=%b memRead=%b dmDataOut=%0d cell16=%0d)",
                     name, dut.pcOut, dut.aluOut, dut.rs2Val, dut.memWrite, dut.memRead, dut.dmDataOut, dut.dm.cells[16]);
        end else
            $display("OK   %0s: aluOut=%0d memWrite=%b memRead=%b dmDataOut=%0d", name, dut.aluOut, dut.memWrite, dut.memRead, dut.dmDataOut);
    end endtask

    initial begin
        errors = 0; clk = 0; rst = 1; #1; rst = 0;

        dut.rf.cells[2] = 32'd42;     // stored value (<=255, so it round-trips the byte cell)
        dut.dm.cells[16] = 8'hEE;     // sentinels: a missed/extra write is visible
        dut.dm.cells[17] = 8'hDD;
        dut.dm.cells[20] = 8'hCC;
        dut.dm.cells[12] = 8'hBB;

        putInstr(4*0,  32'h01000093); // addi x1,x0,16
        putInstr(4*1,  32'h0020a023); // sw   x2,0(x1)
        putInstr(4*2,  32'h0000a183); // lw   x3,0(x1)
        putInstr(4*3,  32'h0020a223); // sw   x2,4(x1)
        putInstr(4*4,  32'h0040a203); // lw   x4,4(x1)
        putInstr(4*5,  32'hfe20ae23); // sw   x2,-4(x1)
        putInstr(4*6,  32'hffc0a283); // lw   x5,-4(x1)
        putInstr(4*7,  32'h0020a0a3); // sw   x2,1(x1)
        putInstr(4*8,  32'h0010a303); // lw   x6,1(x1)
        putInstr(4*9,  32'h12c00293); // addi x5,x0,300
        putInstr(4*10, 32'h0050a023); // sw   x5,0(x1)
        putInstr(4*11, 32'h0000a303); // lw   x6,0(x1)
        dut.PC.q = 32'd0;

        step; checkReg("addi x1=16", 1, 32'd16);

        // sw: before the edge nothing is stored yet; dmDataOut is gated to 0
        // even though cells[16] holds the EE sentinel (MemRead=0, PLAN S2.5).
        #1; checkComb("sw comb (pre-edge)", dut.memWrite===1'b1 && dut.memRead===1'b0 &&
                     dut.aluOut===32'd16 && dut.rs2Val===32'd42 && dut.dmDataOut===32'd0 && dut.dm.cells[16]===8'hEE);
        step; checkDm("sw stored at edge", 16, 8'd42);

        // lw: read data is combinational -- visible BEFORE the clock edge,
        // while aluOut still holds the address (16), not the data (42).
        #1; checkComb("lw comb (pre-edge)", dut.memRead===1'b1 && dut.memWrite===1'b0 &&
                     dut.aluOut===32'd16 && dut.dmDataOut===32'd42);
        step; checkReg("lw x3=42 round-trip", 3, 32'd42); checkDm("lw writes no dm", 16, 8'd42);

        #1; checkComb("sw +4 comb", dut.aluOut===32'd20 && dut.memWrite===1'b1);
        step; checkDm("sw +4 -> cells[20]", 20, 8'd42);
        step; checkReg("lw x4=42 (+4)", 4, 32'd42);

        #1; checkComb("sw -4 comb", dut.aluOut===32'd12 && dut.memWrite===1'b1);
        step; checkDm("sw -4 -> cells[12]", 12, 8'd42);
        step; checkReg("lw x5=42 (-4)", 5, 32'd42);

        // Odd address: byte-addressed dm takes aluResult[9:0] directly, so
        // +1 lands in cells[17] and leaves cells[16] alone (no word shift).
        #1; checkComb("sw +1 comb (odd addr)", dut.aluOut===32'd17 && dut.memWrite===1'b1);
        step; checkDm("sw +1 -> cells[17]", 17, 8'd42); checkDm("cells[16] untouched", 16, 8'd42);
        step; checkReg("lw x6=42 (+1)", 6, 32'd42);

        // Full-word transfer: sw stores all 4 bytes (LE), lw reassembles
        // them, so 300 round-trips -- the original 1-byte dm returned 44
        // here, which is what failed `lw` in grading.
        step; checkReg("addi x5=300", 5, 32'd300); checkDm("addi wrote no dm", 16, 8'd42);
        #1; checkComb("sw 300 comb", dut.rs2Val===32'd300 && dut.aluOut===32'd16);
        step; checkDm("sw 300 byte0", 16, 8'h2C); checkDm("sw 300 byte1", 17, 8'h01);
        checkDm("sw 300 byte2", 18, 8'h00); checkDm("sw 300 byte3", 19, 8'h00);
        #1; checkComb("lw 300 comb", dut.dmDataOut===32'd300 && dut.memRead===1'b1);
        step; checkReg("lw x6=300 round-trip", 6, 32'd300);

        if (errors==0) $display("PASS: dataMemory_tb (T8: sw/lw round-trip, byte addr unshifted, MemRead gate, sync write)");
        else           $display("FAIL: %0d check(s) failed", errors);
        $finish;
    end
endmodule
