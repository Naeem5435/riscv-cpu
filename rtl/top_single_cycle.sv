`timescale 1ns/1ps
// Single-cycle RV32I core.
// Every instruction finishes in one clock cycle.
module top_single_cycle #(
  parameter IMEM_DEPTH = 1024,
  parameter DMEM_DEPTH = 1024,
  parameter IMEM_INIT  = ""
) (
  input  logic clk,
  input  logic rst
);

  import riscv_pkg::*;

  logic [31:0] pc, pc_next, pc_plus4;
  logic [31:0] inst, imm;
  logic [31:0] data1, data2;
  logic [31:0] alu_a, alu_b, alu_out;
  logic [31:0] mem_rdata, wb_data;

  logic        PCSel, BrUn, ASel, BSel, MemRW, RegWEn;
  logic        BrEq, BrLT;
  logic        MemRead, Branch, Jump, UsesRs1, UsesRs2;   // pipeline only
  logic [2:0]  ImmSel;
  logic [3:0]  ALUSel;
  logic [1:0]  WBSel;

  // ---------------- fetch ----------------
  program_counter u_pc (
    .clk     (clk),
    .rst     (rst),
    .en      (1'b1),
    .pc_next (pc_next),
    .pc      (pc)
  );

  assign pc_plus4 = pc + 32'd4;
  // jalr clears bit 0 of the target. Branch and jal targets are already even.
  assign pc_next  = PCSel ? {alu_out[31:1], 1'b0} : pc_plus4;

  inst_mem #(.DEPTH(IMEM_DEPTH), .INIT_FILE(IMEM_INIT)) u_imem (
    .addr (pc),
    .inst (inst)
  );

  // ---------------- decode ----------------
  control_unit u_ctrl (
    .inst    (inst),
    .BrEq    (BrEq),
    .BrLT    (BrLT),
    .PCSel   (PCSel),
    .ImmSel  (ImmSel),
    .BrUn    (BrUn),
    .ASel    (ASel),
    .BSel    (BSel),
    .ALUSel  (ALUSel),
    .MemRW   (MemRW),
    .RegWEn  (RegWEn),
    .WBSel   (WBSel),
    .MemRead (MemRead),
    .Branch  (Branch),
    .Jump    (Jump),
    .UsesRs1 (UsesRs1),
    .UsesRs2 (UsesRs2)
  );

  reg_file #(.BYPASS(0)) u_rf (
    .clk    (clk),
    .rst    (rst),
    .RegWEn (RegWEn),
    .rs1    (inst[19:15]),
    .rs2    (inst[24:20]),
    .rsW    (inst[11:7]),
    .dataW  (wb_data),
    .data1  (data1),
    .data2  (data2)
  );

  imm_gen u_imm (
    .inst   (inst),
    .ImmSel (ImmSel),
    .imm    (imm)
  );

  // ---------------- execute ----------------
  branch_comp u_bc (
    .A    (data1),
    .B    (data2),
    .BrUn (BrUn),
    .BrEq (BrEq),
    .BrLT (BrLT)
  );

  assign alu_a = ASel ? pc  : data1;
  assign alu_b = BSel ? imm : data2;

  alu_logic u_alu (
    .A      (alu_a),
    .B      (alu_b),
    .ALUSel (ALUSel),
    .result (alu_out)
  );

  // ---------------- memory ----------------
  // No stores while in reset.
  data_mem #(.DEPTH(DMEM_DEPTH)) u_dmem (
    .clk    (clk),
    .MemRW  (MemRW & ~rst),
    .funct3 (inst[14:12]),
    .addr   (alu_out),
    .dataW  (data2),
    .dataR  (mem_rdata)
  );

  // ---------------- write back ----------------
  always_comb begin
    case (WBSel)
      WB_MEM:  wb_data = mem_rdata;
      WB_PC4:  wb_data = pc_plus4;
      default: wb_data = alu_out;
    endcase
  end

endmodule
