module fulladder (input a, b, cin, output s, cout);
    // wire w0, w1, w2;
    xor xor2 (s, w0, cin); // assign s = w0 ^ cin;
    and and1 (w1, w0, cin); // assign w1 = w0 & cin;
    and and2 (w2, a, b);
    or or1 (cout, w1, w2); // assign cout = (w0 & cin) | w2;
    xor xor1 (w0, a, b);
endmodule


