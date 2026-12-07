// tb_soc.sv - self-checking testbench (works in Verilator and Vivado xsim)
//
// Plusargs:
//   +hex=<file>       program image, one 32-bit word per line, loaded at 0x8000_0000
//   +tohost=<hex>     address of the riscv-tests "tohost" word (default 80001000)
//   +max_cycles=<n>   timeout (default 100000)
//   +trace            print every retired instruction (pc, instr)
//
// riscv-tests convention: the program stores 1 to tohost on PASS, and
// (test_number << 1) | 1 on FAIL.
`timescale 1ns/1ps
module tb_soc;
  logic clk = 1'b0;
  logic rst = 1'b1;
  always #5 clk <= ~clk;

  logic        retire_valid, illegal_instr, dbg_dmem_we;
  logic [31:0] retire_pc, retire_instr, dbg_dmem_addr, dbg_dmem_wdata;

  soc_top dut (.*);

  string       hex_file;
  logic [31:0] tohost;
  longint unsigned max_cycles;
  bit          trace;
  longint unsigned cycles = 0;

  initial begin
    if (!$value$plusargs("hex=%s", hex_file)) begin
      $display("[TB] ERROR: no +hex=<file> given");
      $fatal(1);
    end
    if (!$value$plusargs("tohost=%h", tohost))       tohost     = 32'h8000_1000;
    if (!$value$plusargs("max_cycles=%d", max_cycles)) max_cycles = 100000;
    trace = $test$plusargs("trace");

    $readmemh(hex_file, dut.u_mem.mem);
    $display("[TB] loaded %s, tohost=0x%08h", hex_file, tohost);

    repeat (3) @(posedge clk);
    rst = 1'b0;
  end

  always @(posedge clk) begin
    if (!rst) begin
      cycles <= cycles + 1;

      if (trace && retire_valid)
        $display("[TRACE] %0d pc=%08h instr=%08h", cycles, retire_pc, retire_instr);

      if (illegal_instr) begin
        $display("[TB] FAIL: illegal instruction %08h at pc %08h", retire_instr, retire_pc);
        $finish;
      end

      if (dbg_dmem_we && dbg_dmem_addr == tohost) begin
        if (dbg_dmem_wdata == 32'd1)
          $display("[TB] PASS (%0d cycles)", cycles + 1);
        else
          $display("[TB] FAIL: test %0d failed (tohost=%0d)", dbg_dmem_wdata >> 1, dbg_dmem_wdata);
        $finish;
      end

      if (cycles >= max_cycles) begin
        $display("[TB] FAIL: timeout after %0d cycles", cycles);
        $finish;
      end
    end
  end
endmodule
