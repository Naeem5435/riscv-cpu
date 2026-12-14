`timescale 1ns/1ps
// Reset, load and hold behaviour of the program counter.
module program_counter_tb #(parameter STANDALONE = 1);

  logic        clk = 0, rst = 1, en = 0;
  logic [31:0] pc_next = 0, pc, model = 0;
  int  checks = 0, errors = 0;
  bit  done = 0;

  always #5 clk = ~clk;

  program_counter dut (.clk(clk), .rst(rst), .en(en), .pc_next(pc_next), .pc(pc));

  initial begin
    for (int k = 0; k < 2000; k++) begin
      @(negedge clk);
      rst     = (k < 2) || ($random % 50 == 0);
      en      = $random;
      pc_next = $random;
      @(posedge clk);
      if (rst)     model = 32'd0;
      else if (en) model = pc_next;
      #1;
      checks++;
      if (pc !== model) begin
        errors++;
        if (errors <= 10)
          $display("  program_counter: rst=%b en=%b got %08h want %08h", rst, en, pc, model);
      end
    end

    if (errors == 0) $display("PASS program_counter   (%0d checks)", checks);
    else             $display("FAIL program_counter   (%0d of %0d checks failed)", errors, checks);
    done = 1;
    if (STANDALONE) $finish;
  end

endmodule
