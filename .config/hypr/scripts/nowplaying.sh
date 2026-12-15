#!/usr/bin/env python3
# Now-playing satu baris di bawah cava.
# Truncate berdasarkan lebar tampilan (karakter CJK = 2 kolom), bukan
# jumlah karakter, biar judul panjang nggak wrap dan numpuk tiap refresh.
import shutil, subprocess, sys, time, unicodedata

def disp_width(s):
    w = 0
    for ch in s:
        if unicodedata.combining(ch):
            continue
        w += 2 if unicodedata.east_asian_width(ch) in ("W", "F") else 1
    return w

def truncate(s, maxw):
    if disp_width(s) <= maxw:
        return s
    out, w = "", 0
    for ch in s:
        cw = 0 if unicodedata.combining(ch) else (2 if unicodedata.east_asian_width(ch) in ("W", "F") else 1)
        if w + cw > maxw - 1:
            break
        out += ch
        w += cw
    return out + "\u2026"

def current_line():
    r = subprocess.run(
        ["playerctl", "metadata", "--format", "{{status}}|{{artist}}|{{title}}"],
        capture_output=True, text=True)
    info = r.stdout.strip()
    if not info:
        return "\u266a  tidak ada yang diputar"
    parts = info.split("|", 2)
    status = parts[0]
    artist = parts[1] if len(parts) > 1 else ""
    title = parts[2] if len(parts) > 2 else ""
    icon = "\u25b6" if status == "Playing" else "\u23f8"
    # YouTube sering naruh nama artis di judul juga, jangan dobel
    if artist and not title.lower().startswith(artist.lower()):
        return f"{icon}  {artist} \u2014 {title}"
    return f"{icon}  {title}"

sys.stdout.write("\033[?7l")  # matikan line wrap, overflow kepotong rapi
try:
    while True:
        cols = shutil.get_terminal_size().columns
        line = truncate(current_line(), max(10, cols - 1))
        sys.stdout.write(f"\r\033[K\033[1;35m{line}\033[0m")
        sys.stdout.flush()
        time.sleep(2)
except KeyboardInterrupt:
    pass
finally:
    sys.stdout.write("\033[?7h")
