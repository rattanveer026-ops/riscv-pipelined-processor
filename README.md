# RV32 RISC-V Processor (SystemVerilog)

A RISC-V processor built up step by step, from a single-cycle RV32I core to a
verified, pipelined, cached RV32IM system with traps, branch prediction and an
FPGA demo. Every step is checked against the official RISC-V test suites.

![ci](https://github.com/rattanveer026-ops/riscv-pipelined-processor/actions/workflows/ci.yml/badge.svg)

## Current status

**Milestone 1 (done): complete single-cycle RV32I core**

- All 37 RV32I user-level instructions: LUI, AUIPC, JAL, JALR, all six branches,
  byte/halfword/word loads and stores (signed and unsigned), and every ALU op.
  FENCE, FENCE.I, ECALL and EBREAK decode as no-ops until traps exist.
- Illegal instructions are detected and reported.
- Unified memory, so self-modifying code (`fence_i` test) behaves correctly.
- Self-checking testbench running **41 of 42 rv32ui riscv-tests: 41 passing**.
  (`ma_data` needs misaligned-access traps and is enabled in Phase 2.)
- GitHub Actions CI runs lint and the full regression on every push.

## Roadmap

| Milestone | Target | Contents |
|---|---|---|
| 1 | Dec 8-10 | Full RV32I, Verilator testbench, rv32ui riscv-tests, CI |
| 2 | Dec 11-14 | 5-stage pipeline, forwarding, load-use stalls, branch flush; lockstep co-simulation against Spike |
| 3 | Dec 15-17 | M extension (single-cycle multiplier, multi-cycle divider), rv32um tests |
| 4 | Dec 18-22 | Valid/ready memory interface, I-cache and D-cache, performance counters (CPI, miss rates) |
| 5 | Semester | Zicsr, machine-mode traps and interrupts, CLINT timer, RISCOF compliance |
| 6 | Semester | BTB + gshare branch predictor, riscv-formal proofs |
| 7 | Semester | FPGA SoC with UART running C programs and CoreMark; CPI design-space study |
| Stretch | | FreeRTOS, C extension, OpenLane/Sky130 layout |

## Repository layout

```
rtl/            synthesizable RTL
  riscv_pkg.sv    opcodes, ALU ops, control bundle
  rv32i_core.sv   the core (fetch, decode, execute, memory, writeback)
  control_unit.sv decoder, alu.sv, imm_gen.sv, reg_file.sv,
  branch_unit.sv  lsu.sv (load/store alignment)
  memory.sv       unified dual-port RAM
  soc_top.sv      core + memory
tb/tb_soc.sv    self-checking testbench (Verilator and Vivado xsim)
sw/riscv-tests-env/  bare-metal environment and linker script for riscv-tests
tests/hex/      prebuilt test images, so tests run without a RISC-V compiler
scripts/        Vivado project script, Windows xsim regression, bin2hex
third_party/riscv-tests  official test suite (git submodule)
```

## Running the tests

### Linux / WSL / CI

```
git clone --recursive https://github.com/rattanveer026-ops/riscv-pipelined-processor
sudo apt install verilator gcc-riscv64-unknown-elf    # Ubuntu 24.04
make test              # build and run all rv32ui tests
make run T=addi TRACE=1  # one test with an instruction trace
```

### Windows with Vivado only

The prebuilt images in `tests/hex/` mean no RISC-V compiler is needed.

```
# from a shell where Vivado's settings64.bat has been run
powershell -ExecutionPolicy Bypass -File scripts\xsim_regress.ps1
powershell -ExecutionPolicy Bypass -File scripts\xsim_regress.ps1 -Test addi
```

To work in the Vivado GUI, run `source scripts/vivado_project.tcl` in the Tcl
console from the repo root. It recreates the project in `vivado/`.

## How the tests work

Each riscv-tests program runs a series of numbered checks and, at the end,
stores to a `tohost` word: `1` means pass, `(n << 1) | 1` means check `n`
failed. The testbench watches the data port for that store, prints the result
and stops. It also stops on an illegal instruction or a timeout.
