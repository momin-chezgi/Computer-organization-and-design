`define period 10
module cpu_tb;

    reg clk, rst;

    cpu dut (.clk(clk), .rst(rst));

    always #(`period/2) clk = ~clk;

    initial begin
        clk = 0;
        rst = 1;
        #1;
        rst = 0;
        #`period;
        $display ("%h = %h + %h", dut.rf.cells[1], dut.rf.cells[2], dut.rf.cells[3]); // 915 = 237 + 678
    end
endmodule