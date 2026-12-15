#!/bin/bash
# focus-or-launch <class> <command...>
cls="$1"; shift
export XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"
export HYPRLAND_INSTANCE_SIGNATURE=$(ls $XDG_RUNTIME_DIR/hypr | head -1)
addr=$(hyprctl clients -j | python3 -c "import sys,json; cs=[c for c in json.load(sys.stdin) if c['class']=='$cls']; print(cs[0]['address'] if cs else '')")
if [ -n "$addr" ]; then
  hyprctl dispatch "hl.dsp.focus({ window = \"address:$addr\" })"
else
  nohup "$@" >/dev/null 2>&1 &
fi
