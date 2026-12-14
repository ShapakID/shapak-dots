#!/bin/bash
while true; do
    info=$(playerctl metadata --format '{{status}}|{{artist}}|{{title}}' 2>/dev/null)
    if [ -z "$info" ]; then
        line="♪  tidak ada yang diputar"
    else
        status=$(echo "$info" | cut -d'|' -f1)
        artist=$(echo "$info" | cut -d'|' -f2)
        title=$(echo "$info" | cut -d'|' -f3-)
        if [ "$status" = "Playing" ]; then icon="▶"; else icon="⏸"; fi
        if [ -n "$artist" ]; then line="$icon  $artist — $title"; else line="$icon  $title"; fi
    fi
    printf '\r\033[K\033[1;35m%s\033[0m' "$line"
    sleep 2
done
