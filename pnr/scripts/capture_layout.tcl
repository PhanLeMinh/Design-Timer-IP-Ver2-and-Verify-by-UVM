################################################################################
# capture_layout.tcl - Export Layout Screenshots for Report (Fig 5.1 & Fig 5.2)
#
# Usage (from pnr/ directory):
#   innovus -64 -execute "source scripts/capture_layout.tcl"
#
# Note: Must run WITH GUI (do NOT use -no_gui), because dumpToGIF requires GUI.
################################################################################

source scripts/pnr_vars.tcl

set IMG_DIR "$OUT_DIR/screenshots"
file mkdir $IMG_DIR

puts "=========================================================="
puts "  CAPTURING LAYOUT SCREENSHOTS FOR REPORT"
puts "=========================================================="

# 1. Restore Post-Route Signoff Database
source "$OUT_DIR/${DESIGN_NAME}.enc"

# Ensure GUI is visible and in Physical View
catch { gui_show }
setDrawView place
fit
redraw

# ------------------------------------------------------------------------------
# HINH 5.2: Full Post-Route Layout (Standard Cells + Metal1-Metal9 + Fillers)
# ------------------------------------------------------------------------------
catch { setLayerPreference node_floorplan -isVisible 1 }
catch { setLayerPreference node_cell      -isVisible 1 }
catch { setLayerPreference node_net       -isVisible 1 }
catch { setLayerPreference node_power     -isVisible 1 }
catch { setLayerPreference stdCell        -isVisible 1 }
catch { setLayerPreference inst           -isVisible 1 }
catch { setLayerPreference net            -isVisible 1 }
catch { setLayerPreference clock          -isVisible 1 }
catch { setLayerPreference power          -isVisible 1 }
catch { setLayerPreference specialNet     -isVisible 1 }

fit
redraw
after 1000
dumpToGIF "$IMG_DIR/hinh_5_2_post_route.gif"
puts "Saved: $IMG_DIR/hinh_5_2_post_route.gif"

# ------------------------------------------------------------------------------
# HINH 5.1: Floorplan & Power Grid (Hide signal nets and cells)
# ------------------------------------------------------------------------------
catch { setLayerPreference node_cell  -isVisible 0 }
catch { setLayerPreference node_net   -isVisible 0 }
catch { setLayerPreference stdCell    -isVisible 0 }
catch { setLayerPreference inst       -isVisible 0 }
catch { setLayerPreference net        -isVisible 0 }
catch { setLayerPreference clock      -isVisible 0 }

# Keep Floorplan, Core/Die boundary, Rows, and Power Grid visible
catch { setLayerPreference node_floorplan -isVisible 1 }
catch { setLayerPreference node_power     -isVisible 1 }
catch { setLayerPreference floorplan      -isVisible 1 }
catch { setLayerPreference row            -isVisible 1 }
catch { setLayerPreference power          -isVisible 1 }
catch { setLayerPreference specialNet     -isVisible 1 }

fit
redraw
after 1000
dumpToGIF "$IMG_DIR/hinh_5_1_floorplan_power.gif"
puts "Saved: $IMG_DIR/hinh_5_1_floorplan_power.gif"

# Restore full visibility so GUI stays clean for manual inspection
catch { setLayerPreference node_cell -isVisible 1 }
catch { setLayerPreference node_net  -isVisible 1 }
catch { setLayerPreference stdCell   -isVisible 1 }
catch { setLayerPreference inst      -isVisible 1 }
catch { setLayerPreference net       -isVisible 1 }
catch { setLayerPreference clock     -isVisible 1 }
redraw

puts "=========================================================="
puts "  DONE! Screenshots saved to: $IMG_DIR"
puts "    - hinh_5_1_floorplan_power.gif"
puts "    - hinh_5_2_post_route.gif"
puts "=========================================================="
