#!/usr/bin/env bash
# Local checks for dots-mangowm. Fail-fast, no installs, no network
# (except tools that may already have their dependencies cached).
set -eu

cd "$(dirname "$0")/.."

echo "== 1/7 keybinds doc is up to date =="
python3 scripts/generate_keybinds_md.py --check

echo "== 2/7 python syntax (ast.parse) =="
mapfile -t py_files < <(find . -name '*.py' \
    -not -path './.git/*' \
    -not -path '*/node_modules/*' \
    -not -path '*/target/*' \
    -not -path '*/.venv/*' | sort)
if [ "${#py_files[@]}" -eq 0 ]; then
    echo "error: no .py files found" >&2
    exit 1
fi
for py in "${py_files[@]}"; do
    echo "  ast.parse $py"
    python3 -B -c 'import ast, sys; ast.parse(open(sys.argv[1], encoding="utf-8").read())' "$py"
done

echo "== 3/7 shell syntax (bash -n) =="
sh_files=()
while IFS= read -r -d '' f; do
    sh_files+=("$f")
done < <(find dots/.config/quickshell/ii/scripts -name '*.sh' -print0 | sort -z)
for f in "${sh_files[@]}"; do
    bash -n "$f"
done
bash -n bootstrap.sh

echo "== 4/7 cargo test (tools/mango-settings, offline) =="
(cd tools/mango-settings && cargo test --offline)

echo "== 5/7 npm build (tools/mango-settings-gui) =="
if [ ! -d tools/mango-settings-gui/node_modules ]; then
    echo "error: tools/mango-settings-gui/node_modules is missing." >&2
    echo "run 'npm install' once in tools/mango-settings-gui (not done by this script)" >&2
    exit 1
fi
(cd tools/mango-settings-gui && npm run build)

echo "== 6/7 cargo build bridge (release, offline) =="
cargo build --release --offline --manifest-path tools/mango-settings-gui/bridge/Cargo.toml

echo "== 7/7 catalog drift check =="
option_defs=""
if [ -n "${MANGO_OPTION_DEFS:-}" ]; then
    option_defs="$MANGO_OPTION_DEFS"
elif [ -f "../mango/src/config/option_defs.c" ]; then
    option_defs="../mango/src/config/option_defs.c"
fi
if [ -z "$option_defs" ] || [ ! -f "$option_defs" ]; then
    echo "error: mango option definitions not found." >&2
    echo "set MANGO_OPTION_DEFS to the path of mango's src/config/option_defs.c," >&2
    echo "or clone the mango source next to this repository." >&2
    exit 1
fi
export MANGO_OPTION_DEFS="$option_defs"
python3 tools/mango-settings/scripts/check_catalog_drift.py

echo "OK"
