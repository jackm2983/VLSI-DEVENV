# scripts/vivado_export.tcl
set project_name "fpga_project"
set project_dir "./vivado_out"
set ip_dir "./ip"

if {[file exists $project_dir/$project_name.xpr]} {
    open_project $project_dir/$project_name.xpr
    file mkdir $ip_dir

    # export block designs to tcl scripts
    set bd_files [get_files *.bd]
    foreach bd $bd_files {
        set bd_name [file rootname [file tail $bd]]
        open_bd_design $bd
        write_bd_tcl -force $ip_dir/$bd_name.tcl
        close_bd_design [get_bd_designs $bd_name]
    }

    # copy custom ip catalog .xci configurations
    set xci_files [get_files *.xci]
    foreach xci $xci_files {
        if {[string match "*$project_name.srcs*" $xci]} {
            set xci_name [file tail $xci]
            file copy -force $xci $ip_dir/$xci_name
        }
    }
    close_project
}