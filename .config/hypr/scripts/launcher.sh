#!/bin/bash
# Launcher singleton: kalau sudah kebuka, panggilan berikutnya menutupnya (toggle).
if pgrep -x wofi >/dev/null; then
  pkill -x wofi
  exit 0
fi
exec wofi --show drun --allow-images --columns 4 --width 1200 --height 640 \
  --prompt "Cari aplikasi..." --insensitive --hide-scroll \
  --style "$HOME/.config/wofi/style.css" --conf "$HOME/.config/wofi/config"
