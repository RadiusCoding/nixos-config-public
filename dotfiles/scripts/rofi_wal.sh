#!/usr/bin/env bash
source ~/.cache/wal/colors.sh 2>/dev/null

rofi -show drun -theme-str "
* {
    bg: ${color0:-#1a1a2e};
    fg: ${foreground:-#ffffff};
    accent: ${color4:-#e94560};
}
window {
    background-color: @bg;
    border: 2px;
    border-color: @accent;
    border-radius: 8px;
    width: 30%;
}
inputbar {
    background-color: @bg;
    text-color: @fg;
    padding: 10px;
}
listview {
    background-color: @bg;
    lines: 8;
    padding: 5px;
}
element {
    background-color: @bg;
    text-color: @fg;
    padding: 8px;
}
element selected {
    background-color: @accent;
    text-color: @fg;
}
entry {
    text-color: @fg;
}
prompt {
    text-color: @accent;
}
"
