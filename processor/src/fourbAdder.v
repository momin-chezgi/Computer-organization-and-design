module fourbAdder (input [3:0] a, b, output [3:0] s, output cout);
    wire w0, w1, w2; // carries between f0->f1, f1->f2, f2->f3
    fulladder f0 (
        .a(a[0]),
        .b(b[0]),
        .cin(1'b0), //1'b0 // 1'd0 // 4'hf
        .s(s[0]),
        .cout(w0)
    );
    fulladder f1 (
        .a(a[1]),
        .b(b[1]),
        .cin(w0), //1'b0 // 1'd0 // 4'hf
        .s(s[1]),
        .cout(w1)
    );
    fulladder f2 (
        .a(a[2]),
        .b(b[2]),
        .cin(w1), //1'b0 // 1'd0 // 4'hf
        .s(s[2]),
        .cout(w2)
    );
    fulladder f3 (
        .a(a[3]),
        .b(b[3]),
        .cin(w2), //1'b0 // 1'd0 // 4'hf
        .s(s[3]),
        .cout(cout)
    );

    // fulladder f[3:0] (); // array of instances
    // for generate

endmodule