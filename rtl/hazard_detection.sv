`timescale 1ns/1ps
// Hazard detection.
//
// Load-use stall: the instruction in EX is a load and the instruction in ID
// needs its result in EX. The PC and IF/ID hold for one cycle and a bubble
// goes into ID/EX. After the stall the value is forwarded from MEM/WB.
//
// Control hazard: branches are predicted not taken. A taken branch or a jump
// is resolved in EX (redirect_ex), and the two younger instructions in IF/ID
// and ID/EX are flushed.
//
// A stall and a redirect can never happen together: both need the
// instruction in EX, and a load is never a branch or a jump.
module hazard_detection (
  input  logic       MemRead_ex,
  input  logic [4:0] rd_ex,
  input  logic [4:0] rs1_id,
  input  logic [4:0] rs2_id,
  input  logic       UsesRs1_id,
  input  logic       UsesRs2_id,
  input  logic       redirect_ex,
  output logic       stall,
  output logic       PCWrite,
  output logic       IFIDWrite,
  output logic       IFID_flush,
  output logic       IDEX_flush
);

  assign stall = MemRead_ex && (rd_ex != 5'd0) &&
                 ((UsesRs1_id && (rd_ex == rs1_id)) ||
                  (UsesRs2_id && (rd_ex == rs2_id)));

  assign PCWrite    = ~stall | redirect_ex;
  assign IFIDWrite  = ~stall;
  assign IFID_flush = redirect_ex;
  assign IDEX_flush = redirect_ex | stall;

endmodule
