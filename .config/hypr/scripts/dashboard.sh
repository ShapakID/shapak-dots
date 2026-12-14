#!/bin/bash
export XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"
if [ -z "$HYPRLAND_INSTANCE_SIGNATURE" ]; then
    HYPRLAND_INSTANCE_SIGNATURE=$(ls -td "$XDG_RUNTIME_DIR"/hypr/*/ 2>/dev/null | head -n1 | xargs -r basename)
    export HYPRLAND_INSTANCE_SIGNATURE
fi
clients=$(hyprctl clients -j 2>/dev/null)
launch() {
    local class="$1"; shift
    echo "$clients" | grep -q "\"class\": \"$class\"" && return
    kitty -o font_size=10 --class "$class" -e bash -c "$1" >/dev/null 2>&1 &
    sleep 0.4
}
launch dash-fetch 'fastfetch; sleep infinity'
launch dash-clock 'tty-clock -c -C 2'
launch dash-matrix 'cmatrix -b -C green'
launch dash-art 'chafa -f symbols --animate on --symbols braille --size 64x32 --fg white --bg black ~/.config/eww/reina.gif; sleep infinity'
