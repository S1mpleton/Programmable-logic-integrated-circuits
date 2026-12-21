# Examples: vivado -mode batch -source scripts/vivado.tcl -tclargs 5 bd build
#           vivado -mode batch -source scripts/vivado.tcl -tclargs 2 rtl create
set root [file dirname [file dirname [file normalize [info script]]]]
set lab [lindex $argv 0]
set mode [lindex $argv 1]
set action [lindex $argv 2]
if {$mode eq ""} {set mode rtl}
if {$action eq ""} {set action create}
if {$lab ni {2 3 4 5} || $mode ni {rtl bd} || $action ni {create build} ||
    ($mode eq "bd" && $lab != 5)} {
    error "Usage: -tclargs <2|3|4|5> <rtl|bd> <create|build>. BD is lab 5 only."
}
set part xc7a35tcpg236-1
set name lab_${lab}_$mode
set out [file join $root build $name]
file mkdir $out
if {$mode eq "bd"} {
    source [file join $root scripts block_design.tcl]
    prepare_ips $root $out $part
}
create_project -force $name $out -part $part
set_property target_language Verilog [current_project]
set_property simulator_language Verilog [current_project]

if {$mode eq "rtl"} {
    set src [glob -directory $root/common *.v]
    for {set n 2} {$n <= $lab} {incr n} {
        foreach f [glob -directory $root/lab_$n/src *.v] {
            if {$n == $lab || ![string match "top_lab*" [file tail $f]]} {lappend src $f}
        }
    }
    add_files -fileset sources_1 -norecurse $src
    set_property top top_lab$lab [get_filesets sources_1]
    add_files -fileset sim_1 -norecurse [glob -directory $root/lab_$lab/sim tb_*.v]
    set bench [dict get {2 tb_top_lab2 3 tb_top_lab3 4 tb_game_motion 5 tb_running_light} $lab]
    set_property top $bench [get_filesets sim_1]
    set_property xsim.simulate.runtime all [get_filesets sim_1]
    update_compile_order -fileset sim_1
    add_files -fileset constrs_1 -norecurse $root/constraints/clock.xdc
} else {
    # Clocking Wizard supplies the primary/generated clock constraints for the BD.
    build_diagram $out
}
add_files -fileset constrs_1 -norecurse $root/constraints/basys3.xdc
if {$lab >= 4} { add_files -fileset constrs_1 -norecurse $root/constraints/finish.xdc }
update_compile_order -fileset sources_1
puts "Project: [file join $out $name.xpr]"

if {$action eq "build"} {
    launch_runs synth_1 -jobs 2
    wait_on_run synth_1
    if {[get_property PROGRESS [get_runs synth_1]] ne "100%"} {error "Synthesis failed"}
    open_run synth_1
    report_utilization -file [file join $out utilization_synth.rpt]
    close_design
    launch_runs impl_1 -to_step write_bitstream -jobs 2
    wait_on_run impl_1
    if {[get_property PROGRESS [get_runs impl_1]] ne "100%"} {error "Implementation failed"}
    open_run impl_1
    report_timing_summary -report_unconstrained -file [file join $out timing.rpt]
    report_clocks -file [file join $out clocks.rpt]
    report_utilization -file [file join $out utilization_impl.rpt]
    report_drc -file [file join $out drc.rpt]
    check_timing -verbose -file [file join $out check_timing.rpt]
    set metrics [open [file join $out timing_summary.txt] w]
    foreach prop {STATS.WNS STATS.TNS STATS.WHS STATS.THS} {
        puts $metrics "$prop = [get_property $prop [get_runs impl_1]]"
    }
    close $metrics
    set bits [glob -directory [get_property DIRECTORY [get_runs impl_1]] *.bit]
    if {[llength $bits] != 1} {error "Expected a single bitstream in impl_1"}
    file copy -force [lindex $bits 0] [file join $out $name.bit]
    puts "Review timing.rpt, check_timing.rpt, drc.rpt and run logs before programming."
}
