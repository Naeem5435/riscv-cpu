`timescale 1ns/1ps
// Random reads and writes against a model array. Also checks x0, reset,
// and the write-through bypass of the BYPASS = 1 version.
module reg_file_tb #(parameter STANDALONE = 1);

  logic        clk = 0, rst = 1, RegWEn = 0;
  logic [4:0]  rs1 = 0, rs2 = 0, rsW = 0;
  logic [31:0] dataW = 0;
  logic [31:0] d1_nb, d2_nb, d1_bp, d2_bp;
  logic [31:0] model [0:31];
  int  checks = 0, errors = 0;
  bit  done = 0;

  always #5 clk = ~clk;

  reg_file #(.BYPASS(0)) dut_nb (.clk(clk), .rst(rst), .RegWEn(RegWEn), .rs1(rs1), .rs2(rs2),
                                 .rsW(rsW), .dataW(dataW), .data1(d1_nb), .data2(d2_nb));
  reg_file #(.BYPASS(1)) dut_bp (.clk(clk), .rst(rst), .RegWEn(RegWEn), .rs1(rs1), .rs2(rs2),
                                 .rsW(rsW), .dataW(dataW), .data1(d1_bp), .data2(d2_bp));

  task automatic expect_eq(input string what, input logic [31:0] got, input logic [31:0] want);
    checks++;
    if (got !== want) begin
      errors++;
      if (errors <= 10) $display("  reg_file %s: got %08h want %08h", what, got, want);
    end
  endtask

  initial begin
    for (int i = 0; i < 32; i++) model[i] = 32'd0;
    @(negedge clk); @(negedge clk);
    rst = 0;

    // after reset every register reads 0
    for (int i = 0; i < 32; i++) begin
      rs1 = i; rs2 = 31 - i; #1;
      expect_eq("reset rs1", d1_nb, 32'd0);
      expect_eq("reset rs2", d2_nb, 32'd0);
    end

    for (int k = 0; k < 3000; k++) begin
      @(negedge clk);
      RegWEn = $random;
      rsW    = $random;
      dataW  = $random;
      rs1    = $random;
      rs2    = (k % 4 == 0) ? rsW : $random;      // often read the register being written
      #1;
      // before the edge: no-bypass version still shows the old value
      expect_eq("read1", d1_nb, model[rs1]);
      expect_eq("read2", d2_nb, model[rs2]);
      // bypass version shows the new value when it is being written
      expect_eq("bypass1", d1_bp, (RegWEn && rsW == rs1 && rs1 != 0) ? dataW : model[rs1]);
      expect_eq("bypass2", d2_bp, (RegWEn && rsW == rs2 && rs2 != 0) ? dataW : model[rs2]);
      @(posedge clk);
      if (RegWEn && rsW != 0) model[rsW] = dataW;
    end

    // x0 can never change
    @(negedge clk);
    RegWEn = 1; rsW = 0; dataW = 32'hDEADBEEF; rs1 = 0; rs2 = 0;
    #1;
    expect_eq("x0 bypass", d1_bp, 32'd0);
    @(negedge clk);
    RegWEn = 0;
    #1;
    expect_eq("x0 after write", d1_nb, 32'd0);

    if (errors == 0) $display("PASS reg_file          (%0d checks)", checks);
    else             $display("FAIL reg_file          (%0d of %0d checks failed)", errors, checks);
    done = 1;
    if (STANDALONE) $finish;
  end

endmodule
