// T4 unit test: each immediate format checked by hand on a known instruction
// (all formats sign-extend from bit 31, so every format has a negative case;
// a positive-only case cannot distinguish sign- from zero-extension).
module immGen_tb;

    reg [31:0] instruction;
    wire [31:0] immI, immS, immB, immJ, imm;

    immGen dut (.instruction(instruction),
                .immI(immI), .immS(immS), .immB(immB), .immJ(immJ), .imm(imm));

    integer errors;

    // fmt: 0=I, 1=S, 2=B, 3=J, 4=R-type fallthrough (imm must equal immI)
    task run;
        input [31:0] instr;
        input [31:0] expected;
        input integer fmt;
        input [8*24-1:0] name;
        reg [31:0] got;
        begin
            instruction = instr;
            #1;
            if (imm !== expected) begin
                errors = errors + 1;
                $display("FAIL: %0s imm=%h, expected %h", name, imm, expected);
            end else begin
                $display("OK: %0s imm=%h", name, imm);
            end
            got = (fmt == 0) ? immI :
                  (fmt == 1) ? immS :
                  (fmt == 2) ? immB :
                  (fmt == 3) ? immJ : immI;
            if (got !== expected) begin
                errors = errors + 1;
                $display("FAIL: %0s format output=%h, expected %h", name, got, expected);
            end
        end
    endtask

    initial begin
        errors = 0;
        instruction = 32'd0;

        // I-type: addi x1,x0,5  /  addi x1,x0,-1
        run(32'h00500093, 32'd5,          0, "addi x1,x0,5");
        run(32'hFFF00093, 32'hFFFFFFFF,   0, "addi x1,x0,-1");

        // S-type: sw x2,8(x1)  /  sw x2,-4(x1)
        run(32'h0020A423, 32'd8,          1, "sw x2,8(x1)");
        run(32'hFE20AE23, 32'hFFFFFFFC,   1, "sw x2,-4(x1)");

        // B-type: beq x1,x1,8  /  beq x1,x0,-4
        run(32'h00108463, 32'd8,          2, "beq x1,x1,8");
        run(32'hFE008EE3, 32'hFFFFFFFC,   2, "beq x1,x0,-4");

        // J-type: jal x1,8  /  jal x1,-4
        run(32'h008000EF, 32'd8,          3, "jal x1,8");
        run(32'hFFDFF0EF, 32'hFFFFFFFC,   3, "jal x1,-4");

        // R-type fallthrough: add x1,x2,x3 -> imm == immI == instr[31:20] == 3 (unused)
        run(32'h003100B3, 32'd3,          4, "add x1,x2,x3");

        if (errors == 0)
            $display("PASS: all immediate formats correct (I/S/B/J, signed)");
        else
            $display("FAIL: %0d immediate check(s) failed", errors);

        $finish;
    end
endmodule
