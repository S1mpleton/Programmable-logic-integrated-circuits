# Package the logic and the Basys3 interface as two reusable custom IP blocks.
proc package_unit {unit files out part} {
    set temp [file join $out package_$unit]
    set dest [file join $out ip_repo $unit]
    create_project -force pack_$unit $temp -part $part
    set_property target_language Verilog [current_project]
    add_files -norecurse $files
    set_property top $unit [get_filesets sources_1]
    update_compile_order -fileset sources_1
    ipx::package_project -root_dir $dest -vendor student.org -library led \
        -taxonomy /UserIP -import_files -set_current true
    set core [ipx::current_core]
    set_property name $unit $core
    set_property version 1.0 $core
    set_property display_name $unit $core
    ipx::create_xgui_files $core
    ipx::update_checksums $core
    ipx::check_integrity $core
    ipx::save_core $core
    ipx::unload_core [file join $dest component.xml]
    close_project
}

proc prepare_ips {root out part} {
    set core_files {}
    foreach n {2 3 4} {
        foreach f [glob -directory $root/lab_$n/src *.v] {
            if {![string match "top_lab*" [file tail $f]]} { lappend core_files $f }
        }
    }
    lappend core_files $root/lab_5/src/running_light.v
    set panel_files [glob -directory $root/common *.v]
    lappend panel_files $root/lab_2/src/tick_gen.v \
        $root/lab_5/src/basys3_io.v $root/lab_5/src/score_bcd.v
    package_unit running_light $core_files $out $part
    package_unit basys3_io $panel_files $out $part
}

proc build_diagram {out} {
    set_property ip_repo_paths [list [file join $out ip_repo]] [current_project]
    update_ip_catalog
    create_bd_design led_system
    create_bd_cell -type ip -vlnv student.org:led:running_light:1.0 game
    create_bd_cell -type ip -vlnv student.org:led:basys3_io:1.0 panel
    set wiz [create_bd_cell -type ip -vlnv xilinx.com:ip:clk_wiz:6.0 clock_manager]
    set_property -dict [list CONFIG.PRIM_SOURCE {Single_ended_clock_capable_pin} \
        CONFIG.PRIM_IN_FREQ {100.000} CONFIG.CLKOUT1_REQUESTED_OUT_FREQ {100.000} \
        CONFIG.USE_RESET {false} CONFIG.USE_LOCKED {true}] $wiz
    create_bd_port -dir I -type clk -freq_hz 100000000 clk
    connect_bd_net [get_bd_ports clk] [get_bd_pins clock_manager/clk_in1]
    connect_bd_net [get_bd_pins clock_manager/clk_out1] [get_bd_pins game/clk] [get_bd_pins panel/clk]
    connect_bd_net [get_bd_pins clock_manager/locked] [get_bd_pins panel/locked]
    foreach name {rst_btn start_btn dir_btn finish_btn} {
        create_bd_port -dir I $name
        connect_bd_net [get_bd_ports $name] [get_bd_pins panel/$name]
    }
    foreach {name msb} {led 15 seg 6 an 3} {
        create_bd_port -dir O -from $msb -to 0 $name
        connect_bd_net [get_bd_pins panel/$name] [get_bd_ports $name]
    }
    create_bd_port -dir O dp
    connect_bd_net [get_bd_pins panel/dp] [get_bd_ports dp]
    foreach name {rst start button finish} {
        connect_bd_net [get_bd_pins panel/$name] [get_bd_pins game/$name]
    }
    foreach name {position score done} {
        connect_bd_net [get_bd_pins game/$name] [get_bd_pins panel/$name]
    }
    validate_bd_design
    save_bd_design
    set bd [get_files */led_system.bd]
    generate_target all $bd
    set wrapper [make_wrapper -files $bd -top]
    add_files -norecurse $wrapper
    set_property top led_system_wrapper [get_filesets sources_1]
    write_bd_tcl -force [file join $out led_system.tcl]
}
