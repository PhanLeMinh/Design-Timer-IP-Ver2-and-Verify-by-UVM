################################################################################
# run_all.tcl - Run Complete Physical Design Flow in Innovus
################################################################################

source scripts/pnr_vars.tcl

puts ">>> Starting Complete Physical Design Flow for: $DESIGN_NAME ..."

source scripts/01_init.tcl
source scripts/02_floorplan.tcl
source scripts/03_place.tcl
source scripts/04_cts.tcl
source scripts/05_route.tcl
source scripts/06_signoff.tcl

puts ">>> Complete PnR flow finished!"
