#!/usr/bin/env python3
"""Launch Config.options.hyprland.autostartApps on MangoWM via mmsg.

Per app, native `spawn_on_empty,<cmd>,<tagmask>` (which itself views the
tag and spawn_shells only if that tag is empty on the focused monitor) -
no view-switch/sleep loop in Python. The config `delay` field is now a
no-op (kept for format compatibility). The original tag is restored in
finally. Parse+validate happens BEFORE taking the lock; the flock is
held for the run and released in finally.
"""
import fcntl
import json
import os
import subprocess
import sys

LOCK_FILE = "/tmp/qs-autostart.lock"
HOME = os.environ.get("HOME") or os.path.expanduser("~")
CONFIG_FILE = os.path.join(HOME, ".config", "illogical-impulse", "config.json")
force = "--force" in sys.argv


def log(*args):
    print("[autostart]", *args, file=sys.stderr)


def dispatch(func, params=""):
    expr = func if not params else f"{func},{params}"
    try:
        r = subprocess.run(["mmsg", "dispatch", expr], capture_output=True, text=True, timeout=10)
    except Exception as e:
        log(f"dispatch {expr!r} failed: {e}")
        return
    out = (r.stdout or "") + (r.stderr or "")
    if r.returncode != 0 or '"error"' in out:
        log(f"dispatch {expr!r} error (rc={r.returncode}): {out.strip()}")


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
                return None if tag == 0 else tag  # 0 = overview/all-tags, nothing to restore
    except Exception as e:
        log(f"active_workspace failed: {e}")
        return None
    return None


def load_apps():
    """Parse+validate config. Returns (enabled, [(cmd, workspace), ...])."""
    with open(CONFIG_FILE) as handle:
        data = json.load(handle)
    autostart = data.get("hyprland", {}).get("autostartApps", {})
    if not isinstance(autostart, dict):
        log("autostartApps is not an object, skipping")
        return False, []
    if not autostart.get("enable", False):
        return False, []
    apps = []
    for app in autostart.get("apps", []) or []:
        try:
            if not isinstance(app, dict):
                log(f"skipping non-object app entry: {app!r}")
                continue
            command = str(app.get("cmd", "")).strip()
            workspace = int(app.get("workspace", 1) or 1)
            # delay intentionally ignored: spawn_on_empty needs no settling sleep.
            float(app.get("delay", 0) or 0)  # validate only, value unused
        except (TypeError, ValueError) as e:
            log(f"skipping invalid app entry {app!r}: {e}")
            continue
        if not command:
            continue
        if "," in command:
            log(f"warning: cmd contains ',' - spawn_on_empty arg parsing may truncate it: {command!r}")
        apps.append((os.path.expanduser(command), workspace))
    return True, apps


def main():
    try:
        enabled, apps = load_apps()
    except Exception as e:
        log(f"config parse failed ({CONFIG_FILE}): {e}")
        return 1
    if not enabled:
        return 0

    lock_fd = None
    original = None
    try:
        if not force:
            try:
                lock_fd = open(LOCK_FILE, "a+")
            except OSError as e:
                log(f"cannot open lock file {LOCK_FILE}: {e}")
                return 1
            try:
                fcntl.flock(lock_fd.fileno(), fcntl.LOCK_EX | fcntl.LOCK_NB)
            except OSError:
                return 0  # another autostart run holds the lock

        original = active_workspace()
        for command, workspace in apps:
            try:
                dispatch("spawn_on_empty", f"{command},{workspace}")
            except Exception as e:
                log(f"spawn_on_empty failed for {command!r}: {e}")
        return 0
    finally:
        if original is not None:
            try:
                dispatch("view", f"{original},0")
            except Exception as e:
                log(f"restore view failed: {e}")
        if lock_fd is not None:
            try:
                fcntl.flock(lock_fd.fileno(), fcntl.LOCK_UN)
            except OSError:
                pass
            lock_fd.close()  # releases flock; lock file itself may remain


if __name__ == "__main__":
    sys.exit(main())
