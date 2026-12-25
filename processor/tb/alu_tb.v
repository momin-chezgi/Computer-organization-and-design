//   1. Directed unit checks of alu (add/sub/zero), incl. the beq-equal case.
//   2. Checked random loop: 100 random (a, b, c) vectors compared against
//      a Verilog-computed expected result (the old tb only $displayed `o`).
//   3. CPU-level T6 exit checks: ALU result correct for all 8 instructions.
//      These poke dut.PC.q to fetch each instruction combinationally
module alu_tb;
    reg clk, rst;
    cpu dut (.clk(clk), .rst(rst));
    integer errors;

    // unit ALU instance (1-bit control: 0 = add, 1 = sub)
    reg [31:0] a, b; reg c; wire [31:0] o; wire zeroU;
    alu aluInstance (.a(a), .b(b), .c(c), .o(o), .zero(zeroU));

    reg [31:0] expected;
    integer i;

    task putInstr; input [31:0] addr; input [31:0] instr; begin
        dut.im.cells[addr[9:0]]   = instr[7:0];
        dut.im.cells[addr[9:0]+1] = instr[15:8];
        dut.im.cells[addr[9:0]+2] = instr[23:16];
        dut.im.cells[addr[9:0]+3] = instr[31:24];
    end endtask

    task checkCPU; input [127:0] name; input [31:0] expOut; input expZero; input chkOut; begin
        #1;
        if (chkOut && dut.aluOut !== expOut) begin
            errors = errors + 1;
            $display("FAIL %0s: aluOut=%0d (a=%0d b=%0d c=%b) expected %0d", name, dut.aluOut, dut.aluIn1, dut.aluIn2, dut.aluControl, expOut);
        end else if (chkOut && dut.zero !== expZero) begin // chkOut=0 (jal): result & zero are don't-care
            errors = errors + 1;
            $display("FAIL %0s: zero=%b expected %b (aluOut=%0d)", name, dut.zero, expZero, dut.aluOut);
        end else
            $display("OK   %0s: aluIn1=%0d aluIn2=%0d aluControl=%b aluOut=%0d zero=%b", name, dut.aluIn1, dut.aluIn2, dut.aluControl, dut.aluOut, dut.zero);
    end endtask

    initial begin
        errors = 0; clk = 0; rst = 1; #1; rst = 0;

        // ---- 1. directed unit: add/sub/zero, incl. equal ----
        a=32'd10; b=32'd3; c=1'b0; #1;
        if (o!==32'd13 || zeroU!==0) begin errors=errors+1; $display("FAIL unit add: o=%0d zero=%b", o, zeroU); end
        else $display("OK   unit add 10+3=13 zero=0");
        c=1'b1; #1;
        if (o!==32'd7 || zeroU!==0) begin errors=errors+1; $display("FAIL unit sub: o=%0d zero=%b", o, zeroU); end
        else $display("OK   unit sub 10-3=7 zero=0");
        a=32'd3; b=32'd3; #1;
        if (o!==32'd0 || zeroU!==1) begin errors=errors+1; $display("FAIL unit sub-eq: o=%0d zero=%b", o, zeroU); end
        else $display("OK   unit sub 3-3=0 zero=1 (beq taken condition)");
        a=32'd0; b=32'd1; c=1'b0; #1;
        if (o!==32'd1 || zeroU!==0) begin errors=errors+1; $display("FAIL unit add0: o=%0d zero=%b", o, zeroU); end
        else $display("OK   unit add 0+1=1 zero=0");

        for (i = 0; i < 100; i = i + 1) begin
            a = $urandom;
            b = $urandom;
            c = $urandom;
            #1;
            expected = c ? (a - b) : (a + b);
            if (o !== expected || zeroU !== (expected == 32'd0)) begin
                errors = errors + 1;
                $display("FAIL random i=%0d: a=%0d b=%0d c=%b o=%0d expected=%0d zero=%b", i, a, b, c, o, expected, zeroU);
            end
        end
        $display("OK   random loop: 100 checked vectors (a op b vs expected)");

        dut.rf.cells[2] = 32'd10;
        dut.rf.cells[3] = 32'd3;
        putInstr(4*0, 32'h003102b3); // add  x5,x2,x3      -> 10+3
        putInstr(4*1, 32'h403102b3); // sub  x5,x2,x3      -> 10-3
        putInstr(4*2, 32'h00510293); // addi x5,x2,5       -> 10+5
        putInstr(4*3, 32'h01012283); // lw   x5,16(x2)     -> addr 26
        putInstr(4*4, 32'h0021a823); // sw   x2,16(x3)     -> addr 3+16=19
        putInstr(4*5, 32'h008000ef); // jal  x1,+8         -> ALU result unused (next-PC/link is T10, see nextPC_tb)
        putInstr(4*6, 32'h000100e7); // jalr x1,x2,0       -> target 10+0 (&~1 is T10)
        putInstr(4*7, 32'h00310463); // beq  x2,x3,+8      -> 10-3 != 0
        putInstr(4*8, 32'h00210463); // beq  x2,x2,+8      -> 10-10 == 0

        dut.PC.q = 32'd0;  checkCPU("add",  32'd13, 1'b0, 1'b1);
        dut.PC.q = 32'd4;  checkCPU("sub",  32'd7,  1'b0, 1'b1);
        dut.PC.q = 32'd8;  checkCPU("addi", 32'd15, 1'b0, 1'b1);
        dut.PC.q = 32'd12; checkCPU("lw",   32'd26, 1'b0, 1'b1);
        dut.PC.q = 32'd16; checkCPU("sw",   32'd19, 1'b0, 1'b1);
        dut.PC.q = 32'd20; checkCPU("jal",  32'd0,  dut.zero, 1'b0); // control only: add/rs2 path, result unused
        if (dut.aluControl!==1'b0 || dut.aluSrc!==1'b0) begin errors=errors+1; $display("FAIL jal control: aluControl=%b aluSrc=%b", dut.aluControl, dut.aluSrc); end
        dut.PC.q = 32'd24; checkCPU("jalr", 32'd10, 1'b0, 1'b1);
        dut.PC.q = 32'd28; checkCPU("beq-not-taken", 32'd7, 1'b0, 1'b1);
        dut.PC.q = 32'd32; checkCPU("beq-taken",     32'd0, 1'b1, 1'b1);

        if (errors==0) $display("PASS: combined alu_tb (directed + 100 random + 8 CPU instructions)");
        else           $display("FAIL: %0d check(s) failed", errors);
        $finish;
    end
endmodule