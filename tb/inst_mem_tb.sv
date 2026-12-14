`timescale 1ns/1ps
// Word addressing of the instruction memory: byte address / 4, and the NOP fill.
module inst_mem_tb #(parameter STANDALONE = 1);

  localparam int WORDS = 256;

  logic [31:0] addr = 0, inst;
  logic [31:0] model [0:WORDS-1];
  int  checks = 0, errors = 0;
  bit  done = 0;

  inst_mem #(.DEPTH(WORDS)) dut (.addr(addr), .inst(inst));

  task automatic expect_eq(input logic [31:0] want);
    #1;
    checks++;
    if (inst !== want) begin
      errors++;
      if (errors <= 10) $display("  inst_mem: addr=%08h got %08h want %08h", addr, inst, want);
    end
  endtask

  initial begin
    #1;
    // empty memory reads as nop (addi x0, x0, 0)
    for (int i = 0; i < WORDS; i++) begin
      addr = i * 4;
      expect_eq(32'h00000013);
    end
    for (int i = 0; i < WORDS; i++) begin
      model[i]   = $random;
      dut.mem[i] = model[i];
    end
    for (int i = 0; i < WORDS; i++) begin
      addr = i * 4;
      expect_eq(model[i]);
      addr = i * 4 + 3;             // low two address bits are ignored
      expect_eq(model[i]);
    end

    if (errors == 0) $display("PASS inst_mem          (%0d checks)", checks);
    else             $display("FAIL inst_mem          (%0d of %0d checks failed)", errors, checks);
    done = 1;
    if (STANDALONE) $finish;
  end

endmodule
