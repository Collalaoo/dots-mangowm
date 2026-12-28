#!/usr/bin/env python3
"""Check-only drift check: mango option keys vs settings catalog keys.

Compares the global option keys mango actually parses with the keys in
the generated settings catalogs (catalog.rs / catalog.ts). This script
never writes any catalog file.

Generation from option_defs.c is impossible: labels and descriptions are
not in option_defs.c (they live in the upstream schema the catalogs are
generated from), so this is a check-only deliverable, not a generator.

Mango key extraction: only the top-level if/else chain of parse_option()
in option_defs.c defines global keys (branches indented by one tab).
Nested rule sub-parsers (window_rule, device_rule, ...) reuse a local
variable also called `key` for their sub-keys (app_id, accel_profile,
...); those are not global options and are excluded. Keys generated via
is_title_message_bar_decorate_key(key, "<suffix>") expand to
title_message_bar_decorate_<suffix>.

Catalog key extraction matches both spellings: `key: "..."` (Rust) and
`"key": "..."` (TypeScript/JSON-style).

Defaults spot-check (warning only, never affects the exit code): for
numeric entries in extra_globals.json, look for `config.<field> =
<number>` in the set_value_default() region of option_defs.c, falling
back to a CLAMP pair for the same field. The workspace-overview duration
keys alias to wsov fields in C (see FIELD_ALIASES).

Exit codes: 0 = key sets match (or SKIP when the mango source is
absent), 1 = mismatch.
"""

from __future__ import annotations

import json
import os
import re
import sys
from pathlib import Path

# Config key -> C field name, when they differ.
FIELD_ALIASES = {
    "animation_duration_workspace_overview_open": "animation_duration_wsov_open",
    "animation_duration_workspace_overview_close": "animation_duration_wsov_close",
    "animation_duration_workspace_overview_move": "animation_duration_wsov_move",
}

TOP_LEVEL_RE = re.compile(r'^\t(?:if|\} else if) \(strcmp\(key,\s*"([^"]+)"\)')
# window_rule_once is dispatched via a second, continuation-line strcmp.
CONT_RE = re.compile(r'^\t\s+strcmp\(key,\s*"([^"]+)"\)')
# strncmp-based directive dispatch (env, exec, mousebind, ...) at top level.
STR_TOP_RE = re.compile(r'^\t(?:if|\} else if) \(strncmp\(key,\s*"([^"]+)"')
PREFIX_RE = re.compile(r'is_title_message_bar_decorate_key\(key,\s*"([^"]+)"\)')
CATALOG_KEY_RE = re.compile(r'"?key"?\s*:\s*"([^"]+)"')

# Top-level parse_option dispatch keys that are parsing directives, not
# scalar options: they configure how other options are parsed/applied.
DIRECTIVE_KEYS = frozenset({
    "var", "key_mode", "window_rule", "window_rule_once", "device_rule",
    "layer_rule", "monitor_rule", "tag_rule",
    "env", "exec", "exec_once", "mousebind", "axisbind", "switchbind",
    "gesturebind", "source", "source_optional",
})


def repo_root() -> Path:
    # tools/mango-settings/scripts/<this file> -> repo root is 3 levels up
    # from the scripts directory: scripts -> mango-settings -> tools -> root.
    return Path(__file__).resolve().parent.parent.parent.parent


def mango_keys(text: str) -> set[str]:
    keys = set()
    for line in text.splitlines():
        m = TOP_LEVEL_RE.match(line)
        if not m:
            m = CONT_RE.match(line)
        if not m:
            m = STR_TOP_RE.match(line)
        if m:
            keys.add(m.group(1))
    # Dispatch directives are not scalar options; compare scalar keys only.
    keys -= DIRECTIVE_KEYS
    for suffix in PREFIX_RE.findall(text):
        keys.add(f"title_message_bar_decorate_{suffix}")
    return keys


def catalog_keys(path: Path) -> set[str]:
    return set(CATALOG_KEY_RE.findall(path.read_text(encoding="utf-8")))


