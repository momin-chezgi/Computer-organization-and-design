module fourbAdder_tb;
    reg  [3:0] a;
    reg  [3:0] b;
    wire [3:0] s;
    wire       cout;

    fourbAdder dut (
        .a(a),
        .b(b),
        .s(s),
        .cout(cout)
    );

    integer i;
    integer j;
    integer errors;
    reg [4:0] expected; // {cout, s}

    initial begin
        errors = 0;

        // Exhaustive test: all 16 x 16 = 256 input combinations.
        // (This covers every case random testing might hit.)
        for (i = 0; i < 16; i = i + 1) begin
            for (j = 0; j < 16; j = j + 1) begin
                a = i;
                b = j;
                #1;

                expected = {1'b0, a} + {1'b0, b};

                if ({cout, s} !== expected) begin
                    errors = errors + 1;
                    $display("FAIL: %0d + %0d = %0d (carry %0d), expected %0d (carry %0d)",
                             a, b, s, cout, expected[3:0], expected[4]);
                end else begin
                    $display("%0d + %0d = %0d (with carry %0d)", a, b, s, cout);
                end
            end
        end

        if (errors == 0)
            $display("PASS: all 256 tests passed");
        else
            $display("FAIL: %0d of 256 tests failed", errors);

        $finish;
    end
endmodule
