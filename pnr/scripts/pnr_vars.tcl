################################################################################
# pnr_vars.tcl - Global Variables for Innovus Physical Design
################################################################################

set PROJ_DIR        "/home/minhphan/project/timer_ip_v2"
set DESIGN_NAME     "timer_top"

# Netlist & SDC from synthesis
set NETLIST_FILE    "$PROJ_DIR/synth/outputs/timer_top_netlist.v"
set SDC_FILE        "$PROJ_DIR/synth/outputs/timer_top_synth.sdc"

# Library paths
set LIB_DIR         "$PROJ_DIR/lib/gsclib045_all_v4.7"
set TECH_LEF        "$LIB_DIR/gsclib045_tech/lef/gsclib045_tech.lef"
set CELL_LEF        "$LIB_DIR/gsclib045/lef/gsclib045_macro.lef"

# Timing libraries
set SLOW_LIB        "$LIB_DIR/gsclib045/timing/slow_vdd1v0_basicCells.lib"
set FAST_LIB        "$LIB_DIR/gsclib045/timing/fast_vdd1v0_basicCells.lib"

# QRC / Tch file
set QRC_TECH        "$LIB_DIR/gsclib045_tech/qrc/qx/gpdk045.tch"

# Power nets
set POWER_NET       "VDD"
set GROUND_NET      "VSS"

# Directories
set SCRIPT_DIR      "$PROJ_DIR/pnr/scripts"
set RPT_DIR         "$PROJ_DIR/pnr/reports"
set OUT_DIR         "$PROJ_DIR/pnr/outputs"
