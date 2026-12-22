module mux (input sel, i0, i1, output out);
    assign out = (sel == 1 ? i1 :  i0);
    // assign out = (sel ? i1, i0);
endmodule