#!/bin/bash

while ! eww ping >/dev/null 2>&1; do
    sleep 0.1
done

vol=$(pamixer --get-volume)
mute=$(pamixer --get-mute)
if [ "$mute" = true ]; then
    eww update volico=""
    vol="0";
else
    eww update volico=""
fi
eww update get_vol="$vol"


pactl subscribe | stdbuf -oL grep --line-buffered "Event 'change' on sink" | while read -r _; do
    vol=$(pamixer --get-volume)
    mute=$(pamixer --get-mute)
    if [ "$mute" = true ]; then
        eww update volico=""
        vol="0";
    else
        eww update volico=""
    fi
    eww update get_vol="$vol"
done
