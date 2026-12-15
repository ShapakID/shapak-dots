#!/bin/bash
# Cava di pane atas, now-playing satu baris di pane bawah.
tmux kill-session -t cava 2>/dev/null
tmux new-session -d -s cava 'cava'
tmux split-window -t cava -v -l 2 '~/.config/hypr/scripts/nowplaying.sh'
tmux set -t cava -g status off
exec tmux attach -t cava
