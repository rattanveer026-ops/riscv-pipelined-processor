# ---------------------------------------------------------------------------
# RV32I core: build + regression
#
#   make test          build riscv-tests (rv32ui) and run them all in Verilator
#   make run T=addi    run one test (add TRACE=1 for an instruction trace)
#   make hex           (re)generate tests/hex/*.hex from riscv-tests sources
#   make lint          Verilator lint of the RTL
#
# Needs: verilator >= 5.0, riscv64-unknown-elf-gcc, python3
# ---------------------------------------------------------------------------
RISCV_PREFIX ?= riscv64-unknown-elf-
CC      := $(RISCV_PREFIX)gcc
OBJCOPY := $(RISCV_PREFIX)objcopy
OBJDUMP := $(RISCV_PREFIX)objdump
NM      := $(RISCV_PREFIX)nm

RTL := rtl/riscv_pkg.sv rtl/alu.sv rtl/imm_gen.sv rtl/reg_file.sv \
       rtl/branch_unit.sv rtl/control_unit.sv rtl/lsu.sv rtl/rv32i_core.sv \
       rtl/memory.sv rtl/soc_top.sv
TB  := tb/tb_soc.sv

BUILD   := build
SIM     := $(BUILD)/sim/Vtb_soc
ISA_DIR := third_party/riscv-tests/isa
HEX_DIR := tests/hex

# rv32ui tests this core runs. ma_data (misaligned access) is excluded until
# the core can trap on misaligned addresses (Phase 2: Zicsr + traps).
RV32UI := simple add addi and andi auipc beq bge bgeu blt bltu bne \
          fence_i jal jalr lb lbu lh lhu lw ld_st lui or ori \
          sb sh sw st_ld sll slli slt slti sltiu sltu sra srai srl srli \
          sub xor xori
TESTS  := $(addprefix rv32ui-,$(RV32UI))

CFLAGS := -march=rv32i_zifencei -mabi=ilp32 -static -mcmodel=medany \
          -fvisibility=hidden -nostdlib -nostartfiles \
          -Isw/riscv-tests-env -I$(ISA_DIR)/macros/scalar \
          -Tsw/riscv-tests-env/link.ld

VFLAGS := --binary --timing -j 0 -Wall -Wno-DECLFILENAME -Wno-UNUSEDSIGNAL \
          --top-module tb_soc -Mdir $(BUILD)/sim

.PHONY: all test run hex lint clean
all: test

# ---------------- simulator ----------------
$(SIM): $(RTL) $(TB)
	@mkdir -p $(BUILD)/sim
	verilator $(VFLAGS) $(RTL) $(TB) -o Vtb_soc

lint:
	verilator --lint-only -Wall -Wno-DECLFILENAME -Wno-UNUSEDSIGNAL --top-module soc_top $(RTL)

# ---------------- test programs ----------------
$(BUILD)/elf/rv32ui-%.elf: $(ISA_DIR)/rv32ui/%.S sw/riscv-tests-env/riscv_test.h sw/riscv-tests-env/link.ld
	@mkdir -p $(dir $@)
	$(CC) $(CFLAGS) $< -o $@
	$(OBJDUMP) -d $@ > $(@:.elf=.dump)

$(HEX_DIR)/%.hex: $(BUILD)/elf/%.elf
	@mkdir -p $(dir $@)
	$(OBJCOPY) -O binary $< $(BUILD)/elf/$*.bin
	python3 scripts/bin2hex.py $(BUILD)/elf/$*.bin $@
	@printf '%s\n' "$$($(NM) $< | awk '/ tohost$$/{print $$1}')" > $(HEX_DIR)/$*.tohost

hex: $(addprefix $(HEX_DIR)/,$(addsuffix .hex,$(TESTS)))

# ---------------- regression ----------------
test: $(SIM) hex
	@pass=0; fail=0; failed=""; \
	for t in $(TESTS); do \
	  out=$$($(SIM) +hex=$(HEX_DIR)/$$t.hex +tohost=$$(cat $(HEX_DIR)/$$t.tohost) 2>&1); \
	  if echo "$$out" | grep -q "\[TB\] PASS"; then pass=$$((pass+1)); printf "  PASS  %s\n" $$t; \
	  else fail=$$((fail+1)); failed="$$failed $$t"; printf "  FAIL  %s  %s\n" $$t "$$(echo "$$out" | grep '\[TB\]' | tail -1)"; fi; \
	done; \
	echo "----------------------------------------"; \
	echo "  $$pass passed, $$fail failed"; \
	[ $$fail -eq 0 ] || { echo "  failed:$$failed"; exit 1; }

run: $(SIM) $(HEX_DIR)/rv32ui-$(T).hex
	$(SIM) +hex=$(HEX_DIR)/rv32ui-$(T).hex +tohost=$$(cat $(HEX_DIR)/rv32ui-$(T).tohost) $(if $(TRACE),+trace)

clean:
	rm -rf build
