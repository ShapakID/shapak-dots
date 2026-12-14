#!/bin/bash
export XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"
if [ -z "$HYPRLAND_INSTANCE_SIGNATURE" ]; then
    HYPRLAND_INSTANCE_SIGNATURE=$(ls -td "$XDG_RUNTIME_DIR"/hypr/*/ 2>/dev/null | head -n1 | xargs -r basename)
    export HYPRLAND_INSTANCE_SIGNATURE
fi
SOCKET="$XDG_RUNTIME_DIR/hypr/$HYPRLAND_INSTANCE_SIGNATURE/.socket2.sock"

ws(){
    local workspaces=6
    local output=""
    local workspace_data current_workspace windows class
    workspace_data=$(hyprctl workspaces -j 2>/dev/null)
    current_workspace=$(hyprctl activeworkspace -j 2>/dev/null | jq -r '.id')
    output="(box :class \"ws\" :halign \"end\" :orientation \"h\" :spacing 8 :space-evenly \"false\""
    for ((i=1; i<=workspaces; i++)); do
        windows=$(echo "$workspace_data" | jq -r "[.[] | select(.id == ${i})] | .[0]?.windows // 0")
        if [[ "$current_workspace" == "$i" ]]; then
            class="visiting"
        elif [[ "$windows" -gt 0 ]]; then
            class="occupied"
        else
            class="free"
        fi
        output+=" (eventbox :onclick \"hyprctl dispatch 'hl.dsp.focus({ workspace = $i })'\" :cursor \"pointer\" :class \"$class\" (label :text \"$i\"))"
    done
    output+=")"
    eww update workspaces-output="$output" >/dev/null 2>&1
}

for _ in $(seq 1 100); do
    eww ping >/dev/null 2>&1 && break
    sleep 0.1
done
ws
stdbuf -oL socat -U - UNIX-CONNECT:"$SOCKET" | while read -r line; do
    case $line in
        "workspace>>"*|"workspacev2>>"*|"createworkspace>>"*|"destroyworkspace>>"*|"openwindow>>"*|"closewindow>>"*|"movewindow>>"*)
            ws
            ;;
    esac
done
