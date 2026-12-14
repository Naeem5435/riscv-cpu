`timescale 1ns/1ps
// Exhaustive over x0..x3: load-use stall, and flushes when the PC is redirected.
module hazard_detection_tb #(parameter STANDALONE = 1);

  logic [4:0] rd_ex, rs1_id, rs2_id;
  logic       MemRead_ex, UsesRs1_id, UsesRs2_id, redirect_ex;
  logic       stall, PCWrite, IFIDWrite, IFID_flush, IDEX_flush;
  int  checks = 0, errors = 0;
  bit  done = 0;

  hazard_detection dut (.MemRead_ex(MemRead_ex), .rd_ex(rd_ex), .rs1_id(rs1_id), .rs2_id(rs2_id),
                        .UsesRs1_id(UsesRs1_id), .UsesRs2_id(UsesRs2_id), .redirect_ex(redirect_ex),
                        .stall(stall), .PCWrite(PCWrite), .IFIDWrite(IFIDWrite),
                        .IFID_flush(IFID_flush), .IDEX_flush(IDEX_flush));

  logic s;
  logic [4:0] want, got;

  initial begin
    for (int v = 0; v < (1 << 10); v++) begin
      rd_ex       = v[1:0];
      rs1_id      = v[3:2];
      rs2_id      = v[5:4];
      MemRead_ex  = v[6];
      UsesRs1_id  = v[7];
      UsesRs2_id  = v[8];
      redirect_ex = v[9];
      #1;
      s = MemRead_ex && rd_ex != 0 &&
          ((UsesRs1_id && rs1_id == rd_ex) || (UsesRs2_id && rs2_id == rd_ex));
      // a redirect replaces the stalled instruction anyway, so the PC must move
      want = {s, (!s || redirect_ex), !s, redirect_ex, (s || redirect_ex)};
      got  = {stall, PCWrite, IFIDWrite, IFID_flush, IDEX_flush};
      checks++;
      if (got !== want) begin
        errors++;
        if (errors <= 10)
          $display("  hazard_detection: v=%03h got %05b want %05b", v, got, want);
      end
    end

    if (errors == 0) $display("PASS hazard_detection  (%0d checks)", checks);
    else             $display("FAIL hazard_detection  (%0d of %0d checks failed)", errors, checks);
    done = 1;
    if (STANDALONE) $finish;
  end

endmodule
