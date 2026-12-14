`timescale 1ns/1ps
// ALU for RV32I. Shifts use the low 5 bits of B.
module alu_logic (
  input  logic [31:0] A,
  input  logic [31:0] B,
  input  logic [3:0]  ALUSel,
  output logic [31:0] result
);

  import riscv_pkg::*;

  logic [31:0] sra_result;
  assign sra_result = $signed(A) >>> B[4:0];

  always_comb begin
    case (ALUSel)
      ALU_ADD:   result = A + B;
      ALU_SUB:   result = A - B;
      ALU_SLL:   result = A << B[4:0];
      ALU_SLT:   result = {31'd0, ($signed(A) < $signed(B))};
      ALU_SLTU:  result = {31'd0, (A < B)};
      ALU_XOR:   result = A ^ B;
      ALU_SRL:   result = A >> B[4:0];
      ALU_SRA:   result = sra_result;
      ALU_OR:    result = A | B;
      ALU_AND:   result = A & B;
      ALU_PASSB: result = B;
      default:   result = 32'd0;
    endcase
  end

endmodule
