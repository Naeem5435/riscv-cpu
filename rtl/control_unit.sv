`timescale 1ns/1ps
// Control unit for RV32I.
//
// Outputs used by the single-cycle core:
//   PCSel   0 = PC+4, 1 = ALU result (taken branch or jump)
//   ImmSel  immediate format (see riscv_pkg)
//   BrUn    1 = unsigned branch compare
//   ASel    0 = rs1, 1 = PC
//   BSel    0 = rs2, 1 = immediate
//   ALUSel  ALU operation
//   MemRW   1 = store
//   RegWEn  1 = write rd
//   WBSel   0 = memory, 1 = ALU, 2 = PC+4
//
// Extra outputs used by the pipeline:
//   MemRead  instruction is a load (for the load-use hazard check)
//   Branch   instruction is a conditional branch
//   Jump     instruction is jal or jalr
//   UsesRs1  instruction reads rs1
//   UsesRs2  instruction reads rs2 in the EX stage (R-type and branches).
//            Stores also read rs2, but only in MEM, where it is forwarded.
//
// Unknown opcodes, fence, ecall and ebreak are treated as nop.
module control_unit (
  input  logic [31:0] inst,
  input  logic        BrEq,
  input  logic        BrLT,
  output logic        PCSel,
  output logic [2:0]  ImmSel,
  output logic        BrUn,
  output logic        ASel,
  output logic        BSel,
  output logic [3:0]  ALUSel,
  output logic        MemRW,
  output logic        RegWEn,
  output logic [1:0]  WBSel,
  output logic        MemRead,
  output logic        Branch,
  output logic        Jump,
  output logic        UsesRs1,
  output logic        UsesRs2
);

  import riscv_pkg::*;

  logic [6:0] opcode;
  logic [2:0] funct3;
  logic       inst30;

  assign opcode = inst[6:0];
  assign funct3 = inst[14:12];
  assign inst30 = inst[30];

  // ALU operation for R-type and I-type arithmetic.
  // inst[30] selects sub only for R-type, and sra/srai for both.
  logic [3:0] alu_arith;
  logic       is_rtype;

  assign is_rtype = (opcode == OP_REG);

  always_comb begin
    case (funct3)
      3'b000:  alu_arith = (is_rtype && inst30) ? ALU_SUB : ALU_ADD;
      3'b001:  alu_arith = ALU_SLL;
      3'b010:  alu_arith = ALU_SLT;
      3'b011:  alu_arith = ALU_SLTU;
      3'b100:  alu_arith = ALU_XOR;
      3'b101:  alu_arith = inst30 ? ALU_SRA : ALU_SRL;
      3'b110:  alu_arith = ALU_OR;
      default: alu_arith = ALU_AND;
    endcase
  end

  // Branch condition from the comparator outputs
  logic br_cond;

  always_comb begin
    case (funct3)
      3'b000:  br_cond = BrEq;        // beq
      3'b001:  br_cond = ~BrEq;       // bne
      3'b100:  br_cond = BrLT;        // blt
      3'b101:  br_cond = ~BrLT;       // bge
      3'b110:  br_cond = BrLT;        // bltu
      3'b111:  br_cond = ~BrLT;       // bgeu
      default: br_cond = 1'b0;
    endcase
  end

  always_comb begin
    // defaults: behave like a nop
    ImmSel  = IMM_I;
    BrUn    = 1'b0;
    ASel    = 1'b0;
    BSel    = 1'b0;
    ALUSel  = ALU_ADD;
    MemRW   = 1'b0;
    RegWEn  = 1'b0;
    WBSel   = WB_ALU;
    MemRead = 1'b0;
    Branch  = 1'b0;
    Jump    = 1'b0;
    UsesRs1 = 1'b0;
    UsesRs2 = 1'b0;

    case (opcode)
      OP_REG: begin
        ALUSel  = alu_arith;
        RegWEn  = 1'b1;
        UsesRs1 = 1'b1;
        UsesRs2 = 1'b1;
      end

      OP_IMM: begin
        ImmSel  = IMM_I;
        BSel    = 1'b1;
        ALUSel  = alu_arith;
        RegWEn  = 1'b1;
        UsesRs1 = 1'b1;
      end

      OP_LOAD: begin
        ImmSel  = IMM_I;
        BSel    = 1'b1;
        ALUSel  = ALU_ADD;
        RegWEn  = 1'b1;
        WBSel   = WB_MEM;
        MemRead = 1'b1;
        UsesRs1 = 1'b1;
      end

      OP_STORE: begin
        ImmSel  = IMM_S;
        BSel    = 1'b1;
        ALUSel  = ALU_ADD;
        MemRW   = 1'b1;
        UsesRs1 = 1'b1;
      end

      OP_BRANCH: begin
        ImmSel  = IMM_B;
        BrUn    = funct3[1];          // bltu, bgeu
        ASel    = 1'b1;
        BSel    = 1'b1;
        ALUSel  = ALU_ADD;            // target = PC + imm
        Branch  = 1'b1;
        UsesRs1 = 1'b1;
        UsesRs2 = 1'b1;
      end

      OP_JAL: begin
        ImmSel  = IMM_J;
        ASel    = 1'b1;
        BSel    = 1'b1;
        ALUSel  = ALU_ADD;            // target = PC + imm
        RegWEn  = 1'b1;
        WBSel   = WB_PC4;
        Jump    = 1'b1;
      end

      OP_JALR: begin
        ImmSel  = IMM_I;
        BSel    = 1'b1;
        ALUSel  = ALU_ADD;            // target = rs1 + imm
        RegWEn  = 1'b1;
        WBSel   = WB_PC4;
        Jump    = 1'b1;
        UsesRs1 = 1'b1;
      end

      OP_LUI: begin
        ImmSel  = IMM_U;
        BSel    = 1'b1;
        ALUSel  = ALU_PASSB;
        RegWEn  = 1'b1;
      end

      OP_AUIPC: begin
        ImmSel  = IMM_U;
        ASel    = 1'b1;
        BSel    = 1'b1;
        ALUSel  = ALU_ADD;
        RegWEn  = 1'b1;
      end

      default: ;                      // nop
    endcase
  end

  assign PCSel = Jump | (Branch & br_cond);

endmodule
