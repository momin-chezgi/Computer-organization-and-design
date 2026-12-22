module generateAdder (input [3:0] a, b, output [3:0] s, output cout);
    wire [5:0] w;
    assign w[0] = 0;
    assign cout = w[4];
    genvar i;
    generate
        for (i = 0; i < 4; i = i + 1) begin
            fulladder f (
                .a(a[i]),
                .b(b[i]),
                .cin(w[i]),
                .s(s[i]),
                .cout(w[i+1])
            );
        end
    endgenerate
endmodule