def spot_check_defaults(root: Path, mango_text: str) -> None:
    """Warn (only) when a numeric extra_globals default is not found."""
    extra_path = root / "tools" / "mango-settings" / "extra_globals.json"
    if not extra_path.exists():
        print(f"WARNING: spot-check skipped, missing {extra_path}")
        return
    try:
        entries = json.loads(extra_path.read_text(encoding="utf-8"))
    except (OSError, ValueError) as e:
        print(f"WARNING: spot-check skipped, cannot read {extra_path}: {e}")
        return

    start = mango_text.find("void set_value_default()")
    if start >= 0:
        end = mango_text.find("\nvoid override_config", start)
        region = mango_text[start:end] if end >= 0 else mango_text[start:]
    else:
        region = mango_text

    for entry in entries:
        if entry.get("type") not in ("int", "float", "bool"):
            continue
        key = entry.get("key", "")
        field = FIELD_ALIASES.get(key, key)
        m = re.search(
            rf"config\.{re.escape(field)}\s*=\s*(-?\d+(?:\.\d+)?)f?\s*;",
            region,
        )
        if m:
            want = entry.get("default")
            got = float(m.group(1))
            if isinstance(want, (int, float)) and float(want) != got:
                print(
                    f"WARNING: {key}: extra_globals default {want!r} != "
                    f"set_value_default {m.group(0).strip()}"
                )
            continue
        if re.search(rf"CLAMP_(?:INT|FLOAT)\(\s*config\.{re.escape(field)}\s*,", mango_text):
            continue
        print(
            f"WARNING: {key}: no config.{field} = <number> in "
            f"set_value_default and no CLAMP pair found"
        )


def report_diff(label: str, only_left: set[str], only_right: set[str],
                left_name: str, right_name: str) -> bool:
    """Print sorted diffs for one pair; return True if there was a mismatch."""
    mismatch = bool(only_left or only_right)
    if only_left:
        print(f"{label}: in {left_name} only ({len(only_left)}):")
        for k in sorted(only_left):
            print(f"  {k}")
    if only_right:
        print(f"{label}: in {right_name} only ({len(only_right)}):")
        for k in sorted(only_right):
            print(f"  {k}")
    return mismatch


def main() -> int:
    root = repo_root()
    override = os.environ.get("MANGO_OPTION_DEFS")
    if override:
        mango_path = Path(override)
    else:
        mango_path = root.parent / "mango" / "src" / "config" / "option_defs.c"

    if not mango_path.exists():
        print(f"SKIP: mango option definitions not found at {mango_path}")
        return 0

    mango_text = mango_path.read_text(encoding="utf-8", errors="replace")
    mango = mango_keys(mango_text)

    rs_path = root / "tools" / "mango-settings" / "src" / "catalog.rs"
    ts_path = root / "tools" / "mango-settings-gui" / "src" / "lib" / "catalog.ts"
    for p in (rs_path, ts_path):
        if not p.exists():
            print(f"missing catalog file: {p}", file=sys.stderr)
            return 1
    rs_keys = catalog_keys(rs_path)
    ts_keys = catalog_keys(ts_path)

    print(f"mango keys ({mango_path}): {len(mango)}")
    print(f"catalog.rs keys: {len(rs_keys)}")
    print(f"catalog.ts keys: {len(ts_keys)}")

    mismatch = False
    mismatch |= report_diff("mango vs catalog.rs", mango - rs_keys, rs_keys - mango,
                            "mango", "catalog.rs")
    mismatch |= report_diff("mango vs catalog.ts", mango - ts_keys, ts_keys - mango,
                            "mango", "catalog.ts")
    mismatch |= report_diff("catalog.rs vs catalog.ts", rs_keys - ts_keys, ts_keys - rs_keys,
                            "catalog.rs", "catalog.ts")

    spot_check_defaults(root, mango_text)

    if mismatch:
        print("DRIFT: catalog key sets do not match mango option keys")
        return 1
    print("OK: catalog key sets match mango option keys")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
