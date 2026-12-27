#!/usr/bin/env python3
"""Generate KEYBINDS.md from dots/.config/mango/Keybinds.conf.

Parser mirrors services/HyprlandKeybinds.qml (bind + mousebind/axisbind/
gesturebind) so the doc stays in sync with what the shell
cheatsheet/launcher see. Source of truth is Keybinds.conf.
"""
from __future__ import annotations

import os
import re
import sys
import tempfile

MOD_NAMES = {"SUPER", "CTRL", "CONTROL", "ALT", "SHIFT", "MOD1", "MOD2", "MOD3", "MOD4", "MOD5", "NONE"}
BIND_RE = re.compile(r"^bind[lsrpcn]*\s*=\s*(.*)$")
DESC_RE = re.compile(r'#"(.*?)"')
CAT_RE = re.compile(r"^([^:]+):\s*(.*)$")
MOUSE_RE = re.compile(r"^(mousebind|axisbind|gesturebind)\s*=\s*(.*)$")


def cap(s: str) -> str:
    return s[:1].upper() + s[1:].lower() if s else s


def parse_binds(lines: list[str]):
    binds = []
    groups: list[str] = []
    for raw in lines:
        line = raw.strip()
        if not line or line.startswith("#"):
            continue
        m = BIND_RE.match(line)
        if not m:
            continue
        rest = m.group(1)
        desc_m = DESC_RE.search(rest)
        desc = desc_m.group(1) if desc_m else ""
        body = rest[:desc_m.start()].strip() if desc_m else rest
        parts = body.split(",")
        if len(parts) < 3:
            continue
        # Mango format: MODS(+joined),KEY,DISPATCHER,ARGS.
        # Also accept old Hyprland comma-modifier form by consuming leading
        # modifier fields only while the NEXT field is itself a known modifier.
        mod_end = 0
        while mod_end + 1 < len(parts) and parts[mod_end + 1].strip().upper() in MOD_NAMES:
            mod_end += 1
        mods: list[str] = []
        for field in parts[:mod_end + 1]:
            for tok in field.split("+"):
                tok = tok.strip()
                if not tok:
                    continue
                tok = cap(tok)
                if tok.lower() == "none":
                    continue
                mods.append(tok)
        key = parts[mod_end + 1].strip() if mod_end + 1 < len(parts) else ""
        action = ",".join(parts[mod_end + 2:]).strip()
        if not key:
            continue
        cat_m = CAT_RE.match(desc)
        category = cat_m.group(1).strip() if cat_m else "General"
        label = cat_m.group(2).strip() if cat_m else (desc or action)
        binds.append({
            "mods": mods,
            "key": key,
            "action": action,
            "category": category,
            "label": label,
        })
        if cat_m and category not in groups:
            groups.append(category)
    if any(b["category"] == "General" for b in binds) and "General" not in groups:
        groups.append("General")
    return binds, groups


def parse_extra(lines: list[str]):
    """Parse mousebind/axisbind/gesturebind lines into table entries.

    Same field logic as parse_binds/QML: MODS(+joined),KEY,DISPATCHER[,ARGS]
    (gesturebind: MODS,DIRECTION,FINGERS,DISPATCHER[,ARGS]).
    """
    out = []
    for raw in lines:
        line = raw.strip()
        if not line or line.startswith("#"):
            continue
        m = MOUSE_RE.match(line)
        if not m:
            continue
        kind, rest = m.group(1), m.group(2)
        desc_m = DESC_RE.search(rest)
        desc = desc_m.group(1) if desc_m else ""
        body = rest[:desc_m.start()].strip() if desc_m else rest
        parts = body.split(",")
        if len(parts) < 3:
            continue
        mods = []
        for tok in parts[0].split("+"):
            tok = tok.strip()
            if tok and tok.lower() != "none":
                mods.append(cap(tok))
        key = parts[1].strip()
        action = ",".join(parts[2:]).strip()
        if not key:
            continue
        cat_m = CAT_RE.match(desc)
        label = cat_m.group(2).strip() if cat_m else (desc or action)
        out.append({"kind": kind, "mods": mods, "key": key, "action": action, "label": label})
    return out


