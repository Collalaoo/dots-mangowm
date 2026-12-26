# mango-settings (Rust)

A small terminal editor for MangoWM config files, based on the
[mangowm.github.io settings app](https://mangowm.github.io/settings/):
same option catalog (247 options: 241 from the 0.18.6 web schema + 6 mango >= 0.19 additions, keys, types, defaults, ranges,
enums, categories), same "differs from default" idea, but as a
dependency-free CLI/interactive program instead of a web GUI.

## Build & run

```sh
cargo build --release
./target/release/mango-settings            # interactive
./target/release/mango-settings list gaps  # search options
./target/release/mango-settings get blur
./target/release/mango-settings set blur 1
./target/release/mango-settings reset blur
./target/release/mango-settings diff       # values != defaults
```

GUI: see `../mango-settings-gui/README.md` (Vite+React frontend + small Rust bridge, reuses this core).

Default file: `~/.config/mango/config.conf`
(`$XDG_CONFIG_HOME/mango/config.conf`). Use `--file PATH` to edit
another file — with split configs (e.g. this repo's
`General.conf` sourced from `config.conf`), point it at the file
holding the keys, or appended keys land at the end of `config.conf`
(after the `source=` lines, so they win for duplicated keys).

Editing preserves all untouched lines (comments, binds, rules)
byte-for-byte; only the edited key's line is rewritten (its trailing
comment is kept).

## Option catalog

`src/catalog.rs` is generated from the settings app schema
(`packages/config/src/schema/data` in
[mangowm/mangowm.github.io](https://github.com/mangowm/mangowm.github.io),
mango schema 0.18.6 at generation time):

```sh
node gen_catalog.mjs <path-to-schema/data dir> src/catalog.rs
```

The generator needs Node with TypeScript type stripping (Node >= 22.6
with `--experimental-strip-types`, default-on in newer Node).
Validation per option type: bool/int/float (with catalog min/max),
enum (catalog options), color (`0xRRGGBB[AA]`), curve/preset
(comma-separated numbers), layout-array (subset of the 14 layout
names), string (single line).

Attribution: option names/types/defaults/descriptions are derived
from the mangowm.github.io settings app. No LICENSE file was present
in that repo when this catalog was generated — check upstream before
commercial redistribution of the catalog data.
