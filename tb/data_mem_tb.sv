`timescale 1ns/1ps
// Random aligned loads and stores of every width, checked against a byte-array model.
module data_mem_tb #(parameter STANDALONE = 1);

  localparam int WORDS = 64;              // small memory so addresses repeat often

  logic        clk = 0, MemRW = 0;
  logic [2:0]  funct3 = 3'b010;
  logic [31:0] addr = 0, dataW = 0, dataR;
  logic [7:0]  bytes [0:WORDS*4-1];
  int  checks = 0, errors = 0;
  bit  done = 0;

  always #5 clk = ~clk;

  data_mem #(.DEPTH(WORDS)) dut (.clk(clk), .MemRW(MemRW), .funct3(funct3),
                                 .addr(addr), .dataW(dataW), .dataR(dataR));

  function automatic logic [31:0] model_load(input logic [2:0] f3, input logic [31:0] a);
    logic [7:0]  b0, b1, b2, b3;
    int          i;
    i  = a % (WORDS * 4);
    b0 = bytes[i];
    b1 = bytes[(i + 1) % (WORDS * 4)];
    b2 = bytes[(i + 2) % (WORDS * 4)];
    b3 = bytes[(i + 3) % (WORDS * 4)];
    case (f3)
      3'b000:  model_load = {{24{b0[7]}}, b0};
      3'b001:  model_load = {{16{b1[7]}}, b1, b0};
      3'b100:  model_load = {24'd0, b0};
      3'b101:  model_load = {16'd0, b1, b0};
      default: model_load = {b3, b2, b1, b0};
    endcase
  endfunction

  task automatic model_store(input logic [2:0] f3, input logic [31:0] a, input logic [31:0] d);
    int i;
    i = a % (WORDS * 4);
    bytes[i] = d[7:0];
    if (f3[1:0] != 2'b00) bytes[i + 1] = d[15:8];
    if (f3[1:0] == 2'b10) begin
      bytes[i + 2] = d[23:16];
      bytes[i + 3] = d[31:24];
    end
  endtask

  // aligned random address for the access size
  function automatic logic [31:0] rand_addr(input logic [2:0] f3);
    logic [31:0] a;
    a = $random;
    a = a % (WORDS * 4);
    if (f3[1:0] == 2'b01) a[0] = 1'b0;
    if (f3[1:0] == 2'b10) a[1:0] = 2'b00;
    return a;
  endfunction

  logic [2:0] loads  [0:4];
  logic [2:0] stores [0:2];
  logic [31:0] want;

  initial begin
    loads[0] = 3'b000; loads[1] = 3'b001; loads[2] = 3'b010; loads[3] = 3'b100; loads[4] = 3'b101;
    stores[0] = 3'b000; stores[1] = 3'b001; stores[2] = 3'b010;
    for (int i = 0; i < WORDS * 4; i++) bytes[i] = 8'd0;

    for (int k = 0; k < 4000; k++) begin
      @(negedge clk);
      if ($random & 1) begin
        MemRW  = 1;
        funct3 = stores[{$random} % 3];
        addr   = rand_addr(funct3);
        dataW  = $random;
        @(posedge clk);
        model_store(funct3, addr, dataW);
        #1 MemRW = 0;
      end else begin
        MemRW  = 0;
        funct3 = loads[{$random} % 5];
        addr   = rand_addr(funct3);
        #1;
        want = model_load(funct3, addr);
        checks++;
        if (dataR !== want) begin
          errors++;
          if (errors <= 10)
            $display("  data_mem load f3=%b addr=%0h got %08h want %08h", funct3, addr, dataR, want);
        end
      end
    end

    if (errors == 0) $display("PASS data_mem          (%0d checks)", checks);
    else             $display("FAIL data_mem          (%0d of %0d checks failed)", errors, checks);
    done = 1;
    if (STANDALONE) $finish;
  end

endmodule
