`timescale 1ns/1ps
// Branch comparator. BrUn = 1 compares unsigned, 0 compares signed.
module branch_comp (
  input  logic [31:0] A,
  input  logic [31:0] B,
  input  logic        BrUn,
  output logic        BrEq,
  output logic        BrLT
);

  logic lt_signed, lt_unsigned;

  assign lt_signed   = $signed(A) < $signed(B);
  assign lt_unsigned = A < B;

  assign BrEq = (A == B);
  assign BrLT = BrUn ? lt_unsigned : lt_signed;

endmodule
