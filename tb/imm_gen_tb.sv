`timescale 1ns/1ps
// Builds instructions from a known immediate (the way an assembler encodes
// them) and checks that imm_gen gets the same immediate back.
module imm_gen_tb #(parameter STANDALONE = 1);

  import riscv_pkg::*;

  logic [31:0] inst, imm;
  logic [2:0]  ImmSel;
  int  checks = 0, errors = 0;
  bit  done = 0;

  imm_gen dut (.inst(inst), .ImmSel(ImmSel), .imm(imm));

  task automatic check(input string fmt, input logic [2:0] sel, input logic [31:0] i, input logic [31:0] want);
    inst = i; ImmSel = sel;
    #1;
    checks++;
    if (imm !== want) begin
      errors++;
      if (errors <= 10)
        $display("  imm_gen %s: inst=%08h got %08h want %08h", fmt, i, imm, want);
    end
  endtask

  logic [31:0] r, v;

  initial begin
    for (int k = 0; k < 2000; k++) begin
      r = $random;                      // random bits for the non-immediate fields
      v = $random;                      // random immediate

      // I: imm[11:0] in inst[31:20]
      check("I", IMM_I, {v[11:0], r[19:0]}, {{20{v[11]}}, v[11:0]});

      // S: imm[11:5] in inst[31:25], imm[4:0] in inst[11:7]
      check("S", IMM_S, {v[11:5], r[24:12], v[4:0], r[6:0]}, {{20{v[11]}}, v[11:0]});

      // B: imm[12|10:5] in inst[31:25], imm[4:1|11] in inst[11:7], imm[0] = 0
      check("B", IMM_B, {v[12], v[10:5], r[24:12], v[4:1], v[11], r[6:0]},
            {{19{v[12]}}, v[12:1], 1'b0});

      // U: imm[31:12] in inst[31:12]
      check("U", IMM_U, {v[31:12], r[11:0]}, {v[31:12], 12'd0});

      // J: imm[20|10:1|11|19:12] in inst[31:12], imm[0] = 0
      check("J", IMM_J, {v[20], v[10:1], v[11], v[19:12], r[11:0]},
            {{11{v[20]}}, v[20:1], 1'b0});
    end

    // a few fixed values: addi x1,x0,-1 ; beq x0,x0,-4 ; jal x1,8
    check("I fixed", IMM_I, 32'hFFF00093, 32'hFFFFFFFF);
    check("B fixed", IMM_B, 32'hFE000EE3, 32'hFFFFFFFC);
    check("J fixed", IMM_J, 32'h008000EF, 32'h00000008);

    if (errors == 0) $display("PASS imm_gen           (%0d checks)", checks);
    else             $display("FAIL imm_gen           (%0d of %0d checks failed)", errors, checks);
    done = 1;
    if (STANDALONE) $finish;
  end

endmodule
