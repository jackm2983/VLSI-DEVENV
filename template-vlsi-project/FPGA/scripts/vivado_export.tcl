# scripts/vivado_export.tcl
set current_dir [file normalize [file dirname [info script]]]
set fpga_root [file normalize [file join $current_dir ..]]
set project_root [file normalize [file join $current_dir .. ..]]
set project_name [file tail $project_root]
set project_dir [file join $fpga_root vivado_out]
set ip_dir [file join $fpga_root ip]

if {[file exists [file join $project_dir $project_name.xpr]]} {
    open_project $project_dir/$project_name.xpr
    file mkdir $ip_dir

    # export block designs to tcl scripts
    set bd_files [get_files *.bd]
    foreach bd $bd_files {
        set bd_name [file rootname [file tail $bd]]
        open_bd_design $bd
        write_bd_tcl -force [file join $ip_dir $bd_name.tcl]
        close_bd_design [get_bd_designs $bd_name]
    }

    # copy custom ip catalog .xci configurations
    set xci_files [get_files *.xci]
    foreach xci $xci_files {
        if {[string match "*$project_name.srcs*" $xci]} {
            set xci_name [file tail $xci]
            file copy -force $xci [file join $ip_dir $xci_name]
        }
    }
    close_project
}