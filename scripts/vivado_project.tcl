# Recreate the Vivado project from the sources in this repo.
#   Vivado Tcl console:  cd <repo>; source scripts/vivado_project.tcl
#   or command line:     vivado -mode batch -source scripts/vivado_project.tcl
# The project goes in vivado/ (ignored by git), so the repo only holds sources.
set root [file normalize [file dirname [info script]]/..]
create_project riscv_cpu $root/vivado/riscv_cpu -part xc7a35tcpg236-1 -force

set rtl [list riscv_pkg alu imm_gen reg_file branch_unit control_unit lsu rv32i_core memory soc_top]
foreach f $rtl { add_files -norecurse $root/rtl/$f.sv }
set_property top soc_top [current_fileset]

add_files -fileset sim_1 -norecurse $root/tb/tb_soc.sv
set_property top tb_soc [get_filesets sim_1]

# Default simulation: run the addi test. Change the plusargs to run another test.
set_property -name {xsim.simulate.xsim.more_options} \
  -value "-testplusarg hex=$root/tests/hex/rv32ui-addi.hex -testplusarg tohost=80001000" \
  -objects [get_filesets sim_1]
set_property -name {xsim.simulate.runtime} -value {all} -objects [get_filesets sim_1]
update_compile_order -fileset sources_1
