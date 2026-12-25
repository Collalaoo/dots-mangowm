# dots-mangowm

Port of [end-4/dots-hyprland](https://github.com/end-4/dots-hyprland) (15k ★) from Hyprland → **MangoWM**, now tracking the feature-rich [pctrade/end4-pC](https://github.com/pctrade/end4-pC) shell (settings dashboard, dock tooltips/previews, desktop widgets, presets, glass theming, omni-search, VPN/lyrics/football/equalizer/online wallpapers, …) plus the MangoWM-only extras kept from this repo (Waffle panel family, cheatsheet, layout switcher, standalone settings window).

## Demo

<img width="785" height="654" alt="IMG_20261225_214454_994" src="https://github.com/user-attachments/assets/cd3e0d3c-e9f3-4668-83db-c766f2439ece" />
<img width="548" height="311" alt="IMG_20261225_214455_288" src="https://github.com/user-attachments/assets/155002b5-5cb2-451b-a644-0c62fc341065" />
<img width="1280" height="720" alt="IMG_20261225_214455_163" src="https://github.com/user-attachments/assets/381b26c2-386f-47ce-b276-fa03cd28e5aa" />
<img width="525" height="1080" alt="IMG_20261225_214454_773" src="https://github.com/user-attachments/assets/05d1a8aa-f27c-48d4-b00c-47a72c357830" />
<img width="822" height="605" alt="IMG_20261225_214455_098" src="https://github.com/user-attachments/assets/03511a18-0c30-4f6d-8ca5-e4ace2be1dc4" />
<img width="1280" height="720" alt="IMG_20261225_214455_629" src="https://github.com/user-attachments/assets/070d765e-637b-41f7-814e-5d16040e03ad" />
<img width="1280" height="463" alt="IMG_20261225_214455_418" src="https://github.com/user-attachments/assets/77d7103d-4519-48d6-a2f2-5078e81635c1" />
<img width="479" height="1080" alt="IMG_20261225_214455_258" src="https://github.com/user-attachments/assets/9edc2651-a7bc-41b6-a96f-ff498ddae507" />
<img width="1280" height="720" alt="IMG_20261225_214455_565" src="https://github.com/user-attachments/assets/6412ee45-abf1-46dd-bf76-161fd629c7af" />
<img width="463" height="1080" alt="IMG_20261225_214457_122" src="https://github.com/user-attachments/assets/543a989c-ca3b-4044-8258-4f91d3336c9c" />





## What's ported

| Component | Status |
|-----------|--------|
| **MangoWM config** (`config.conf` sourcing `General.conf`/`Keybinds.conf`, flat keys) | ✅ Current MangoWM format |
| **Quickshell shell** (bar, sidebars, lock, background, notifications, media, overview, dock, settings dashboard, …) | ✅ Runs on `mmsg` JSON IPC (`get`/`watch`/`dispatch`) via `MangoBackend` + Mango-backed `HyprlandData`/`HyprlandConfig`/`HyprlandOptions`/`HyprlandXkb`/`HyprlandKeybinds` services |
| **Material You colors** (matugen) | ✅ Unchanged |
| **App configs** (kitty, foot, fuzzel, mpv, gtk, fish) | ✅ Unchanged |
| **Tiling layout switcher** | ✅ `LayoutSwitcher` widget (`mmsg dispatch setlayout,…`) |
| **Lock screen** | ✅ Lock surface pushes each monitor to an empty tag and restores it after unlock |
| **Startup / helper scripts** | ✅ In `quickshell/ii/scripts/mango/` (autostart, configurator, launchers) |

## Structure

```
dots/.config/
├── mango/               MangoWM compositor config
│   ├── config.conf      Entry point: env=, source= includes, exec_once= autostart
│   ├── General.conf     Flat MangoWM keys (gaps, blur, shadows, animation, input)
│   ├── Keybinds.conf    bind/mousebind/axisbind/gesturebind (dispatchers + qs ipc)
│   ├── Monitors.conf    Optional monitor_rule lines (written by settings UI)
│   └── Overrides.conf   Optional shell-written settings (sourced last)
├── quickshell/ii/       The graphical shell (end4-pC tree + Waffle family)
│   ├── services/        WM.qml + MangoBackend.qml; Hyprland* services are Mango-backed
│   ├── modules/waffle/  Waffle (Windows-like) panel family
│   ├── modules/ii/cheatsheet/
│   └── scripts/mango/   mangoconfigurator.py, autostart.py, launchers
├── swaylock/            Lock screen config
├── matugen/             Color generation (unchanged)
├── hypr/                Legacy Hyprland lua (unused under MangoWM; matugen templates only)
└── (kitty, foot, fuzzel, mpv, etc.)
```

The shell is launched as `qs -c ii`. Panel family (`ii` or `waffle`) is selected in shell settings; cycle it with `qs -c ii ipc call panelFamily cycle`.

## Requirements

- [MangoWM](https://github.com/mangowm/mangowm) — tiling Wayland compositor (recent, with JSON `mmsg` IPC)
- [Quickshell](https://quickshell.outfoxxed.me/) — QtQuick widget system
- Python deps: `matugen` (Material color generation), `jq`, `wlsunset` (night light)

Validate the compositor config before starting:

```sh
mango -c ~/.config/mango/config.conf -p
```

## Install

```sh
bash <(curl -fsSL https://raw.githubusercontent.com/Collalaoo/dots-mangowm/main/bootstrap.sh)
```
or clone to `~/.dotfiles` and run `bash bootstrap.sh`.

## MangoWM notes / known limits

- Hyprland-style settings keys are translated to flat MangoWM keys (`HyprlandConfig.keyMap`); keys with no MangoWM equivalent (e.g. `decoration:screen_shader`) are dropped instead of written.
- Hyprland global-shortcut toggles are triggered from `Keybinds.conf` via `qs -c ii ipc call …`. Release/hold-style shortcuts (hold Super for workspace numbers, Super-release search) have no MangoWM equivalent and are not bound.
- `HyprlandFocusGrab` dismissal only works on Hyprland; under MangoWM panels close via their own toggles/Esc handlers.
- Night light uses `wlsunset` (`hyprctl hyprsunset` IPC is Hyprland-only).
- Pixel-drag window moves in the overview are ignored (tiling-first); tag-to-tag moves work.

## Credits

Based on [end-4/dots-hyprland](https://github.com/end-4/dots-hyprland) with features from [pctrade/end4-pC](https://github.com/pctrade/end4-pC) — all credit for the shell design goes to their authors.


spetial thanks bor Bogdan8266 (https://github.com/Bogdan8266) contributor and tester
