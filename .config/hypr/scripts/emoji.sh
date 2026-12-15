#!/bin/bash
LIST="$HOME/.cache/emoji-list.txt"
if [ ! -s "$LIST" ]; then
    mkdir -p "$HOME/.cache"
    python3 - > "$LIST" <<'PYEOF'
import unicodedata
ranges = [(0x1F600,0x1F64F),(0x1F300,0x1F5FF),(0x1F680,0x1F6FF),(0x1F900,0x1F9FF),(0x1FA70,0x1FAFF),(0x2600,0x26FF),(0x2700,0x27BF)]
for a,b in ranges:
    for cp in range(a,b+1):
        ch = chr(cp)
        try:
            name = unicodedata.name(ch)
        except ValueError:
            continue
        print(f"{ch}  {name.lower()}")
PYEOF
fi
choice=$(wofi --dmenu --prompt "Emoji" --width 420 --height 480 --cache-file /dev/null < "$LIST")
[ -z "$choice" ] && exit 0
emoji=$(echo "$choice" | cut -d' ' -f1)
printf '%s' "$emoji" | wl-copy
sleep 0.3
wtype -M ctrl -k v -m ctrl
