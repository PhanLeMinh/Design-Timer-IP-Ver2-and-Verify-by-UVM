################################################################################
# 02_floorplan.tcl - Floorplan & Power Planning
################################################################################

source scripts/pnr_vars.tcl

puts "=========================================================="
puts "  STEP 2: FLOORPLAN & POWER PLANNING"
puts "=========================================================="

# 1. Floorplan Setup (Aspect ratio 1.0, 70% utilization, 10um margin)
floorPlan -site CoreSite -r 1.0 0.70 10.0 10.0 10.0 10.0

# 2. Add Power Rings around the Core
addRing -nets [list $POWER_NET $GROUND_NET] \
        -type core_rings \
        -follow core \
        -layer {top Metal9 bottom Metal9 left Metal8 right Metal8} \
        -width {top 1.6 bottom 1.6 left 1.6 right 1.6} \
        -spacing {top 0.8 bottom 0.8 left 0.8 right 0.8} \
        -offset {top 1.8 bottom 1.8 left 1.8 right 1.8}

# 3. Add Power Stripes (Vertical and Horizontal)
addStripe -nets [list $GROUND_NET $POWER_NET] \
          -layer Metal8 \
          -direction vertical \
          -width 1.2 \
          -spacing 0.8 \
          -set_to_set_distance 20 \
          -start_offset 10

# 4. Special Route - Connect Standard Cell Power Rails (Metal1) to Power Grid
sroute -connect { corePin } \
       -layerChangeRange { Metal1 Metal9 } \
       -blockPinTarget { nearestTarget } \
       -corePinTarget { firstAfterRowEnd } \
       -allowJogging 1 \
       -nets [list $POWER_NET $GROUND_NET]

# 5. Verify Power Grid Connectivity
verify_connectivity -type regular -error 1000 -warning 50
verify_connectivity -type special -error 1000 -warning 50

puts "=========================================================="
puts "  FLOORPLAN COMPLETED!"
puts "=========================================================="
