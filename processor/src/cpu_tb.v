`define period 10
module cpu_tb;

    reg clk, rst;

    cpu dut (.clk(clk), .rst(rst));

    integer i;
    integer errors;
    reg [31:0] expectedPC;

    initial begin
        errors = 0;
        clk = 0;
        rst = 1; // active-high reset: PC register clears pcOut to 0
        #1;

        if (dut.pcOut !== 32'd0) begin
            errors = errors + 1;
            $display("FAIL: after reset PC=%0d, expected 0", dut.pcOut);
        end

        rst = 0;

        // Each iteration checks the current PC, then applies one clock edge.
        // T2 skeleton next-PC is always pcOut + 4, so PC walks 0, 4, 8, ...
        for (i = 0; i < 5; i = i + 1) begin
            expectedPC = i * 4;

            if (dut.pcOut !== expectedPC) begin
                errors = errors + 1;
                $display("FAIL: PC=%0d, expected %0d", dut.pcOut, expectedPC);
            end else begin
                $display("PC=%0d OK", dut.pcOut);
            end

            clk = 1; // posedge clk: PC loads pcIn (= pcOut + 4)
            #(`period/2);
            clk = 0;
            #(`period/2);
        end

        if (dut.pcOut !== 32'd20) begin
            errors = errors + 1;
            $display("FAIL: after 5 clock edges PC=%0d, expected 20", dut.pcOut);
        end else begin
            $display("PC=%0d OK (after 5 clock edges)", dut.pcOut);
        end

        if (errors == 0)
            $display("PASS: PC walked 0, 4, 8, 12, 16, 20 past reset");
        else
            $display("FAIL: %0d PC check(s) failed", errors);

        $finish;
    end
endmodule
