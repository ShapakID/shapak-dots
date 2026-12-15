#!/bin/bash
export XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"
if eww active-windows | grep -q dockwin; then
  eww close dockwin
else
  eww open dockwin
fi
