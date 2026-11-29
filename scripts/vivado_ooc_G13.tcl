# Group G13 / Task T13: Vivado out-of-context synthesis
# Target: Digilent Basys 3, xc7a35tcpg236-1 (Artix-7)
#
# Save as: scripts/vivado_ooc_G13.tcl
# Run from Vivado Tcl Console:
#   source {E:/path/to/riscV16-main/scripts/vivado_ooc_G13.tcl}
#
# These blocks are combinational and have no clock ports. A 20 ns virtual
# clock and zero input/output delays are used to request input-to-output
# timing estimates. This is post-synthesis, out-of-context timing analysis;
# it is NOT routed timing closure or a full-core timing result.

set script_file [file normalize [info script]]
if {$script_file eq ""} {
    error "Could not determine this Tcl script's location."
}

set repo_root  [file normalize [file join [file dirname $script_file] ..]]
set part_name  "xc7a35tcpg236-1"
set rtl_dir    [file join $repo_root "rtl"]
set inc_dir    [file join $repo_root "include"]
set doc_dir    [file join $repo_root "doc"]
set out_dir    [file join $doc_dir "evidence" "vivado"]
set build_dir  [file join $repo_root "build"]
set project_dir [file join $build_dir "vivado_ooc"]

set forward_rtl [file join $rtl_dir "forward_unit.v"]
set mux_rtl     [file join $rtl_dir "wb_mux.v"]
set defs_file   [file join $inc_dir "rv16_defs.vh"]

foreach required_file [list $forward_rtl $mux_rtl $defs_file] {
    if {![file exists $required_file]} {
        error "Required source file not found: $required_file"
    }
}
if {![file isdirectory $inc_dir]} {
    error "Include directory not found: $inc_dir"
}

file mkdir $out_dir
file mkdir $build_dir

# Write a virtual 50 MHz clock and zero I/O delays for combinational paths.
set xdc_file [file join $out_dir "g13_virtual_50mhz.xdc"]
set xdc_handle [open $xdc_file "w"]
puts $xdc_handle "# Virtual 50 MHz reference for standalone combinational block timing."
puts $xdc_handle "create_clock -name VIRTUAL_50MHZ -period 20.000"
puts $xdc_handle "set_input_delay -clock VIRTUAL_50MHZ 0.000 \[all_inputs\]"
puts $xdc_handle "set_output_delay -clock VIRTUAL_50MHZ 0.000 \[all_outputs\]"
close $xdc_handle

# Start a fresh project. Tcl variable/command substitutions below are
# deliberately passed directly to -file; do NOT wrap report paths in [list].
catch {close_project}
create_project -force g13_t13_ooc $project_dir -part $part_name
set_property target_language Verilog [current_project]
set_property simulator_language Mixed [current_project]

# [list ...] is appropriate here because add_files accepts a file list.
add_files -norecurse [list $forward_rtl $mux_rtl $defs_file]
set_property include_dirs [list $inc_dir] [current_fileset]
add_files -fileset constrs_1 -norecurse [list $xdc_file]
update_compile_order -fileset sources_1

foreach top_name [list "forward_unit" "wb_mux"] {
    puts ""
    puts "============================================================"
    puts "G13 Vivado OOC synthesis: $top_name"
    puts "Part: $part_name | Virtual timing budget: 20.000 ns (50 MHz)"
    puts "============================================================"

    catch {close_design}
    set_property top $top_name [current_fileset]
    update_compile_order -fileset sources_1

    synth_design -top $top_name -part $part_name -mode out_of_context

    # IMPORTANT: no [list ...] around -file paths. This avoids literal
    # braces becoming part of the filename when the path contains spaces.
    set util_file [file join $out_dir "${top_name}_utilization.rpt"]
    set summary_file [file join $out_dir "${top_name}_timing_summary.rpt"]
    set paths_file [file join $out_dir "${top_name}_worst_paths.rpt"]
    set drc_file [file join $out_dir "${top_name}_drc.rpt"]
    set checkpoint_file [file join $out_dir "${top_name}_post_synth.dcp"]

    report_utilization -file $util_file
    report_timing_summary -file $summary_file
    report_timing -delay_type max \
        -from [all_inputs] -to [all_outputs] \
        -max_paths 10 -file $paths_file
    report_drc -file $drc_file
    write_checkpoint -force $checkpoint_file

    puts "Reports written for $top_name in: $out_dir"
}

puts ""
puts "G13 Vivado OOC synthesis finished."
puts "Review utilization, timing_summary, worst_paths and DRC reports."
puts "These are post-synthesis OOC estimates, not routed timing closure."
puts "Report directory: $out_dir"
