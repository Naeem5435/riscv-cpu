`timescale 1ns/1ps
// 5-stage pipelined RV32I core.
//
//   IF  -> IF/ID -> ID -> ID/EX -> EX -> EX/MEM -> MEM -> MEM/WB -> WB
//
// - Control is decoded in ID. Its EX, MEM and WB fields travel with the
//   instruction through the pipeline registers.
// - Data hazards: forwarding into EX from EX/MEM and MEM/WB, forwarding of
//   store data in MEM, a one-cycle stall for load-use, and a register file
//   that passes a value being written straight through to a read in ID.
// - Control hazards: predict not taken, resolve branches and jumps in EX,
//   flush IF/ID and ID/EX when the PC is redirected.
//
// The instruction word itself is carried to WB (ir_*). Its fields give rd,
// rs1, rs2 and funct3 in every stage, and the testbench uses ir_wb to see
// when the program has finished.
module top_pipeline #(
  parameter IMEM_DEPTH = 1024,
  parameter DMEM_DEPTH = 1024,
  parameter IMEM_INIT  = ""
) (
  input  logic clk,
  input  logic rst
);

  import riscv_pkg::*;

  // =====================================================================
  // Hazard control signals
  // =====================================================================
  logic stall, PCWrite, IFIDWrite, IFID_flush, IDEX_flush;
  logic redirect_ex;
  logic [31:0] target_ex;

  // =====================================================================
  // IF stage
  // =====================================================================
  logic [31:0] pc_if, pc_next, pc_plus4_if, inst_if;

  program_counter u_pc (
    .clk     (clk),
    .rst     (rst),
    .en      (PCWrite),
    .pc_next (pc_next),
    .pc      (pc_if)
  );

  assign pc_plus4_if = pc_if + 32'd4;
  assign pc_next     = redirect_ex ? target_ex : pc_plus4_if;

  inst_mem #(.DEPTH(IMEM_DEPTH), .INIT_FILE(IMEM_INIT)) u_imem (
    .addr (pc_if),
    .inst (inst_if)
  );

  // =====================================================================
  // IF/ID
  // =====================================================================
  logic [31:0] pc_id, ir_id;

  pipe_reg #(.WIDTH(32)) u_ifid_pc (
    .clk(clk), .rst(rst), .en(IFIDWrite), .flush(IFID_flush),
    .data_in(pc_if), .data_out(pc_id)
  );
  pipe_reg #(.WIDTH(32)) u_ifid_ir (
    .clk(clk), .rst(rst), .en(IFIDWrite), .flush(IFID_flush),
    .data_in(inst_if), .data_out(ir_id)
  );

  // =====================================================================
  // ID stage
  // =====================================================================
  logic        PCSel_id;                       // unused: branches resolve in EX
  logic [2:0]  ImmSel_id;
  logic        BrUn_id, ASel_id, BSel_id, MemRW_id, RegWEn_id;
  logic [3:0]  ALUSel_id;
  logic [1:0]  WBSel_id;
  logic        MemRead_id, Branch_id, Jump_id, UsesRs1_id, UsesRs2_id;
  logic [31:0] rs1_data_id, rs2_data_id, imm_id;

  // write-back signals (driven in the WB stage below)
  logic        RegWEn_wb;
  logic [4:0]  rd_wb;
  logic [31:0] wb_data;

  control_unit u_ctrl (
    .inst    (ir_id),
    .BrEq    (1'b0),
    .BrLT    (1'b0),
    .PCSel   (PCSel_id),
    .ImmSel  (ImmSel_id),
    .BrUn    (BrUn_id),
    .ASel    (ASel_id),
    .BSel    (BSel_id),
    .ALUSel  (ALUSel_id),
    .MemRW   (MemRW_id),
    .RegWEn  (RegWEn_id),
    .WBSel   (WBSel_id),
    .MemRead (MemRead_id),
    .Branch  (Branch_id),
    .Jump    (Jump_id),
    .UsesRs1 (UsesRs1_id),
    .UsesRs2 (UsesRs2_id)
  );

  reg_file #(.BYPASS(1)) u_rf (
    .clk    (clk),
    .rst    (rst),
    .RegWEn (RegWEn_wb),
    .rs1    (ir_id[19:15]),
    .rs2    (ir_id[24:20]),
    .rsW    (rd_wb),
    .dataW  (wb_data),
    .data1  (rs1_data_id),
    .data2  (rs2_data_id)
  );

  imm_gen u_imm (
    .inst   (ir_id),
    .ImmSel (ImmSel_id),
    .imm    (imm_id)
  );

  // =====================================================================
  // ID/EX
  // =====================================================================
  // EX control  : ASel, BSel, ALUSel[3:0], BrUn, Branch, Jump  (9 bits)
  // MEM control : MemRW, MemRead                                (2 bits)
  // WB control  : RegWEn, WBSel[1:0]                            (3 bits)
  logic [31:0] pc_ex, ir_ex, rs1_data_ex, rs2_data_ex, imm_ex;
  logic [8:0]  ctrl_ex_ex;
  logic [1:0]  ctrl_mem_ex;
  logic [2:0]  ctrl_wb_ex;

  pipe_reg #(.WIDTH(32)) u_idex_pc (
    .clk(clk), .rst(rst), .en(1'b1), .flush(IDEX_flush),
    .data_in(pc_id), .data_out(pc_ex)
  );
  pipe_reg #(.WIDTH(32)) u_idex_ir (
    .clk(clk), .rst(rst), .en(1'b1), .flush(IDEX_flush),
    .data_in(ir_id), .data_out(ir_ex)
  );
  pipe_reg #(.WIDTH(32)) u_idex_rs1 (
    .clk(clk), .rst(rst), .en(1'b1), .flush(IDEX_flush),
    .data_in(rs1_data_id), .data_out(rs1_data_ex)
  );
  pipe_reg #(.WIDTH(32)) u_idex_rs2 (
    .clk(clk), .rst(rst), .en(1'b1), .flush(IDEX_flush),
    .data_in(rs2_data_id), .data_out(rs2_data_ex)
  );
  pipe_reg #(.WIDTH(32)) u_idex_imm (
    .clk(clk), .rst(rst), .en(1'b1), .flush(IDEX_flush),
    .data_in(imm_id), .data_out(imm_ex)
  );
  pipe_reg #(.WIDTH(9)) u_idex_ctrl_ex (
    .clk(clk), .rst(rst), .en(1'b1), .flush(IDEX_flush),
    .data_in({ASel_id, BSel_id, ALUSel_id, BrUn_id, Branch_id, Jump_id}),
    .data_out(ctrl_ex_ex)
  );
  pipe_reg #(.WIDTH(2)) u_idex_ctrl_mem (
    .clk(clk), .rst(rst), .en(1'b1), .flush(IDEX_flush),
    .data_in({MemRW_id, MemRead_id}),
    .data_out(ctrl_mem_ex)
  );
  pipe_reg #(.WIDTH(3)) u_idex_ctrl_wb (
    .clk(clk), .rst(rst), .en(1'b1), .flush(IDEX_flush),
    .data_in({RegWEn_id, WBSel_id}),
    .data_out(ctrl_wb_ex)
  );

  // =====================================================================
  // EX stage
  // =====================================================================
  logic        ASel_ex, BSel_ex, BrUn_ex, Branch_ex, Jump_ex;
  logic [3:0]  ALUSel_ex;
  logic        MemRead_ex;
  logic [4:0]  rs1_ex, rs2_ex, rd_ex;
  logic [2:0]  funct3_ex;

  assign {ASel_ex, BSel_ex, ALUSel_ex, BrUn_ex, Branch_ex, Jump_ex} = ctrl_ex_ex;
  assign MemRead_ex = ctrl_mem_ex[0];
  assign rs1_ex     = ir_ex[19:15];
  assign rs2_ex     = ir_ex[24:20];
  assign rd_ex      = ir_ex[11:7];
  assign funct3_ex  = ir_ex[14:12];

  // values from later stages (driven below)
  logic [31:0] alu_mem, pc4_mem;
  logic [1:0]  WBSel_mem;
  logic        RegWEn_mem;
  logic [4:0]  rd_mem, rs2_mem;

  // forwarding
  logic [1:0]  fwd_a, fwd_b;
  logic        fwd_store;
  logic [31:0] fwd_from_mem;
  logic [31:0] rs1_val_ex, rs2_val_ex;

  fwd_logic u_fwd (
    .rs1_ex     (rs1_ex),
    .rs2_ex     (rs2_ex),
    .rs2_mem    (rs2_mem),
    .rd_mem     (rd_mem),
    .RegWEn_mem (RegWEn_mem),
    .rd_wb      (rd_wb),
    .RegWEn_wb  (RegWEn_wb),
    .fwd_a      (fwd_a),
    .fwd_b      (fwd_b),
    .fwd_store  (fwd_store)
  );

  // The value the EX/MEM instruction will write back (PC+4 for jal/jalr).
  // With jumps resolved in EX the instruction after a jump is always
  // flushed, so the PC+4 case is never used today. It is kept so the
  // forwarding stays correct if jumps are ever resolved earlier.
  assign fwd_from_mem = (WBSel_mem == WB_PC4) ? pc4_mem : alu_mem;

  always_comb begin
    case (fwd_a)
      2'd1:    rs1_val_ex = fwd_from_mem;
      2'd2:    rs1_val_ex = wb_data;
      default: rs1_val_ex = rs1_data_ex;
    endcase
    case (fwd_b)
      2'd1:    rs2_val_ex = fwd_from_mem;
      2'd2:    rs2_val_ex = wb_data;
      default: rs2_val_ex = rs2_data_ex;
    endcase
  end

  // branch decision
  logic BrEq_ex, BrLT_ex, br_cond_ex;

  branch_comp u_bc (
    .A    (rs1_val_ex),
    .B    (rs2_val_ex),
    .BrUn (BrUn_ex),
    .BrEq (BrEq_ex),
    .BrLT (BrLT_ex)
  );

  always_comb begin
    case (funct3_ex)
      3'b000:  br_cond_ex = BrEq_ex;      // beq
      3'b001:  br_cond_ex = ~BrEq_ex;     // bne
      3'b100:  br_cond_ex = BrLT_ex;      // blt
      3'b101:  br_cond_ex = ~BrLT_ex;     // bge
      3'b110:  br_cond_ex = BrLT_ex;      // bltu
      3'b111:  br_cond_ex = ~BrLT_ex;     // bgeu
      default: br_cond_ex = 1'b0;
    endcase
  end

  // ALU
  logic [31:0] alu_a_ex, alu_b_ex, alu_ex, pc4_ex;

  assign alu_a_ex = ASel_ex ? pc_ex  : rs1_val_ex;
  assign alu_b_ex = BSel_ex ? imm_ex : rs2_val_ex;

  alu_logic u_alu (
    .A      (alu_a_ex),
    .B      (alu_b_ex),
    .ALUSel (ALUSel_ex),
    .result (alu_ex)
  );

  assign pc4_ex      = pc_ex + 32'd4;
  assign redirect_ex = Jump_ex | (Branch_ex & br_cond_ex);
  assign target_ex   = {alu_ex[31:1], 1'b0};      // jalr clears bit 0

  hazard_detection u_hazard (
    .MemRead_ex  (MemRead_ex),
    .rd_ex       (rd_ex),
    .rs1_id      (ir_id[19:15]),
    .rs2_id      (ir_id[24:20]),
    .UsesRs1_id  (UsesRs1_id),
    .UsesRs2_id  (UsesRs2_id),
    .redirect_ex (redirect_ex),
    .stall       (stall),
    .PCWrite     (PCWrite),
    .IFIDWrite   (IFIDWrite),
    .IFID_flush  (IFID_flush),
    .IDEX_flush  (IDEX_flush)
  );

  // =====================================================================
  // EX/MEM
  // =====================================================================
  logic [31:0] ir_mem, store_data_mem;
  logic [1:0]  ctrl_mem_mem;
  logic [2:0]  ctrl_wb_mem;

  pipe_reg #(.WIDTH(32)) u_exmem_alu (
    .clk(clk), .rst(rst), .en(1'b1), .flush(1'b0),
    .data_in(alu_ex), .data_out(alu_mem)
  );
  pipe_reg #(.WIDTH(32)) u_exmem_sd (
    .clk(clk), .rst(rst), .en(1'b1), .flush(1'b0),
    .data_in(rs2_val_ex), .data_out(store_data_mem)
  );
  pipe_reg #(.WIDTH(32)) u_exmem_pc4 (
    .clk(clk), .rst(rst), .en(1'b1), .flush(1'b0),
    .data_in(pc4_ex), .data_out(pc4_mem)
  );
  pipe_reg #(.WIDTH(32)) u_exmem_ir (
    .clk(clk), .rst(rst), .en(1'b1), .flush(1'b0),
    .data_in(ir_ex), .data_out(ir_mem)
  );
  pipe_reg #(.WIDTH(2)) u_exmem_ctrl_mem (
    .clk(clk), .rst(rst), .en(1'b1), .flush(1'b0),
    .data_in(ctrl_mem_ex), .data_out(ctrl_mem_mem)
  );
  pipe_reg #(.WIDTH(3)) u_exmem_ctrl_wb (
    .clk(clk), .rst(rst), .en(1'b1), .flush(1'b0),
    .data_in(ctrl_wb_ex), .data_out(ctrl_wb_mem)
  );

  // =====================================================================
  // MEM stage
  // =====================================================================
  logic        MemRW_mem;
  logic [31:0] store_data, mem_rdata;

  assign MemRW_mem               = ctrl_mem_mem[1];
  assign {RegWEn_mem, WBSel_mem} = ctrl_wb_mem;
  assign rd_mem                  = ir_mem[11:7];
  assign rs2_mem                 = ir_mem[24:20];

  assign store_data = fwd_store ? wb_data : store_data_mem;

  data_mem #(.DEPTH(DMEM_DEPTH)) u_dmem (
    .clk    (clk),
    .MemRW  (MemRW_mem),
    .funct3 (ir_mem[14:12]),
    .addr   (alu_mem),
    .dataW  (store_data),
    .dataR  (mem_rdata)
  );

  // =====================================================================
  // MEM/WB
  // =====================================================================
  logic [31:0] alu_wb, mrd_wb, pc4_wb, ir_wb;
  logic [2:0]  ctrl_wb_wb;
  logic [1:0]  WBSel_wb;

  pipe_reg #(.WIDTH(32)) u_memwb_alu (
    .clk(clk), .rst(rst), .en(1'b1), .flush(1'b0),
    .data_in(alu_mem), .data_out(alu_wb)
  );
  pipe_reg #(.WIDTH(32)) u_memwb_mrd (
    .clk(clk), .rst(rst), .en(1'b1), .flush(1'b0),
    .data_in(mem_rdata), .data_out(mrd_wb)
  );
  pipe_reg #(.WIDTH(32)) u_memwb_pc4 (
    .clk(clk), .rst(rst), .en(1'b1), .flush(1'b0),
    .data_in(pc4_mem), .data_out(pc4_wb)
  );
  pipe_reg #(.WIDTH(32)) u_memwb_ir (
    .clk(clk), .rst(rst), .en(1'b1), .flush(1'b0),
    .data_in(ir_mem), .data_out(ir_wb)
  );
  pipe_reg #(.WIDTH(3)) u_memwb_ctrl_wb (
    .clk(clk), .rst(rst), .en(1'b1), .flush(1'b0),
    .data_in(ctrl_wb_mem), .data_out(ctrl_wb_wb)
  );

  // =====================================================================
  // WB stage
  // =====================================================================
  assign {RegWEn_wb, WBSel_wb} = ctrl_wb_wb;
  assign rd_wb                 = ir_wb[11:7];

  always_comb begin
    case (WBSel_wb)
      WB_MEM:  wb_data = mrd_wb;
      WB_PC4:  wb_data = pc4_wb;
      default: wb_data = alu_wb;
    endcase
  end

endmodule
