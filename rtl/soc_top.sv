`timescale 1ns / 1ps
// soc_top.sv - core + unified memory. Later milestones add caches, a bus,
// UART and timer behind the core's ports.
module soc_top #(
  parameter int MEM_BYTES = 64 * 1024
) (
  input  logic        clk,
  input  logic        rst,
  output logic        retire_valid,
  output logic [31:0] retire_pc,
  output logic [31:0] retire_instr,
  output logic        illegal_instr,
  // data-port snoop so the testbench can watch tohost / MMIO writes
  output logic        dbg_dmem_we,
  output logic [31:0] dbg_dmem_addr,
  output logic [31:0] dbg_dmem_wdata
);
  logic [31:0] imem_addr, imem_rdata;
  logic        dmem_req, dmem_we;
  logic [31:0] dmem_addr, dmem_wdata, dmem_rdata;
  logic [3:0]  dmem_wstrb;

  rv32i_core u_core (
    .clk, .rst,
    .imem_addr, .imem_rdata,
    .dmem_req, .dmem_we, .dmem_addr, .dmem_wstrb, .dmem_wdata, .dmem_rdata,
    .retire_valid, .retire_pc, .retire_instr, .illegal_instr
  );

  memory #(.SIZE_BYTES(MEM_BYTES)) u_mem (
    .clk,
    .i_addr  (imem_addr),
    .i_rdata (imem_rdata),
    .d_we    (dmem_we),
    .d_addr  (dmem_addr),
    .d_wstrb (dmem_wstrb),
    .d_wdata (dmem_wdata),
    .d_rdata (dmem_rdata)
  );

  assign dbg_dmem_we    = dmem_we;
  assign dbg_dmem_addr  = dmem_addr;
  assign dbg_dmem_wdata = dmem_wdata;
endmodule
