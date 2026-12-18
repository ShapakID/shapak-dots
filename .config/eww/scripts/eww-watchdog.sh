#!/bin/bash
# Watchdog EWW: daemon zombie = bar kelihatan tapi nggak ngerespons.
# Cek tiap 30 detik; 2x gagal ping berturut-turut -> restart bersih.
export XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"
export WAYLAND_DISPLAY="${WAYLAND_DISPLAY:-wayland-1}"
export DISPLAY="${DISPLAY:-:0}"
LOG="$HOME/.cache/eww-watchdog.log"

# Singleton: satu watchdog aja walau autostart jalan dobel
exec 9>"$XDG_RUNTIME_DIR/eww-watchdog.lock"
flock -n 9 || exit 0

log() { echo "$(date '+%F %T') $*" >> "$LOG"; }
log "watchdog start pid=$$"

fails=0
while true; do
    sleep 30
    if [ "$(timeout 5 eww ping 2>/dev/null)" = "pong" ]; then
        fails=0
        # Daemon hidup tapi bar hilang: buka lagi bar-nya aja.
        # Dock nggak disentuh, siapa tahu memang lagi di-hide pakai Super+D.
        if ! timeout 5 eww active-windows 2>/dev/null | grep -q bar_widget; then
            log "bar_widget hilang, buka ulang"
            timeout 10 eww open bar_widget >/dev/null 2>&1
        fi
        continue
    fi
    fails=$((fails + 1))
    log "ping gagal ($fails/2)"
    if [ "$fails" -ge 2 ]; then
        log "daemon zombie, restart EWW"
        pkill -9 -x eww 2>/dev/null
        sleep 1
        "$HOME/.config/eww/scripts/start-eww.sh" >> "$LOG" 2>&1
        sleep 2
        "$HOME/.config/hypr/scripts/set-eww-vars.sh" >/dev/null 2>&1
        log "restart selesai, active: $(timeout 5 eww active-windows 2>/dev/null | tr '\n' ' ')"
        fails=0
    fi
done
