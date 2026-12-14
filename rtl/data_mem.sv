`timescale 1ns/1ps
// Data memory: 32-bit words, combinational read, write on the rising edge.
// funct3 of the load/store picks the size:
//   000 byte, 001 half, 010 word, 100 byte unsigned, 101 half unsigned.
// Loads pick the byte/half out of the word and extend it.
// Stores only change the bytes they cover. Accesses are assumed aligned.
module data_mem #(
  parameter DEPTH = 1024               // number of 32-bit words
) (
  input  logic        clk,
  input  logic        MemRW,           // 1 = write, 0 = read
  input  logic [2:0]  funct3,
  input  logic [31:0] addr,
  input  logic [31:0] dataW,
  output logic [31:0] dataR
);

  localparam AW = $clog2(DEPTH);

  logic [31:0] mem [0:DEPTH-1];

  initial begin
    for (int i = 0; i < DEPTH; i++)
      mem[i] = 32'd0;
  end

  logic [AW-1:0] idx;
  logic [1:0]    off;
  logic [31:0]   word;

  assign idx  = addr[AW+1:2];
  assign off  = addr[1:0];
  assign word = mem[idx];

  // ---------------- read ----------------
  logic [7:0]  rd_byte;
  logic [15:0] rd_half;

  always_comb begin
    case (off)
      2'd0:    rd_byte = word[7:0];
      2'd1:    rd_byte = word[15:8];
      2'd2:    rd_byte = word[23:16];
      default: rd_byte = word[31:24];
    endcase

    rd_half = off[1] ? word[31:16] : word[15:0];

    case (funct3)
      3'b000:  dataR = {{24{rd_byte[7]}}, rd_byte};    // lb
      3'b001:  dataR = {{16{rd_half[15]}}, rd_half};   // lh
      3'b100:  dataR = {24'd0, rd_byte};               // lbu
      3'b101:  dataR = {16'd0, rd_half};               // lhu
      default: dataR = word;                           // lw
    endcase
  end

  // ---------------- write ----------------
  logic [31:0] wr_mask;
  logic [31:0] wr_data;

  always_comb begin
    case (funct3[1:0])
      2'b00: begin                                     // sb
        wr_data = {4{dataW[7:0]}};
        case (off)
          2'd0:    wr_mask = 32'h0000_00FF;
          2'd1:    wr_mask = 32'h0000_FF00;
          2'd2:    wr_mask = 32'h00FF_0000;
          default: wr_mask = 32'hFF00_0000;
        endcase
      end
      2'b01: begin                                     // sh
        wr_data = {2{dataW[15:0]}};
        wr_mask = off[1] ? 32'hFFFF_0000 : 32'h0000_FFFF;
      end
      default: begin                                   // sw
        wr_data = dataW;
        wr_mask = 32'hFFFF_FFFF;
      end
    endcase
  end

  // Plain always (not always_ff): the initial block above and the
  // testbench also write mem, which always_ff does not allow.
  always @(posedge clk) begin
    if (MemRW)
      mem[idx] <= (word & ~wr_mask) | (wr_data & wr_mask);
  end

endmodule
