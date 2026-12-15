#!/usr/bin/env python3
import json, os, subprocess, time, pathlib

STATE = pathlib.Path.home() / ".local/share/hypr-session.json"
SKIP = {"dash-clock", "dash-matrix", "dash-art", "dash-fetch"}

def clients():
    env = dict(os.environ)
    env.setdefault("XDG_RUNTIME_DIR", f"/run/user/{os.getuid()}")
    hypr = pathlib.Path(env["XDG_RUNTIME_DIR"]) / "hypr"
    if "HYPRLAND_INSTANCE_SIGNATURE" not in env and hypr.exists():
        dirs = [d.name for d in hypr.iterdir() if d.is_dir()]
        if dirs:
            env["HYPRLAND_INSTANCE_SIGNATURE"] = dirs[0]
    out = subprocess.run(["hyprctl", "clients", "-j"], capture_output=True, text=True, env=env)
    return json.loads(out.stdout or "[]")

while True:
    try:
        data = [
            {
                "class": c["class"],
                "workspace": c["workspace"]["id"],
                "title": c.get("title", ""),
                "floating": bool(c.get("floating")),
                "at": c.get("at"),
                "size": c.get("size"),
            }
            for c in clients()
            if c["class"] not in SKIP and c["workspace"]["id"] > 0
        ]
        STATE.parent.mkdir(parents=True, exist_ok=True)
        tmp = STATE.with_suffix(".tmp")
        tmp.write_text(json.dumps(data))
        tmp.replace(STATE)
    except Exception:
        pass
    time.sleep(10)
