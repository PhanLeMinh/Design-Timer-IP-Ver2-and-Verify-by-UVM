################################################################################
# 01_init.tcl - Initialize Design in Innovus
################################################################################

source scripts/pnr_vars.tcl

puts "=========================================================="
puts "  STEP 1: INITIALIZE DESIGN"
puts "=========================================================="

# 1. Setup Design Config
set init_verilog       $NETLIST_FILE
set init_top_cell      $DESIGN_NAME
set init_lef_file      [list $TECH_LEF $CELL_LEF]
set init_mmmc_file     "$SCRIPT_DIR/mmmc.view"
set init_pwr_net       $POWER_NET
set init_gnd_net       $GROUND_NET

# 2. Run Init
init_design

# 3. Connect Global Power & Ground Nets
clearGlobalNets
globalNetConnect $POWER_NET  -type pgpin -pin VDD -inst * -module {}
globalNetConnect $GROUND_NET -type pgpin -pin VSS -inst * -module {}
globalNetConnect $POWER_NET  -type tiehi -inst * -module {}
globalNetConnect $GROUND_NET -type tielo -inst * -module {}

# 4. Check Design
checkDesign -all -outDir "$RPT_DIR/check_design"

puts "=========================================================="
puts "  DESIGN INITIALIZATION COMPLETED!"
puts "=========================================================="
