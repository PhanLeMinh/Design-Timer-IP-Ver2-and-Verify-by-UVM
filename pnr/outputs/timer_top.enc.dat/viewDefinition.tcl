if {![namespace exists ::IMEX]} { namespace eval ::IMEX {} }
set ::IMEX::dataVar [file dirname [file normalize [info script]]]
set ::IMEX::libVar ${::IMEX::dataVar}/libs

create_library_set -name fast_lib\
   -timing\
    [list ${::IMEX::libVar}/mmmc/fast_vdd1v0_basicCells.lib]
create_library_set -name slow_lib\
   -timing\
    [list ${::IMEX::libVar}/mmmc/slow_vdd1v0_basicCells.lib]
create_rc_corner -name rc_fast\
   -preRoute_res 1\
   -postRoute_res 1\
   -preRoute_cap 1\
   -postRoute_cap 1\
   -postRoute_xcap 1\
   -preRoute_clkres 0\
   -preRoute_clkcap 0\
   -T 0\
   -qx_tech_file ${::IMEX::libVar}/mmmc/rc_fast/gpdk045.tch
create_rc_corner -name rc_slow\
   -preRoute_res 1\
   -postRoute_res 1\
   -preRoute_cap 1\
   -postRoute_cap 1\
   -postRoute_xcap 1\
   -preRoute_clkres 0\
   -preRoute_clkcap 0\
   -T 125\
   -qx_tech_file ${::IMEX::libVar}/mmmc/rc_fast/gpdk045.tch
create_delay_corner -name dc_setup\
   -library_set slow_lib\
   -rc_corner rc_slow
create_delay_corner -name dc_hold\
   -library_set fast_lib\
   -rc_corner rc_fast
create_constraint_mode -name func_mode\
   -sdc_files\
    [list ${::IMEX::dataVar}/mmmc/modes/func_mode/func_mode.sdc]
create_analysis_view -name view_hold -constraint_mode func_mode -delay_corner dc_hold -latency_file ${::IMEX::dataVar}/mmmc/views/view_hold/latency.sdc
create_analysis_view -name view_setup -constraint_mode func_mode -delay_corner dc_setup -latency_file ${::IMEX::dataVar}/mmmc/views/view_setup/latency.sdc
set_analysis_view -setup [list view_setup] -hold [list view_hold]
