`timescale 1ns/1ps
// Every opcode x every funct3 x inst[30] x {BrEq, BrLT}, checked against a
// table of what each instruction needs. Random bits fill the other fields
// (rd, rs1, rs2, the rest of the immediate) to show they don't matter.
module control_unit_tb #(parameter STANDALONE = 1);

  import riscv_pkg::*;

  logic [31:0] inst;
  logic        BrEq, BrLT;
  logic        PCSel, BrUn, ASel, BSel, MemRW, RegWEn, MemRead, Branch, Jump, UsesRs1, UsesRs2;
  logic [2:0]  ImmSel;
  logic [3:0]  ALUSel;
  logic [1:0]  WBSel;
  int  checks = 0, errors = 0;
  bit  done = 0;

  control_unit dut (.inst(inst), .BrEq(BrEq), .BrLT(BrLT), .PCSel(PCSel), .ImmSel(ImmSel),
                    .BrUn(BrUn), .ASel(ASel), .BSel(BSel), .ALUSel(ALUSel), .MemRW(MemRW),
                    .RegWEn(RegWEn), .WBSel(WBSel), .MemRead(MemRead), .Branch(Branch),
                    .Jump(Jump), .UsesRs1(UsesRs1), .UsesRs2(UsesRs2));

  // expected control word, packed in this order:
  // PCSel ImmSel[2:0] BrUn ASel BSel ALUSel[3:0] MemRW RegWEn WBSel[1:0] MemRead Branch Jump UsesRs1 UsesRs2
  function automatic logic [19:0] word(input logic pcsel, input logic [2:0] imm, input logic brun,
                                       input logic asel, input logic bsel, input logic [3:0] alu,
                                       input logic memrw, input logic regwen, input logic [1:0] wb,
                                       input logic memread, input logic branch, input logic jump,
                                       input logic u1, input logic u2);
    return {pcsel, imm, brun, asel, bsel, alu, memrw, regwen, wb, memread, branch, jump, u1, u2};
  endfunction

  function automatic logic [3:0] arith(input logic [2:0] f3, input logic bit30, input logic rtype);
    if (f3 == 3'b000 && bit30 && rtype) return ALU_SUB;   // addi never becomes sub
    if (f3 == 3'b101 && bit30)          return ALU_SRA;   // sra and srai
    case (f3)
      3'b000:  return ALU_ADD;
      3'b001:  return ALU_SLL;
      3'b010:  return ALU_SLT;
      3'b011:  return ALU_SLTU;
      3'b100:  return ALU_XOR;
      3'b101:  return ALU_SRL;
      3'b110:  return ALU_OR;
      default: return ALU_AND;
    endcase
  endfunction

  function automatic logic taken(input logic [2:0] f3, input logic eq, input logic lt);
    case (f3)
      3'b000: return eq;
      3'b001: return !eq;
      3'b100, 3'b110: return lt;
      3'b101, 3'b111: return !lt;
      default: return 1'b0;
    endcase
  endfunction

  function automatic logic [19:0] expected(input logic [6:0] op, input logic [2:0] f3,
                                           input logic bit30, input logic eq, input logic lt);
    case (op)
      OP_REG:    return word(0, IMM_I, 0, 0, 0, arith(f3, bit30, 1), 0, 1, WB_ALU, 0, 0, 0, 1, 1);
      OP_IMM:    return word(0, IMM_I, 0, 0, 1, arith(f3, bit30, 0), 0, 1, WB_ALU, 0, 0, 0, 1, 0);
      OP_LOAD:   return word(0, IMM_I, 0, 0, 1, ALU_ADD,   0, 1, WB_MEM, 1, 0, 0, 1, 0);
      OP_STORE:  return word(0, IMM_S, 0, 0, 1, ALU_ADD,   1, 0, WB_ALU, 0, 0, 0, 1, 0);
      OP_BRANCH: return word(taken(f3, eq, lt), IMM_B, f3[1], 1, 1, ALU_ADD,
                                                           0, 0, WB_ALU, 0, 1, 0, 1, 1);
      OP_JAL:    return word(1, IMM_J, 0, 1, 1, ALU_ADD,   0, 1, WB_PC4, 0, 0, 1, 0, 0);
      OP_JALR:   return word(1, IMM_I, 0, 0, 1, ALU_ADD,   0, 1, WB_PC4, 0, 0, 1, 1, 0);
      OP_LUI:    return word(0, IMM_U, 0, 0, 1, ALU_PASSB, 0, 1, WB_ALU, 0, 0, 0, 0, 0);
      OP_AUIPC:  return word(0, IMM_U, 0, 1, 1, ALU_ADD,   0, 1, WB_ALU, 0, 0, 0, 0, 0);
      default:   return word(0, IMM_I, 0, 0, 0, ALU_ADD,   0, 0, WB_ALU, 0, 0, 0, 0, 0);
    endcase
  endfunction

  logic [6:0]  ops [0:10];
  logic [19:0] got, want;
  logic [31:0] r;

  initial begin
    ops[0] = OP_REG;  ops[1] = OP_IMM;    ops[2] = OP_LOAD;  ops[3] = OP_STORE;
    ops[4] = OP_BRANCH; ops[5] = OP_JAL;  ops[6] = OP_JALR;  ops[7] = OP_LUI;
    ops[8] = OP_AUIPC;  ops[9] = 7'b0000000; ops[10] = 7'b1110011;   // not implemented: nop

    for (int o = 0; o < 11; o++)
      for (int f3 = 0; f3 < 8; f3++)
        for (int b30 = 0; b30 < 2; b30++)
          for (int c = 0; c < 4; c++)
            for (int rep = 0; rep < 4; rep++) begin
              r = $random;
              inst = r;
              inst[6:0]   = ops[o];
              inst[14:12] = f3[2:0];
              inst[30]    = b30[0];
              BrEq = c[0];
              BrLT = c[1];
              #1;
              got  = {PCSel, ImmSel, BrUn, ASel, BSel, ALUSel, MemRW, RegWEn, WBSel,
                      MemRead, Branch, Jump, UsesRs1, UsesRs2};
              want = expected(ops[o], f3[2:0], b30[0], c[0], c[1]);
              checks++;
              if (got !== want) begin
                errors++;
                if (errors <= 10)
                  $display("  control_unit: inst=%08h eq=%b lt=%b got %05h want %05h",
                           inst, BrEq, BrLT, got, want);
              end
            end

    if (errors == 0) $display("PASS control_unit      (%0d checks)", checks);
    else             $display("FAIL control_unit      (%0d of %0d checks failed)", errors, checks);
    done = 1;
    if (STANDALONE) $finish;
  end

endmodule
