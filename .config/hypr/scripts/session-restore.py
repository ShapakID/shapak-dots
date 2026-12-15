#!/usr/bin/env python3
import json, os, subprocess, time, pathlib

STATE = pathlib.Path.home() / ".local/share/hypr-session.json"
CMDS = {
    "brave-browser": ["brave-browser", "--restore-last-session"],
    "chromium": ["chromium", "--restore-last-session"],
    "kitty": ["kitty"],
    "cava-win": ["kitty", "--class", "cava-win", "-e",
                 str(pathlib.Path.home() / ".config/hypr/scripts/cava-tmux.sh")],
}

env = dict(os.environ)
env.setdefault("XDG_RUNTIME_DIR", f"/run/user/{os.getuid()}")
hypr = pathlib.Path(env["XDG_RUNTIME_DIR"]) / "hypr"
if "HYPRLAND_INSTANCE_SIGNATURE" not in env and hypr.exists():
    dirs = [d.name for d in hypr.iterdir() if d.is_dir()]
    if dirs:
        env["HYPRLAND_INSTANCE_SIGNATURE"] = dirs[0]

def clients():
    out = subprocess.run(["hyprctl", "clients", "-j"], capture_output=True, text=True, env=env)
    try:
        return json.loads(out.stdout or "[]")
    except Exception:
        return []

def move(address, workspace):
    subprocess.run(["hyprctl", "dispatch",
                    f'hl.dsp.window.move({{ workspace = {workspace}, window = "address:{address}" }})'],
                   capture_output=True, env=env)

def dispatch(lua):
    subprocess.run(["hyprctl", "dispatch", lua], capture_output=True, env=env)

def apply_floating(address, entry):
    # State lama nggak punya field floating: jangan utak-atik.
    if "floating" not in entry:
        return
    if not entry["floating"]:
        dispatch(f'hl.dsp.window.float({{ action = "unset", window = "address:{address}" }})')
        return
    dispatch(f'hl.dsp.window.float({{ action = "set", window = "address:{address}" }})')
    size = entry.get("size")
    if size and len(size) == 2:
        dispatch(f'hl.dsp.window.resize({{ x = {int(size[0])}, y = {int(size[1])}, window = "address:{address}" }})')
    at = entry.get("at")
    if at and len(at) == 2:
        dispatch(f'hl.dsp.window.move({{ x = {int(at[0])}, y = {int(at[1])}, window = "address:{address}" }})')

if not STATE.exists():
    raise SystemExit
try:
    entries = json.loads(STATE.read_text())
except Exception:
    raise SystemExit

time.sleep(3)
seen_browsers = set()
for e in entries:
    cls, ws = e.get("class"), e.get("workspace", 1)
    if cls not in CMDS:
        continue
    if cls in ("brave-browser", "chromium"):
        if cls in seen_browsers:
            continue
        seen_browsers.add(cls)
    before = {c["address"] for c in clients()}
    subprocess.Popen(CMDS[cls], env=env, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    for _ in range(40):
        time.sleep(0.5)
        new = [c for c in clients() if c["address"] not in before and c["class"] == cls]
        if new:
            move(new[0]["address"], ws)
            time.sleep(0.3)
            apply_floating(new[0]["address"], e)
            break
