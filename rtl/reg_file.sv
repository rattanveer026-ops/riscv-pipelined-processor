`timescale 1ns / 1ps
// reg_file.sv - 32 x 32-bit register file, x0 hardwired to zero
// Two asynchronous read ports, one synchronous write port.
module reg_file (
  input  logic        clk,
  input  logic        we,
  input  logic [4:0]  rs1_addr,
  input  logic [4:0]  rs2_addr,
  input  logic [4:0]  rd_addr,
  input  logic [31:0] rd_data,
  output logic [31:0] rs1_data,
  output logic [31:0] rs2_data
);
  logic [31:0] rf [1:31];

  always_ff @(posedge clk) begin
    if (we && rd_addr != 5'd0) rf[rd_addr] <= rd_data;
  end

  assign rs1_data = (rs1_addr == 5'd0) ? 32'b0 : rf[rs1_addr];
  assign rs2_data = (rs2_addr == 5'd0) ? 32'b0 : rf[rs2_addr];
endmodule
