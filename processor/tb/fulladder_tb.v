module fulladder_tb;
    reg  a, b, cin;
    wire s, cout;

    fulladder dut (
        .a(a),
        .b(b),
        .cin(cin),
        .s(s),
        .cout(cout)
    );

    integer ia;
    integer ib;
    integer ic;
    integer errors;
    reg [1:0] expected; // {cout, s}

    initial begin
        errors = 0;

        // Exhaustive test: all 2 x 2 x 2 = 8 input combinations.
        for (ia = 0; ia < 2; ia = ia + 1) begin
            for (ib = 0; ib < 2; ib = ib + 1) begin
                for (ic = 0; ic < 2; ic = ic + 1) begin
                    a = ia;
                    b = ib;
                    cin = ic;
                    #1;

                    expected = {1'b0, a} + {1'b0, b} + {1'b0, cin};

                    if ({cout, s} !== expected) begin
                        errors = errors + 1;
                        $display("FAIL: a=%0d b=%0d cin=%0d -> s=%0d cout=%0d, expected s=%0d cout=%0d",
                                 a, b, cin, s, cout, expected[0], expected[1]);
                    end else begin
                        $display("a=%0d b=%0d cin=%0d -> s=%0d cout=%0d", a, b, cin, s, cout);
                    end
                end
            end
        end

        if (errors == 0)
            $display("PASS: all 8 tests passed");
        else
            $display("FAIL: %0d of 8 tests failed", errors);

        $finish;
    end
endmodule
