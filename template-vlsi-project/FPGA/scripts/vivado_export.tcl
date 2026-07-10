# scripts/vivado_export.tcl
# inverse of vivado_build.tcl
# pulls any file vivado is holding locally inside vivado_out back into
# rtl/ ip/ sim/tb_design/ constraints/ so the next build picks it up
# from the tracked folders instead of the project
#

set current_dir [file normalize [file dirname [info script]]]
set fpga_root [file normalize [file join $current_dir ..]]
set project_root [file normalize [file join $current_dir .. ..]]
set project_name [file tail $project_root]
set project_dir [file join $fpga_root vivado_out]
set rtl_dir [file join $fpga_root rtl]
set ip_dir [file join $fpga_root ip]
set sim_dir [file join $fpga_root sim tb_design]
set constr_dir [file join $fpga_root constraints]

set already_open [expr {[llength [get_projects -quiet]] > 0}]

if {!$already_open} {
    set xpr_file [file join $project_dir "$project_name.xpr"]
    if {![file exists $xpr_file]} {
        puts "no active project to export"
        exit 0
    }
    open_project $xpr_file
}

file mkdir $rtl_dir
file mkdir $ip_dir
file mkdir $sim_dir
file mkdir $constr_dir

# copies a file out of vivado_out into dest_dir
# does nothing if the file already lives outside the project
# warns instead of overwriting if the tracked copy looks newer
proc export_local_file {file_path dest_dir project_dir} {
    set norm_path [file normalize $file_path]
    set norm_project [file normalize $project_dir]
    if {[string first $norm_project $norm_path] != 0} {
        return
    }
    set dest [file join $dest_dir [file tail $norm_path]]
    if {[file exists $dest]} {
        set old_mtime [file mtime $dest]
        set new_mtime [file mtime $norm_path]
        if {$old_mtime > $new_mtime} {
            puts "warning: $dest is newer than the project copy, skipping overwrite, check manually"
            return
        }
    }
    file copy -force $norm_path $dest
    puts "recovered [file tail $norm_path] -> $dest"
}

# 1. design sources, skip generated bd wrapper verilog
set design_files [get_files -filter {FILE_TYPE == Verilog || FILE_TYPE == SystemVerilog} -of_objects [get_filesets sources_1]]
foreach f $design_files {
    if {[string match "*srcs/sources_1/bd/*/hdl/*" $f]} {
        continue
    }
    export_local_file $f $rtl_dir $project_dir
}

# 2. standalone ip
set xci_files [get_files -filter {FILE_TYPE == "IP"} -of_objects [get_filesets sources_1]]
foreach f $xci_files {
    export_local_file $f $ip_dir $project_dir
}

# 3. block designs
# the .bd itself is never tracked, only the tcl that recreates it
# always re-export so gui edits to an existing bd are captured
set bd_files [get_files -filter {FILE_TYPE == "Block Designs"} -of_objects [get_filesets sources_1]]
foreach f $bd_files {
    set bd_name [file rootname [file tail $f]]
    open_bd_design $f
    write_bd_tcl -force [file join $ip_dir "$bd_name.tcl"]
    puts "exported block design $bd_name -> ip/$bd_name.tcl"
}

# 4. sim sources, normalized via python
set sim_src_files [get_files -filter {FILE_TYPE == Verilog || FILE_TYPE == SystemVerilog} -of_objects [get_filesets sim_1]]
set local_sim_files {}
foreach f $sim_src_files {
    set norm_path [file normalize $f]
    if {[string first [file normalize $project_dir] $norm_path] == 0} {
        lappend local_sim_files $norm_path
    }
}
if {[llength $local_sim_files] > 0} {
    set py_script [file join $current_dir normalize_tb.py]
    set cmd [linsert $local_sim_files 0 exec python3 $py_script $sim_dir]
    if {[catch {eval $cmd} result]} {
        puts $result
    } else {
        puts $result
    }
}

# 5. constraints
set constr_files [get_files -filter {FILE_TYPE == "XDC"} -of_objects [get_filesets constrs_1]]
foreach f $constr_files {
    export_local_file $f $constr_dir $project_dir
}

if {!$already_open} {
    close_project
}
puts "prep export complete"