#!/bin/bash
export XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"
while true; do
    for i in 0 1 2 3; do
        eww update pfpimg="./reina-$i.png" >/dev/null 2>&1
        sleep 0.04
    done
done
