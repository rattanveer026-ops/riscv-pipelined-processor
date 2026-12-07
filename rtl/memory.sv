`timescale 1ns / 1ps
// memory.sv - unified dual-port RAM (one fetch port, one data port).
// Unified so self-modifying code (fence.i test) behaves like real memory.
// Combinational read, synchronous byte-enable write.
module memory #(
  parameter int          SIZE_BYTES = 64 * 1024,
  parameter logic [31:0] BASE       = 32'h8000_0000
) (
  input  logic        clk,
  // fetch port
  input  logic [31:0] i_addr,
  output logic [31:0] i_rdata,
  // data port
  input  logic        d_we,
  input  logic [31:0] d_addr,
  input  logic [3:0]  d_wstrb,
  input  logic [31:0] d_wdata,
  output logic [31:0] d_rdata
);
  localparam int WORDS = SIZE_BYTES / 4;
  localparam int AW    = $clog2(WORDS);

  logic [31:0] mem [0:WORDS-1];

  logic [AW-1:0] i_idx, d_idx;
  assign i_idx = AW'((i_addr - BASE) >> 2);
  assign d_idx = AW'((d_addr - BASE) >> 2);

  assign i_rdata = mem[i_idx];
  assign d_rdata = mem[d_idx];

  always_ff @(posedge clk) begin
    if (d_we) begin
      for (int b = 0; b < 4; b++)
        if (d_wstrb[b]) mem[d_idx][8*b +: 8] <= d_wdata[8*b +: 8];
    end
  end
endmodule
