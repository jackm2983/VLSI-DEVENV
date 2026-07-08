# scripts/vivado_build.tcl
set project_name "fpga_project"
set project_dir "./vivado_out"
set output_dir "./build_output"

create_project -force $project_name $project_dir -part xc7a35tcpg236-1

# 1. reconstruct block designs from tcl scripts
set bd_scripts [glob -nocomplain -directory ./ip *.tcl]
foreach script $bd_scripts {
    source $script
    set bd_file [get_files *.bd]
    generate_target all $bd_file
    make_wrapper -files $bd_file -top
    add_files -norecurse [glob $project_dir/$project_name.srcs/sources_1/bd/*/hdl/*_wrapper.v]
}

# 2. import standalone ip configurations
set xci_files [glob -nocomplain -directory ./ip *.xci]
if {[llength $xci_files] > 0} {
    import_files -norecurse $xci_files
    generate_target all [get_files *.xci]
}

# 3. reference design and simulation source folders in-place
set rtl_files [glob -nocomplain -directory ./rtl *.v *.sv]
if {[llength $rtl_files] > 0} {
    add_files -norecurse $rtl_files
}

set sim_files [glob -nocomplain -directory ./sim/tb_design *.v *.sv]
if {[llength $sim_files] > 0} {
    add_files -fileset sim_1 -norecurse $sim_files
}

update_compile_order -fileset sources_1

# execution execution modes
if {[lindex $argv 0] == "gui"} {
    start_gui
} else {
    launch_runs synth_1 -jobs 4
    wait_on_run synth_1
    launch_runs impl_1 -to_step write_bitstream -jobs 4
    wait_on_run impl_1
    file mkdir $output_dir
    file copy -force $project_dir/$project_name.runs/impl_1/top.bit $output_dir/top.bit
}