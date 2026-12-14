`timescale 1ns/1ps
// Parametric pipeline register.
//   rst or flush : load zeros (a zero instruction and zero control = bubble)
//   en = 0       : hold the current value (stall)
module pipe_reg #(
  parameter WIDTH = 32
) (
  input  logic             clk,
  input  logic             rst,
  input  logic             en,
  input  logic             flush,
  input  logic [WIDTH-1:0] data_in,
  output logic [WIDTH-1:0] data_out
);

  always_ff @(posedge clk) begin
    if (rst || flush)
      data_out <= {WIDTH{1'b0}};
    else if (en)
      data_out <= data_in;
  end

endmodule
