# dots-mangowm

Port of [end-4/dots-hyprland](https://github.com/end-4/dots-hyprland) (15k ★) from Hyprland → **MangoWM**, now using the native C++ shell [pctrade/end4pC](https://github.com/pctrade/end4pC) (bar, launcher, notifications, control center, wallpaper, lock, widgets, Settings/Tools + 10 apps), plus the MangoWM-only extras kept from this repo (mango-settings editor, launcher helper script).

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
| **end4pC shell** (bar, launcher, notifications, control center, media, wallpaper, lock, widgets, Settings, Tools, apps) | ✅ Native C++ shell (cairo+pango, no Qt), built from source to ~/.config/end4pC by bootstrap; talks to MangoWM via mmsg |
| **Material You colors** (matugen) | ✅ Unchanged |
| **App configs** (kitty, foot, fuzzel, mpv, gtk, fish) | ✅ Unchanged |
| **Lock screen** | ✅ end4pC lock (PAM ext-session-lock) |
| **Startup / helper scripts** | ✅ `launch_first_available.sh` in `mango/`; end4pC Tools has its own autostart manager |

## Structure

```
dots/.config/
├── mango/               MangoWM compositor config
│   ├── config.conf      Entry point: env=, source= includes, exec_once= autostart
│   ├── General.conf     Flat MangoWM keys (gaps, blur, shadows, animation, input)
│   ├── Keybinds.conf    bind/mousebind/axisbind/gesturebind (dispatchers + end4pC CLI)
│   ├── Monitors.conf    Optional monitor_rule lines (written by settings UI)
│   ├── Overrides.conf   Optional local overrides (sourced last)
│   └── launch_first_available.sh  Launch the first installed app from a fallback list
├── swaylock/            Lock screen config
├── matugen/             Color generation (unchanged)
├── hypr/                Legacy Hyprland lua (unused under MangoWM; matugen templates only)
└── (kitty, foot, fuzzel, mpv, etc.)
```

The shell auto-starts via `exec_once=$HOME/.config/end4pC/build/end4pC run` in `config.conf`. CLI: `~/.config/end4pC/build/end4pC <command>` (see `docs/commands.md` upstream); restart with `~/.config/end4pC/build/end4pC restart`. Bootstrap also links `~/.local/bin/end4pC` → `~/.config/end4pC/build/end4pC` and installs the desktop entries for the built apps (end4pC's `scripts/install-desktop-entries.sh`).

## Requirements

- [MangoWM](https://github.com/mangowm/mangowm) — tiling Wayland compositor (recent, with JSON `mmsg` IPC)
- [end4pC](https://github.com/pctrade/end4pC) — cloned+built by bootstrap (build deps meson/ninja/wayland/wayland-protocols ≥ 1.37/cairo/pango/gdk-pixbuf/librsvg/libxkbcommon/pam/systemd/fontconfig/glib/gio; optional libs degrade gracefully: ffmpeg+taglib+pipewire → play3r, poppler-glib → view3r, libvterm → t3rminal, libmpv → vid3os)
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
bootstrap installs MangoWM/end4pC and the runtime deps, builds end4pC, links `~/.local/bin/end4pC` → `~/.config/end4pC/build/end4pC`, and installs desktop entries for the built apps.

## MangoWM notes / known limits

- Shell binds call end4pC CLI by absolute path ($HOME/.config/end4pC/build/end4pC).
- end4pC Settings→Mango edits `config.conf` (mangoconf.py prefers .conf over .toml) but only reads the main file, not sourced `General.conf` — effective values from General.conf show as defaults there; edit `*.conf` or use mango-settings GUI for those.
- end4pC is alpha/fast-moving (`end4pC update` fast-forwards; re-check `quick 1` action index after updates).
- Lost vs old Quickshell (binds not ported): SUPER+T alt-terminal, SUPER+CTRL+L lock-shell (SUPER+L locks), CTRL+ALT+F lock-refocus, SUPER+CTRL+F panel-family, SUPER+A left sidebar, SUPER+G widget overlay, SUPER+J bar toggle, SUPER+SHIFT+Y symbols search, CTRL+SUPER+W random wallpaper, CTRL+ALT+R record-with-sound (use SUPER+SHIFT+R and enable sound in capture UI), cheatsheet. Overview is native: SUPER+Tab runs mango `toggleworkspaceoverview,all`.
- Night light uses `wlsunset` (`hyprctl hyprsunset` IPC is Hyprland-only).

## Credits

Based on [end-4/dots-hyprland](https://github.com/end-4/dots-hyprland), with the shell from [end4pC++ by pctrade](https://github.com/pctrade/end4pC) — all credit for the shell design goes to their authors.


spetial thanks bor Bogdan8266 (https://github.com/Bogdan8266) contributor and tester
