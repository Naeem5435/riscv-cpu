`timescale 1ns/1ps
// Register file: 32 x 32-bit, two combinational read ports, one write port.
// x0 always reads 0. Writes happen on the rising edge when RegWEn = 1.
// BYPASS = 1 returns dataW on a read of the register being written in the
// same cycle. The pipeline needs this (write back and decode in one cycle).
// The single-cycle core must use BYPASS = 0, or it would form a loop.
module reg_file #(
  parameter BYPASS = 0
) (
  input  logic        clk,
  input  logic        rst,
  input  logic        RegWEn,
  input  logic [4:0]  rs1,
  input  logic [4:0]  rs2,
  input  logic [4:0]  rsW,
  input  logic [31:0] dataW,
  output logic [31:0] data1,
  output logic [31:0] data2
);

  logic [31:0] regs [0:31];

  always_ff @(posedge clk) begin
    if (rst) begin
      for (int i = 0; i < 32; i++)
        regs[i] <= 32'd0;
    end else if (RegWEn && (rsW != 5'd0)) begin
      regs[rsW] <= dataW;
    end
  end

  logic fwd1, fwd2;
  assign fwd1 = (BYPASS != 0) && RegWEn && (rsW == rs1);
  assign fwd2 = (BYPASS != 0) && RegWEn && (rsW == rs2);

  assign data1 = (rs1 == 5'd0) ? 32'd0 : (fwd1 ? dataW : regs[rs1]);
  assign data2 = (rs2 == 5'd0) ? 32'd0 : (fwd2 ? dataW : regs[rs2]);

endmodule
