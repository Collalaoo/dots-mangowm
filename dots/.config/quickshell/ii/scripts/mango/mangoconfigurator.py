#!/usr/bin/env python3
"""Flat key=value editor for MangoWM config files (no shell involved).

Usage:
  mangoconfigurator.py --file F [--set KEY VALUE]... [--reset KEY]...
  mangoconfigurator.py --dump FILE [FILE...]     # later files win, JSON out
  mangoconfigurator.py --get KEY FILE [FILE...]
"""
import argparse
import json
import os
import re
import sys
import tempfile
import fcntl
from contextlib import contextmanager

KEY_RE = re.compile(r"^[A-Za-z0-9_]+$")


def valid_key(k):
    return bool(KEY_RE.match(k or ""))


def valid_value(v):
    return v is None or ("\n" not in str(v) and "\r" not in str(v))


def read_lines(path):
    try:
        with open(path, "r", encoding="utf-8", errors="replace") as f:
            return f.read().splitlines()
    except FileNotFoundError:
        return []


def write_lines(path, lines):
    d = os.path.dirname(os.path.abspath(path))
    os.makedirs(d, exist_ok=True)
    fd, tmp = tempfile.mkstemp(dir=d, prefix=".mango-", suffix=".tmp")
    try:
        with os.fdopen(fd, "w", encoding="utf-8") as f:
            f.write("\n".join(lines))
            if lines:
                f.write("\n")
        os.replace(tmp, path)
    except BaseException:
        try:
            os.unlink(tmp)
        except OSError:
            pass
        raise


def parse_into(path, out):
    for line in read_lines(path):
        s = line.strip()
        if not s or s.startswith("#") or "=" not in s:
            continue
        k, v = s.split("=", 1)
        k = k.strip()
        if valid_key(k):
            out[k] = v.strip()


@contextmanager
def _file_lock(path):
    """Exclusive flock around read-modify-write (concurrent writers would
    otherwise lose whole-file updates; last writer no longer silently wins)."""
    lock_path = path + ".lock"
    fd = open(lock_path, "a+")
    try:
        fcntl.flock(fd.fileno(), fcntl.LOCK_EX)
        yield
    finally:
        try:
            fcntl.flock(fd.fileno(), fcntl.LOCK_UN)
        except OSError:
            pass
        fd.close()


def apply_to_file(path, sets, resets):
    with _file_lock(path):
        _apply_to_file_unlocked(path, sets, resets)


def _apply_to_file_unlocked(path, sets, resets):
    lines = read_lines(path)
    reset_set = set(resets)
    kept = []
    for line in lines:
        s = line.strip()
        if "=" in s and not s.startswith("#"):
            k = s.split("=", 1)[0].strip()
            if k in reset_set or k in sets:
                continue
        kept.append(line)
    for k in resets:
        pass  # already removed
    for k, v in sets.items():
        kept.append(f"{k}={v}")
    write_lines(path, kept)


def apply_monitor(path, name, spec):
    with _file_lock(path):
        _apply_monitor_unlocked(path, name, spec)


def _apply_monitor_unlocked(path, name, spec):
    """Replace the monitor_rule line for `name` (or append one)."""
    line = f"monitor_rule=name:^{name}$,{spec}"
    lines = read_lines(path)
    out = []
    replaced = False
    pat = re.compile(r"^monitor_rule=name:\^?" + re.escape(name) + r"\$?,")
    for old in lines:
        if not replaced and pat.match(old.strip()):
            out.append(line)
            replaced = True
        else:
            out.append(old)
    if not replaced:
        out.append(line)
    write_lines(path, out)


def main():
    p = argparse.ArgumentParser()
    p.add_argument("--file", action="append", default=[])
    p.add_argument("--set", nargs=2, action="append", default=[], metavar=("KEY", "VALUE"))
    p.add_argument("--reset", action="append", default=[])
    p.add_argument("--set-monitor", nargs=2, metavar=("NAME", "SPEC"))
    p.add_argument("paths", nargs="*", help="positional files for --dump/--get")
    p.add_argument("--dump", action="store_true")
    p.add_argument("--get", metavar="KEY")
    p.add_argument("--anim-preset")
    p.add_argument("--anim-file")
    args, _ = p.parse_known_args()
    files = [os.path.expanduser(f) for f in (args.file + args.paths)]

    if args.set_monitor:
        name, spec = args.set_monitor
        if not files:
            print("no --file given", file=sys.stderr)
            return 2
        if "\n" in name or "\n" in spec or "," in name:
            print("invalid monitor spec", file=sys.stderr)
            return 2
        apply_monitor(files[0], name, spec)
        return 0

    if args.anim_preset and args.anim_file:
        presets = {
            "fast": {"animation_duration_move": "300", "animation_duration_open": "250",
                     "animation_duration_close": "400", "animation_duration_tag": "200",
                     },
            "normal": {"animation_duration_move": "500", "animation_duration_open": "400",
                       "animation_duration_close": "800", "animation_duration_tag": "350",
                       },
            "niri": {"animation_duration_move": "450", "animation_duration_open": "350",
                     "animation_duration_close": "600", "animation_duration_tag": "300",
                     },
        }
        preset = presets.get(args.anim_preset, presets["normal"])
        apply_to_file(os.path.expanduser(args.anim_file), preset, [])
        return 0

    if args.dump:
        out = {}
        for f in files:
            parse_into(f, out)
        print(json.dumps(out))
        return 0

    if args.get:
        out = {}
        for f in files:
            parse_into(f, out)
        if args.get in out:
            print(out[args.get])
        return 0

    if not files:
        print("no --file given", file=sys.stderr)
        return 2
    sets = {}
    for k, v in args.set:
        if not valid_key(k) or not valid_value(v):
            print(f"invalid pair {k!r}", file=sys.stderr)
            return 2
        sets[k] = v
    resets = [k for k in args.reset if valid_key(k)]
    apply_to_file(files[0], sets, resets)
    return 0


if __name__ == "__main__":
    sys.exit(main())
