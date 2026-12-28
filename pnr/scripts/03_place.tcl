################################################################################
# 03_place.tcl - Standard Cell Placement & Pre-CTS Optimization
################################################################################

source scripts/pnr_vars.tcl

puts "=========================================================="
puts "  STEP 3: PLACEMENT & PRE-CTS OPTIMIZATION"
puts "=========================================================="

# 1. Placement Mode Settings
setPlaceMode -timingDriven true -congEffort auto

# 2. Place Standard Cells
placeDesign

# 3. Tie Cell Connection
setTieHiLoMode -cell {TIEHI TIELO} -maxDistance 20 -maxFanout 10
addTieHiLo

# 4. Pre-CTS Timing Optimization
optDesign -preCTS

# 5. Timing Reports (Pre-CTS)
timeDesign -preCTS -outDir "$RPT_DIR/preCTS_timing"

puts "=========================================================="
puts "  PLACEMENT COMPLETED!"
puts "=========================================================="
