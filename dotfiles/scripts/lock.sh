#!/bin/sh

# i3lock-color themed with pywal colors

. "$HOME/.cache/wal/colors.sh"

# Strip '#' from hex colors for i3lock
bg="${background#\#}"
fg="${foreground#\#}"
c0="${color0#\#}"
c1="${color1#\#}"
c2="${color2#\#}"
c4="${color4#\#}"
c5="${color5#\#}"
c6="${color6#\#}"
c8="${color8#\#}"

alpha='dd'

xset dpms 5 5 5 &

i3lock --nofork \
  --insidever-color="${c0}${alpha}"  --insidewrong-color="${c0}${alpha}"  --inside-color="${c0}${alpha}" \
  --ringver-color="${c2}${alpha}"    --ringwrong-color="${c1}${alpha}"    --ring-color="${c8}${alpha}" \
  --keyhl-color="${c5}${alpha}"      --bshl-color="${c4}${alpha}"         --separator-color="${c0}${alpha}" \
  --verif-color="${fg}ff"            --wrong-color="${c1}ff"              --modif-color="${c1}ff" \
  --layout-color="${fg}ff"           --date-color="${c6}ff"               --time-color="${fg}ff" \
  --line-uses-ring --clock --indicator --blur 5 \
  --time-str="%H:%M:%S" --date-str="%A %e %B %Y" \
  --verif-text="Checking..." --wrong-text="Wrong pswd" --noinput="No Input" \
  --radius=120 --ring-width=10 \
  --pass-media-keys --pass-volume-keys

xset dpms 0 0 0
