`timescale 1ns/1ps
// Exhaustive over a small register range (x0..x3) so every match pattern is hit,
// including x0 and both stages writing the same register.
module fwd_logic_tb #(parameter STANDALONE = 1);

  logic [4:0] rs1_ex, rs2_ex, rs2_mem, rd_mem, rd_wb;
  logic       RegWEn_mem, RegWEn_wb, fwd_store;
  logic [1:0] fwd_a, fwd_b;
  int  checks = 0, errors = 0;
  bit  done = 0;

  fwd_logic dut (.rs1_ex(rs1_ex), .rs2_ex(rs2_ex), .rs2_mem(rs2_mem), .rd_mem(rd_mem),
                 .RegWEn_mem(RegWEn_mem), .rd_wb(rd_wb), .RegWEn_wb(RegWEn_wb),
                 .fwd_a(fwd_a), .fwd_b(fwd_b), .fwd_store(fwd_store));

  function automatic logic [1:0] pick(input logic [4:0] rs);
    if (RegWEn_mem && rd_mem == rs && rs != 0) return 2'd1;   // newest value first
    if (RegWEn_wb  && rd_wb  == rs && rs != 0) return 2'd2;
    return 2'd0;
  endfunction

  logic [1:0] wa, wb;
  logic       ws;

  initial begin
    for (int v = 0; v < (1 << 12); v++) begin
      rs1_ex     = v[1:0];
      rs2_ex     = v[3:2];
      rd_mem     = v[5:4];
      rd_wb      = v[7:6];
      rs2_mem    = v[9:8];
      RegWEn_mem = v[10];
      RegWEn_wb  = v[11];
      #1;
      wa = pick(rs1_ex);
      wb = pick(rs2_ex);
      ws = RegWEn_wb && rd_wb == rs2_mem && rs2_mem != 0;
      checks++;
      if (fwd_a !== wa || fwd_b !== wb || fwd_store !== ws) begin
        errors++;
        if (errors <= 10)
          $display("  fwd_logic: v=%03h got a=%0d b=%0d s=%b want a=%0d b=%0d s=%b",
                   v, fwd_a, fwd_b, fwd_store, wa, wb, ws);
      end
    end

    if (errors == 0) $display("PASS fwd_logic         (%0d checks)", checks);
    else             $display("FAIL fwd_logic         (%0d of %0d checks failed)", errors, checks);
    done = 1;
    if (STANDALONE) $finish;
  end

endmodule
