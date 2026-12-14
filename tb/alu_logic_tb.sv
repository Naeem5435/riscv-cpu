`timescale 1ns/1ps
// Checks every ALU operation on edge values and random inputs.
// The expected values are worked out differently from the RTL on purpose.
module alu_logic_tb #(parameter STANDALONE = 1);

  import riscv_pkg::*;

  logic [31:0] A, B, result;
  logic [3:0]  ALUSel;
  int  checks = 0, errors = 0;
  bit  done = 0;

  alu_logic dut (.A(A), .B(B), .ALUSel(ALUSel), .result(result));

  function automatic logic [31:0] expected(input logic [3:0] op, input logic [31:0] a, input logic [31:0] b);
    logic [4:0]  s;
    logic [31:0] fill;
    s = b[4:0];
    case (op)
      ALU_ADD:   expected = a + b;
      ALU_SUB:   expected = a + (~b + 32'd1);
      ALU_SLL:   expected = a << s;
      ALU_SLT:   expected = (a[31] != b[31]) ? {31'd0, a[31]} : {31'd0, (a < b)};
      ALU_SLTU:  expected = {31'd0, (a < b)};
      ALU_XOR:   expected = a ^ b;
      ALU_SRL:   expected = a >> s;
      ALU_SRA: begin
        fill = a[31] ? ~(32'hFFFFFFFF >> s) : 32'd0;
        expected = (a >> s) | fill;
      end
      ALU_OR:    expected = a | b;
      ALU_AND:   expected = a & b;
      ALU_PASSB: expected = b;
      default:   expected = 32'd0;
    endcase
  endfunction

  task automatic check(input logic [3:0] op, input logic [31:0] a, input logic [31:0] b);
    logic [31:0] want;
    ALUSel = op; A = a; B = b;
    #1;
    want = expected(op, a, b);
    checks++;
    if (result !== want) begin
      errors++;
      if (errors <= 10)
        $display("  alu_logic: op %0d A=%08h B=%08h got %08h want %08h", op, a, b, result, want);
    end
  endtask

  logic [31:0] edges [0:7];

  initial begin
    edges[0] = 32'h00000000; edges[1] = 32'h00000001; edges[2] = 32'hFFFFFFFF;
    edges[3] = 32'h7FFFFFFF; edges[4] = 32'h80000000; edges[5] = 32'h0000001F;
    edges[6] = 32'h00000020; edges[7] = 32'hAAAA5555;

    for (int op = 0; op <= 10; op++) begin
      for (int i = 0; i < 8; i++)
        for (int j = 0; j < 8; j++)
          check(op[3:0], edges[i], edges[j]);
      for (int k = 0; k < 500; k++)
        check(op[3:0], $random, $random);
    end

    if (errors == 0) $display("PASS alu_logic         (%0d checks)", checks);
    else             $display("FAIL alu_logic         (%0d of %0d checks failed)", errors, checks);
    done = 1;
    if (STANDALONE) $finish;
  end

endmodule
