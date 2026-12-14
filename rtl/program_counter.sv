`timescale 1ns/1ps
// Program counter. en = 0 holds the current value (used for pipeline stalls).
module program_counter (
  input  logic        clk,
  input  logic        rst,
  input  logic        en,
  input  logic [31:0] pc_next,
  output logic [31:0] pc
);

  always_ff @(posedge clk) begin
    if (rst)
      pc <= 32'd0;
    else if (en)
      pc <= pc_next;
  end

endmodule
