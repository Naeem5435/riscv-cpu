`timescale 1ns/1ps
// System testbench.
// Runs every test program on the single-cycle core and the pipelined core at
// the same time, then checks each core's registers and data memory against
// the values the Python reference model produced (tb/programs.svh).
module top_tb;

  import riscv_pkg::*;

  localparam int TIMEOUT    = 20000;   // cycles per program
  localparam int DMEM_WORDS = 1024;

  logic clk = 1'b0;
  logic rst = 1'b1;

  always #5 clk = ~clk;

  top_single_cycle dut_sc (.clk(clk), .rst(rst));
  top_pipeline     dut_pl (.clk(clk), .rst(rst));

  // expected results, filled by load_program()
  logic [31:0] exp_regs [0:31];
  logic [31:0] exp_dmem [0:DMEM_WORDS-1];
  string       prog_name;
  int          prog_instrs;

  int total_pass = 0;
  int total_fail = 0;
  int errors;

  task automatic imem_write(input int idx, input logic [31:0] word);
    dut_sc.u_imem.mem[idx] = word;
    dut_pl.u_imem.mem[idx] = word;
  endtask

  task automatic exp_reg(input int r, input logic [31:0] value);
    exp_regs[r] = value;
  endtask

  task automatic exp_mem(input int idx, input logic [31:0] value);
    exp_dmem[idx] = value;
  endtask

  `include "programs.svh"

  task automatic clear_all();
    for (int i = 0; i < DMEM_WORDS; i++) begin
      dut_sc.u_imem.mem[i] = 32'h00000013;
      dut_pl.u_imem.mem[i] = 32'h00000013;
      dut_sc.u_dmem.mem[i] = 32'd0;
      dut_pl.u_dmem.mem[i] = 32'd0;
      exp_dmem[i]          = 32'd0;
    end
    for (int r = 0; r < 32; r++)
      exp_regs[r] = 32'd0;
  endtask

  task automatic compare(input string core, input string what, input int idx,
                         input logic [31:0] got, input logic [31:0] want);
    if (got !== want) begin
      if (errors < 8)
        $display("    %s: %s[%0d] = %08h, expected %08h", core, what, idx, got, want);
      errors++;
    end
  endtask

  task automatic check_single_cycle(output int errs);
    errors = 0;
    for (int r = 1; r < 32; r++)
      compare("single-cycle", "x", r, dut_sc.u_rf.regs[r], exp_regs[r]);
    for (int i = 0; i < DMEM_WORDS; i++)
      compare("single-cycle", "mem", i, dut_sc.u_dmem.mem[i], exp_dmem[i]);
    errs = errors;
  endtask

  task automatic check_pipeline(output int errs);
    errors = 0;
    for (int r = 1; r < 32; r++)
      compare("pipeline", "x", r, dut_pl.u_rf.regs[r], exp_regs[r]);
    for (int i = 0; i < DMEM_WORDS; i++)
      compare("pipeline", "mem", i, dut_pl.u_dmem.mem[i], exp_dmem[i]);
    errs = errors;
  endtask

  // ------------------------------------------------------------------
  int  cycles, sc_cycles, pl_cycles, sc_errs, pl_errs;
  bit  sc_done, pl_done;
  real cpi;

  initial begin
    $dumpfile("dump.vcd");
    $dumpvars(0, top_tb);

    $display("");
    $display("Running %0d programs on both cores", NUM_PROGRAMS);
    $display("--------------------------------------------------------------------------");

    for (int n = 0; n < NUM_PROGRAMS; n++) begin
      // hold reset while the memories are loaded
      rst = 1'b1;
      @(negedge clk);
      clear_all();
      load_program(n);
      @(negedge clk);
      @(negedge clk);
      rst = 1'b0;

      cycles    = 0;
      sc_cycles = 0;
      pl_cycles = 0;
      sc_done   = 1'b0;
      pl_done   = 1'b0;

      while (!(sc_done && pl_done) && cycles < TIMEOUT) begin
        @(negedge clk);
        cycles++;
        // single-cycle: done when the halt instruction is the one being fetched
        if (!sc_done && dut_sc.inst == INST_HALT) begin
          sc_done   = 1'b1;
          sc_cycles = cycles;
        end
        // pipeline: done when the halt instruction reaches write back
        if (!pl_done && dut_pl.ir_wb == INST_HALT) begin
          pl_done   = 1'b1;
          pl_cycles = cycles;
        end
      end

      sc_errs = 0;
      pl_errs = 0;
      if (!sc_done) begin
        $display("    single-cycle: did not reach halt in %0d cycles", TIMEOUT);
        sc_errs = 1;
      end else begin
        check_single_cycle(sc_errs);
      end
      if (!pl_done) begin
        $display("    pipeline: did not reach halt in %0d cycles", TIMEOUT);
        pl_errs = 1;
      end else begin
        check_pipeline(pl_errs);
      end

      if (sc_errs == 0) total_pass++; else total_fail++;
      if (pl_errs == 0) total_pass++; else total_fail++;

      cpi = (prog_instrs > 0) ? (pl_cycles * 1.0) / prog_instrs : 0.0;
      $display("%s %4s single-cycle %5d cycles | %4s pipeline %5d cycles  CPI %0.2f",
               prog_name,
               (sc_errs == 0) ? "PASS" : "FAIL", sc_cycles,
               (pl_errs == 0) ? "PASS" : "FAIL", pl_cycles, cpi);
    end

    $display("--------------------------------------------------------------------------");
    if (total_fail == 0)
      $display("ALL %0d CHECKS PASSED", total_pass);
    else
      $display("%0d CHECKS FAILED, %0d passed", total_fail, total_pass);
    $display("");
    $finish;
  end

endmodule
