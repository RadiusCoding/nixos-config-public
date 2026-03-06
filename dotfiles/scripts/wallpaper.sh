#!/usr/bin/env bash

WALLPAPER_DIR="$HOME/wallpapers"
POLYBAR_COLORS="$HOME/.cache/wal/polybar_colors.ini"

# Bootstrap: ensure polybar_colors.ini exists with defaults before first wal run
ensure_defaults() {
    mkdir -p "$HOME/.cache/wal"
    if [ ! -f "$POLYBAR_COLORS" ]; then
        cat > "$POLYBAR_COLORS" <<'EOF'
[colors]
background = #1a1a2e
foreground = #ffffff
accent = #e94560
EOF
    fi
}

ensure_defaults

# Wait for display resolution to stabilize (for UTM/VM environments)
# This ensures wallpaper is applied after resolution changes
wait_for_display() {
    local prev_res=""
    local stable_count=0
    local max_wait=10  # Maximum 10 seconds
    local count=0

    while [ $count -lt $max_wait ]; do
        current_res=$(xrandr | grep -oP '\d+x\d+' | head -n 1)

        if [ "$current_res" = "$prev_res" ]; then
            stable_count=$((stable_count + 1))
            # If resolution hasn't changed for 2 consecutive checks, it's stable
            if [ $stable_count -ge 2 ]; then
                echo "Display resolution stabilized at $current_res"
                return 0
            fi
        else
            stable_count=0
        fi

        prev_res="$current_res"
        sleep 1
        count=$((count + 1))
    done

    echo "Display ready (max wait reached)"
}

wait_for_display

# Pick a random wallpaper (follow symlinks with -L)
WALLPAPER=$(find -L "$WALLPAPER_DIR" -type f \( -name '*.jpg' -o -name '*.jpeg' -o -name '*.png' -o -name '*.webp' \) | shuf -n 1)

if [ -z "$WALLPAPER" ]; then
    echo "No wallpapers found in $WALLPAPER_DIR"
    exit 1
fi

# Set wallpaper with feh
feh --bg-fill "$WALLPAPER"

# Extract colors with pywal (suppress terminal sequences)
wal -i "$WALLPAPER" -n -q

# Source the generated colors
source "$HOME/.cache/wal/colors.sh"

# Calculate luminance of background to pick readable foreground
hex_to_luminance() {
    hex="${1#\#}"
    r=$(printf '%d' "0x${hex:0:2}")
    g=$(printf '%d' "0x${hex:2:2}")
    b=$(printf '%d' "0x${hex:4:2}")
    # Relative luminance (perceived brightness)
    echo "scale=4; (0.299 * $r + 0.587 * $g + 0.114 * $b) / 255" | bc
}

bg="${color0}"
lum=$(hex_to_luminance "$bg")

# Pick white or black text based on background brightness
if (( $(echo "$lum > 0.5" | bc -l) )); then
    fg="#000000"
else
    fg="#ffffff"
fi

# Write polybar colors file
cat > "$POLYBAR_COLORS" <<EOF
[colors]
background = ${color0}
foreground = ${fg}
accent = ${color4}
EOF

# Load X resources so applications can pick up colors
xrdb -merge ~/.cache/wal/colors.Xresources 2>/dev/null

# Restart polybar (signal existing instance, don't spawn new ones)
polybar-msg cmd restart 2>/dev/null

# Reload tmux to apply new colors to all running sessions
tmux source-file ~/.tmux.conf 2>/dev/null || true
