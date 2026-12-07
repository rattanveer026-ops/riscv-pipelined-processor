`timescale 1ns / 1ps
// lsu.sv - load/store alignment: byte enables for stores,
// byte/halfword extraction and sign/zero extension for loads.
module lsu
  import riscv_pkg::*;
(
  input  logic [2:0]  funct3,
  input  logic [1:0]  addr_lo,     // byte offset within the word
  input  logic        store,
  input  logic [31:0] store_data,  // rs2
  output logic [3:0]  wstrb,
  output logic [31:0] wdata,
  input  logic [31:0] rdata_word,  // aligned word read from memory
  output logic [31:0] load_data
);
  // ---- stores ----
  always_comb begin
    wdata = store_data;
    wstrb = 4'b0000;
    if (store) begin
      unique case (funct3[1:0])
        2'b00: begin wdata = {4{store_data[7:0]}};  wstrb = 4'b0001 << addr_lo; end
        2'b01: begin wdata = {2{store_data[15:0]}}; wstrb = addr_lo[1] ? 4'b1100 : 4'b0011; end
        default: begin wdata = store_data;          wstrb = 4'b1111; end
      endcase
    end
  end

  // ---- loads ----
  logic [7:0]  byte_sel;
  logic [15:0] half_sel;
  assign byte_sel = rdata_word[8*addr_lo +: 8];
  assign half_sel = addr_lo[1] ? rdata_word[31:16] : rdata_word[15:0];

  always_comb begin
    unique case (funct3)
      F3_B:    load_data = {{24{byte_sel[7]}}, byte_sel};
      F3_BU:   load_data = {24'b0, byte_sel};
      F3_H:    load_data = {{16{half_sel[15]}}, half_sel};
      F3_HU:   load_data = {16'b0, half_sel};
      default: load_data = rdata_word;
    endcase
  end
endmodule
