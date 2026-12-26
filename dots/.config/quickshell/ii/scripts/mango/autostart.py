#!/usr/bin/env python3
"""Launch Config.options.hyprland.autostartApps on MangoWM via mmsg."""
import json
import os
import subprocess
import sys
import time

LOCK_FILE = "/tmp/qs-autostart.lock"
CONFIG_FILE = os.path.join(os.environ["HOME"], ".config", "illogical-impulse", "config.json")
force = "--force" in sys.argv


def dispatch(func, params=""):
    expr = func if not params else f"{func},{params}"
    subprocess.run(["mmsg", "dispatch", expr], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)


def active_workspace():
    try:
        result = subprocess.run(["mmsg", "get", "all-monitors"], capture_output=True, text=True, timeout=5)
        data = json.loads(result.stdout)
        for mon in data.get("monitors", []):
            if mon.get("active"):
                tags = mon.get("active_tags") or []
                if not tags:
                    return None
                tag = int(tags[0])
                # TAG0/0 means "all tags" view; plain 0 would select TAG0 special workspace.
                return "00" if tag == 0 else tag
    except Exception:
        return None
    return None


if not force:
    if os.path.exists(LOCK_FILE):
        sys.exit(0)
    open(LOCK_FILE, "w").close()

with open(CONFIG_FILE) as handle:
    data = json.load(handle)

autostart = data.get("hyprland", {}).get("autostartApps", {})
if not autostart.get("enable", False):
    sys.exit(0)

original = active_workspace()

for app in autostart.get("apps", []):
    command = str(app.get("cmd", "")).strip()
    workspace = int(app.get("workspace", 1) or 1)
    delay = float(app.get("delay", 0) or 0)
    if not command:
        continue
    if original is not None:
        dispatch("view", f"{workspace},0")
    dispatch("spawn", os.path.expanduser(command))
    time.sleep(max(delay, 0.4))

if original is not None:
    dispatch("view", f"{original},0")
