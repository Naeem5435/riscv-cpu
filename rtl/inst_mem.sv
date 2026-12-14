`timescale 1ns/1ps
// Instruction memory: read only, word aligned, combinational read.
// Empty locations hold nop (addi x0, x0, 0).
module inst_mem #(
  parameter DEPTH     = 1024,          // number of 32-bit words
  parameter INIT_FILE = ""             // optional hex file for $readmemh
) (
  input  logic [31:0] addr,
  output logic [31:0] inst
);

  localparam AW = $clog2(DEPTH);

  logic [31:0] mem [0:DEPTH-1];

  initial begin
    for (int i = 0; i < DEPTH; i++)
      mem[i] = 32'h00000013;
    if (INIT_FILE != "")
      $readmemh(INIT_FILE, mem);
  end

  assign inst = mem[addr[AW+1:2]];

endmodule
