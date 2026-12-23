set root [file dirname [file normalize [info script]]]
create_project rv32i $root/build -part xc7s50csga324-1
add_files [glob $root/rtl/*.v]
add_files -fileset sim_1 $root/sim/riscv_top_tb.v
add_files -fileset constrs_1 $root/rv32i.xdc
set_property top riscv_top [get_filesets sources_1]
set_property top riscv_top_tb [get_filesets sim_1]
update_compile_order -fileset sources_1
update_compile_order -fileset sim_1
