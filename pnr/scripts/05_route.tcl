################################################################################
# 05_route.tcl - NanoRoute & Post-Route Optimization
################################################################################

source scripts/pnr_vars.tcl

puts "=========================================================="
puts "  STEP 5: DETAILED ROUTING (NANOROUTE)"
puts "=========================================================="

# 1. Routing Options
setNanoRouteMode -quiet -routeWithTimingDriven true
setNanoRouteMode -quiet -routeWithSiDriven true
setNanoRouteMode -quiet -routeBottomRoutingLayer 1
setNanoRouteMode -quiet -routeTopRoutingLayer 9

# 2. Detailed Routing
routeDesign -globalDetail

# Set OCV mode for post-route optimization & analysis
setAnalysisMode -analysisType onChipVariation -cppr both

# 3. Post-Route Setup & Hold Optimization
optDesign -postRoute
optDesign -postRoute -hold

# 4. Post-Route Timing Reports
timeDesign -postRoute -outDir "$RPT_DIR/postRoute_setup"
timeDesign -postRoute -hold -outDir "$RPT_DIR/postRoute_hold"

puts "=========================================================="
puts "  ROUTING COMPLETED!"
puts "=========================================================="
