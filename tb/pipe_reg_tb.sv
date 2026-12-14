`timescale 1ns/1ps
// Pipeline register: reset and flush clear it, enable low holds it.
module pipe_reg_tb #(parameter STANDALONE = 1);

  logic        clk = 0, rst = 1, en = 0, flush = 0;
  logic [15:0] d = 0, q, model = 0;
  int  checks = 0, errors = 0;
  bit  done = 0;

  always #5 clk = ~clk;

  pipe_reg #(.WIDTH(16)) dut (.clk(clk), .rst(rst), .en(en), .flush(flush), .data_in(d), .data_out(q));

  initial begin
    for (int k = 0; k < 2000; k++) begin
      @(negedge clk);
      rst   = (k < 2) || ($random % 40 == 0);
      en    = $random;
      flush = ($random % 6 == 0);
      d     = $random;
      @(posedge clk);
      if (rst || flush) model = 16'd0;    // flush wins over a held value
      else if (en)      model = d;
      #1;
      checks++;
      if (q !== model) begin
        errors++;
        if (errors <= 10)
          $display("  pipe_reg: rst=%b en=%b flush=%b got %04h want %04h", rst, en, flush, q, model);
      end
    end

    if (errors == 0) $display("PASS pipe_reg          (%0d checks)", checks);
    else             $display("FAIL pipe_reg          (%0d of %0d checks failed)", errors, checks);
    done = 1;
    if (STANDALONE) $finish;
  end

endmodule
