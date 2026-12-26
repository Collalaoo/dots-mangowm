# mango-settings-gui

Local desktop-style GUI for MangoWM settings, backed by the Rust `mango-settings` core.

- Reads/writes real MangoWM config (`~/.config/mango/config.conf` by default, respects `$XDG_CONFIG_HOME`).
- Resolves `source` / `source_optional` tree (last wins). New keys go to `Overrides.conf` when present in the tree, otherwise the owning/root file.
- Preserves comments, binds, and untouched lines (core rewrites only the edited key line).
- Live preview: saves then applies via `mmsg dispatch setoption,<key>,<value>` for values without commas; values containing commas are saved then applied via `mmsg dispatch reload_config` (MangoWC comma-tokenized dispatch limitation). If `mmsg` is missing/fails, the file is still saved and the GUI shows a non-blocking message.
- Demo previews (CSS approximations, driven by current values): gaps/borders/radius, blur/shadows/opacity/noise, animations (type/duration/curve/zoom/fade).

## Run

Prereqs: Node/npm (or bun), Rust/cargo.

```sh
# from this directory
npm install
npm run start
# then open http://127.0.0.1:8787
```

One-command form after deps are installed: `npm run start` (builds frontend + runs the Rust bridge).

Dev mode (Vite HMR, proxies `/api` to bridge):

```sh
npm run dev:bridge   # terminal 1: rust bridge on :8787
npm run dev          # terminal 2: vite on :5173
```

Useful options:

```sh
# explicit config path
cargo run --manifest-path bridge/Cargo.toml -- --port 8787 --dist dist --config ~/.config/mango/config.conf
```

## Build

```sh
npm run build                # frontend -> dist/
cargo build --release --manifest-path bridge/Cargo.toml
```

## Catalog

`src/lib/catalog.ts` is generated from the mangowm.github.io schema:

```sh
npm run gen
# or: node scripts/gen_catalog_ts.mjs /path/to/mangowm.github.io/packages/config/src/schema/data src/lib/catalog.ts
```

## Notes / limits

- "Desktop GUI app feel" is delivered as a local web GUI served by a small Rust bridge using the shared core. Tauri packaging is not included (Termux has no webview/toolchain); the bridge+frontend is the runnable local app.
- Live apply requires `mmsg` on PATH and a running MangoWC instance.
- Blur/noise preview is a browser approximation, not compositor-accurate.
- The core remains dependency-free; the bridge uses only std + the core.
