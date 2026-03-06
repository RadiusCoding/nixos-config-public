#!/usr/bin/env bash
# Toggle i3 scratchpad terminal. Respawns if killed.
# Usage: scratchpad.sh COMMAND [ARGS...]

if i3-msg '[instance="scratchpad"] scratchpad show' 2>/dev/null | grep -q '"success":true'; then
    # Window exists, just toggle it (for_window rule handles positioning)
    :
else
    # No scratchpad window exists — spawn one on workspace 10 (via for_window rule)
    "$@" &
    sleep 0.4
    # Move from workspace 10 to scratchpad, position, then show
    i3-msg '[instance="scratchpad"] move scratchpad' 2>/dev/null
    sleep 0.1
    i3-msg '[instance="scratchpad"] scratchpad show' 2>/dev/null
    i3-msg '[instance="scratchpad"] move position center, move up 300 px' 2>/dev/null
fi
