`timescale 1ns/1ps
// Runs programs/12_pipeline_demo.s on the pipelined core and prints, for every
// cycle, the instruction in each stage and the hazard signals. Run it from the
// project folder; tools/plot_trace.py turns the output into docs/pipeline_trace.png.
module trace_tb;

  import riscv_pkg::*;

  logic clk = 1'b0;
  logic rst = 1'b1;

  always #5 clk = ~clk;

  top_pipeline #(.IMEM_INIT("programs/build/12_pipeline_demo.hex")) dut (.clk(clk), .rst(rst));

  initial begin
    repeat (3) @(negedge clk);
    rst = 1'b0;
    for (int cycle = 1; cycle < 100; cycle++) begin
      // cycle pc_if inst_if ir_id ir_ex ir_mem ir_wb stall fwd_a fwd_b fwd_store redirect
      $display("T %0d %08h %08h %08h %08h %08h %08h %0d %0d %0d %0d %0d",
               cycle, dut.pc_if, dut.inst_if, dut.ir_id, dut.ir_ex, dut.ir_mem, dut.ir_wb,
               dut.stall, dut.fwd_a, dut.fwd_b, dut.fwd_store, dut.redirect_ex);
      if (dut.ir_wb == INST_HALT) break;
      @(negedge clk);
    end
    $finish;
  end

endmodule
