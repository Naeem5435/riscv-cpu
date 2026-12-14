`timescale 1ns/1ps
// Forwarding unit.
//
// fwd_a / fwd_b pick the value of rs1 / rs2 used in the EX stage:
//   0 = value read in ID (no hazard)
//   1 = from EX/MEM (the instruction one ahead)
//   2 = from MEM/WB (the instruction two ahead)
// EX/MEM wins when both match, because it holds the newer value.
// Nothing is forwarded for x0 or from instructions that don't write a register.
//
// fwd_store forwards the write-back value into the store data in the MEM stage.
// It covers a load followed straight away by a store of the loaded value,
// so that case needs no stall.
module fwd_logic (
  input  logic [4:0] rs1_ex,
  input  logic [4:0] rs2_ex,
  input  logic [4:0] rs2_mem,
  input  logic [4:0] rd_mem,
  input  logic       RegWEn_mem,
  input  logic [4:0] rd_wb,
  input  logic       RegWEn_wb,
  output logic [1:0] fwd_a,
  output logic [1:0] fwd_b,
  output logic       fwd_store
);

  logic mem_writes, wb_writes;

  assign mem_writes = RegWEn_mem && (rd_mem != 5'd0);
  assign wb_writes  = RegWEn_wb  && (rd_wb  != 5'd0);

  always_comb begin
    if (mem_writes && (rd_mem == rs1_ex))
      fwd_a = 2'd1;
    else if (wb_writes && (rd_wb == rs1_ex))
      fwd_a = 2'd2;
    else
      fwd_a = 2'd0;

    if (mem_writes && (rd_mem == rs2_ex))
      fwd_b = 2'd1;
    else if (wb_writes && (rd_wb == rs2_ex))
      fwd_b = 2'd2;
    else
      fwd_b = 2'd0;
  end

  assign fwd_store = wb_writes && (rd_wb == rs2_mem);

endmodule
