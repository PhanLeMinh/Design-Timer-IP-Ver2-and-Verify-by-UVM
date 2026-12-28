################################################################################
# 04_cts.tcl - Clock Tree Synthesis (CTS / CCOpt) & Post-CTS Optimization
################################################################################

source scripts/pnr_vars.tcl

puts "=========================================================="
puts "  STEP 4: CLOCK TREE SYNTHESIS (CCOPT)"
puts "=========================================================="

# 1. Specify CTS Cells
set_ccopt_property buffer_cells   {CLKBUFX2 CLKBUFX3 CLKBUFX4 CLKBUFX6 CLKBUFX8 CLKBUFX12}
set_ccopt_property inverter_cells {CLKINVX2 CLKINVX3 CLKINVX4 CLKINVX6 CLKINVX8 CLKINVX12}

# 2. Create Clock Tree Spec
create_ccopt_clock_tree_spec

# 3. Run CCOpt
ccopt_design

# 4. Post-CTS Setup & Hold Optimization
optDesign -postCTS
optDesign -postCTS -hold

# 5. Timing Reports (Post-CTS)
timeDesign -postCTS -outDir "$RPT_DIR/postCTS_setup"
timeDesign -postCTS -hold -outDir "$RPT_DIR/postCTS_hold"

puts "=========================================================="
puts "  CTS COMPLETED!"
puts "=========================================================="
