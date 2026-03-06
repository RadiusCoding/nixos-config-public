#!/usr/bin/env bash
# Dynamic DPI scaling based on display resolution

# Get current resolution
RESOLUTION=$(xrandr | grep -oP '\d+x\d+' | head -n 1)
WIDTH=$(echo $RESOLUTION | cut -d'x' -f1)
HEIGHT=$(echo $RESOLUTION | cut -d'x' -f2)

# Set DPI based on resolution - check aspect ratio to distinguish displays
# Retina: 3024x1899 (aspect ~1.59, taller)
# Ultrawide: 3440x1440 (aspect ~2.39, wider)

if [ "$WIDTH" -ge 3400 ] && [ "$HEIGHT" -lt 1600 ]; then
    # Ultrawide (3440x1440) - use lower DPI
    DPI=120
    echo "Detected ultrawide display ($RESOLUTION) - setting DPI to $DPI"
elif [ "$WIDTH" -ge 3000 ] && [ "$HEIGHT" -ge 1800 ]; then
    # Retina display (3024x1899) - use 2x DPI
    DPI=192
    echo "Detected retina display ($RESOLUTION) - setting DPI to $DPI"
else
    # Standard display - use default DPI
    DPI=96
    echo "Detected standard display ($RESOLUTION) - setting DPI to $DPI"
fi

# Apply DPI settings
xrandr --dpi $DPI
xrdb -merge ~/.Xresources

# Update Xft.dpi in .Xresources temporarily (for current session)
echo "Xft.dpi: $DPI" | xrdb -merge

echo "DPI set to $DPI for resolution $RESOLUTION"
