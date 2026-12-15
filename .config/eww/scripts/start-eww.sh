#!/bin/bash
export XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"
# SSH/manual restart nggak bawa env sesi grafis; tanpa ini eww gagal init GTK
export WAYLAND_DISPLAY="${WAYLAND_DISPLAY:-wayland-1}"
export DISPLAY="${DISPLAY:-:0}"
eww daemon
for i in $(seq 1 50); do eww ping >/dev/null 2>&1 && break; sleep 0.2; done
eww open bar_widget
eww open dockwin