def fmt_bind(mods: list[str], key: str) -> str:
    return " + ".join([*mods, key]) if mods else key


def esc(s: str) -> str:
    return s.replace("|", "\\|").replace("`", "\\`").replace("\n", " ").replace("\r", " ")


def fmt_action(action: str) -> str:
    return f"`{esc(action)}`"


def render(conf_rel: str, conf_abs: str) -> str:
    with open(conf_abs, encoding="utf-8") as f:
        lines = f.read().splitlines()
    binds, groups = parse_binds(lines)
    extras = parse_extra(lines)

    out: list[str] = []
    out.append("# Keybinds (mango)")
    out.append("")
    out.append(
        f"Generated from `{conf_rel}` with the same parser shape as the shell cheatsheet (`services/HyprlandKeybinds.qml`)."
    )
    out.append(
        "Regenerate with `python3 scripts/generate_keybinds_md.py`. Live/config source of truth remains `Keybinds.conf` itself."
    )
    out.append("")

    for cat in groups:
        cat_binds = [b for b in binds if b["category"] == cat]
        if not cat_binds:
            continue
        out.append(f"## {cat}")
        out.append("")
        out.append("| Bind | Action | Command/dispatcher |")
        out.append("|---|---|---|")
        for b in cat_binds:
            out.append(f"| `{esc(fmt_bind(b['mods'], b['key']))}` | {esc(b['label'])} | {fmt_action(b['action'])} |")
        out.append("")

    if extras:
        out.append("## Mouse / axis / gestures")
        out.append("")
        out.append("| Bind | Action | Command/dispatcher |")
        out.append("|---|---|---|")
        for b in extras:
            out.append(f"| `{esc(fmt_bind(b['mods'], b['key']))}` | {esc(b['label'])} | {fmt_action(b['action'])} |")
        out.append("")

    return "\n".join(out) + "\n"


def atomic_write(path: str, content: str) -> None:
    d = os.path.dirname(path) or "."
    fd, tmp = tempfile.mkstemp(prefix=".tmp-", dir=d)
    try:
        with os.fdopen(fd, "w", encoding="utf-8") as f:
            f.write(content)
        os.replace(tmp, path)
    except BaseException:
        try:
            os.remove(tmp)
        except OSError:
            pass
        raise


def main() -> int:
    args = sys.argv[1:]
    if len(args) > 1 or (len(args) == 1 and args[0] != "--check"):
        print("usage: generate_keybinds_md.py [--check]", file=sys.stderr)
        return 2
    check = len(args) == 1

    repo = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    conf_rel = "dots/.config/mango/Keybinds.conf"
    conf_abs = os.path.join(repo, conf_rel)
    md_abs = os.path.join(repo, "KEYBINDS.md")
    if not os.path.exists(conf_abs):
        print(f"missing {conf_abs}", file=sys.stderr)
        return 1
    content = render(conf_rel, conf_abs)
    if check:
        if os.path.exists(md_abs):
            with open(md_abs, encoding="utf-8") as f:
                existing = f.read()
        else:
            existing = ""
        if existing != content:
            print("KEYBINDS.md is out of date; run: python3 scripts/generate_keybinds_md.py", file=sys.stderr)
            return 1
        print("KEYBINDS.md is up to date")
        return 0
    atomic_write(md_abs, content)
    with open(conf_abs, encoding="utf-8") as f:
        conf_lines = f.read().splitlines()
    binds, _ = parse_binds(conf_lines)
    extras = parse_extra(conf_lines)
    print(f"wrote {md_abs} ({len(binds)} binds, {len(extras)} mouse/axis/gesture entries)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
