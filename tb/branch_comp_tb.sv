`timescale 1ns/1ps
// Signed and unsigned comparisons on edge values and random inputs.
module branch_comp_tb #(parameter STANDALONE = 1);

  logic [31:0] A, B;
  logic        BrUn, BrEq, BrLT;
  int  checks = 0, errors = 0;
  bit  done = 0;

  branch_comp dut (.A(A), .B(B), .BrUn(BrUn), .BrEq(BrEq), .BrLT(BrLT));

  task automatic check(input logic [31:0] a, input logic [31:0] b, input logic un);
    logic want_eq, want_lt;
    A = a; B = b; BrUn = un;
    #1;
    want_eq = (a == b);
    // signed compare done by flipping the sign bits and comparing unsigned
    want_lt = un ? (a < b) : ((a ^ 32'h80000000) < (b ^ 32'h80000000));
    checks++;
    if (BrEq !== want_eq || BrLT !== want_lt) begin
      errors++;
      if (errors <= 10)
        $display("  branch_comp: A=%08h B=%08h BrUn=%b got eq=%b lt=%b want eq=%b lt=%b",
                 a, b, un, BrEq, BrLT, want_eq, want_lt);
    end
  endtask

  logic [31:0] edges [0:5];

  initial begin
    edges[0] = 32'h00000000; edges[1] = 32'h00000001; edges[2] = 32'hFFFFFFFF;
    edges[3] = 32'h7FFFFFFF; edges[4] = 32'h80000000; edges[5] = 32'h80000001;
    for (int u = 0; u < 2; u++) begin
      for (int i = 0; i < 6; i++)
        for (int j = 0; j < 6; j++)
          check(edges[i], edges[j], u[0]);
      for (int k = 0; k < 2000; k++) begin
        A = $random;
        check(A, (k % 5 == 0) ? A : $random, u[0]);
      end
    end

    if (errors == 0) $display("PASS branch_comp       (%0d checks)", checks);
    else             $display("FAIL branch_comp       (%0d of %0d checks failed)", errors, checks);
    done = 1;
    if (STANDALONE) $finish;
  end

endmodule
