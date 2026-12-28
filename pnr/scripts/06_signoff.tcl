################################################################################
# 06_signoff.tcl - Filler Insertion, Physical Verification & Data Export
################################################################################

source scripts/pnr_vars.tcl

puts "=========================================================="
puts "  STEP 6: SIGNOFF & EXPORT"
puts "=========================================================="

# 1. Add Filler Cells
addFiller -cell {FILL64 FILL32 FILL16 FILL8 FILL4 FILL2 FILL1} -prefix FILLER

# 2. Physical Verification (DRC & Connectivity)
verify_connectivity -error 1000 -warning 50 -report "$RPT_DIR/connectivity.rpt"
verify_drc -limit 1000 -report "$RPT_DIR/drc.rpt"

# 3. Final Signoff Timing Reports
setAnalysisMode -analysisType onChipVariation -cppr both
timeDesign -postRoute -outDir "$RPT_DIR/signoff_setup"
timeDesign -postRoute -hold -outDir "$RPT_DIR/signoff_hold"

# 4. Export Post-Route Outputs
# DEF
defOut -floorplan -netlist -routing "$OUT_DIR/${DESIGN_NAME}_final.def"

# Verilog Netlist (for Gate-level Simulation & LVS)
saveNetlist "$OUT_DIR/${DESIGN_NAME}_final.v"
saveNetlist "$OUT_DIR/${DESIGN_NAME}_final_pg.v" -includePowerGround

# Parasitics (Extract RC & dump SPEF)
extractRC
rcOut -spef "$OUT_DIR/${DESIGN_NAME}.spef"

# Save Innovus Design Database
saveDesign "$OUT_DIR/${DESIGN_NAME}.enc"

puts "=========================================================="
puts "  ALL PHYSICAL DESIGN STEPS COMPLETED SUCCESSFULLY!"
puts "  Outputs saved to: $OUT_DIR"
puts "  Reports saved to: $RPT_DIR"
puts "=========================================================="
