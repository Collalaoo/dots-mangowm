# Keybinds (mango)

Generated from `dots/.config/mango/Keybinds.conf` by `scripts/generate_keybinds_md.py`.
Regenerate with `python3 scripts/generate_keybinds_md.py`. Live/config source of truth remains `Keybinds.conf` itself.

## Shell

| Bind | Action | Command/dispatcher |
|---|---|---|
| `Super + Tab` | Toggle overview | `toggleworkspaceoverview,all` |
| `Super + space` | Toggle search/launcher | `spawn,$HOME/.config/end4pC/build/end4pC launcher` |
| `Super + V` | Toggle clipboard | `spawn,$HOME/.config/end4pC/build/end4pC "launcher clipboard"` |
| `Super + Period` | Toggle emoji | `spawn,$HOME/.config/end4pC/build/end4pC "launcher emoji"` |
| `Super + N` | Toggle control center | `spawn,$HOME/.config/end4pC/build/end4pC control` |
| `Super + Slash` | Toggle tools | `spawn,$HOME/.config/end4pC/build/end4pC tools` |
| `Super + K` | Toggle on-screen keyboard | `spawn,$HOME/.config/end4pC/build/end4pC osk` |
| `Super + M` | Toggle media controls | `spawn,$HOME/.config/end4pC/build/end4pC media` |
| `Super + comma` | Toggle settings | `spawn,$HOME/.config/end4pC/build/end4pC settings` |
| `Ctrl + Alt + Delete` | Toggle power menu | `spawn,$HOME/.config/end4pC/build/end4pC power` |
| `Ctrl + Super + T` | Change wallpaper | `spawn,$HOME/.config/end4pC/build/end4pC selector` |
| `Ctrl + Super + R` | Restart shell | `spawn,$HOME/.config/end4pC/build/end4pC restart` |

## Utilities

| Bind | Action | Command/dispatcher |
|---|---|---|
| `Super + Shift + S` | Screen snip | `spawn,$HOME/.config/end4pC/build/end4pC "screenshot region"` |
| `Super + Shift + A` | Google Lens | `spawn,$HOME/.config/end4pC/build/end4pC "screenshot lens"` |
| `Super + Shift + X` | OCR | `spawn,$HOME/.config/end4pC/build/end4pC "screenshot ocr"` |
| `Super + Shift + T` | Translator (Tools) | `spawn,$HOME/.config/end4pC/build/end4pC tools` |
| `Super + Shift + C` | Pick color | `spawn,hyprpicker -a` |
| `Super + Shift + R` | Record region | `spawn,$HOME/.config/end4pC/build/end4pC "quick 1"` |
| `Super + Shift + Q` | Scan QR code in region | `spawn,$HOME/.config/end4pC/build/end4pC "screenshot qr"` |
| `Print` | Screenshot to clipboard | `spawn_shell,grim - \| wl-copy` |
| `Ctrl + Print` | Screenshot to file | `spawn_shell,mkdir -p ~/Pictures/Screenshots && grim ~/Pictures/Screenshots/Screenshot_$(date +%Y%m%d%H%M%S).png` |

## Brightness

| Bind | Action | Command/dispatcher |
|---|---|---|
| `XF86MonBrightnessUp` | Up | `spawn,$HOME/.config/end4pC/build/end4pC "brightness up"` |
| `XF86MonBrightnessDown` | Down | `spawn,$HOME/.config/end4pC/build/end4pC "brightness down"` |

## Volume

| Bind | Action | Command/dispatcher |
|---|---|---|
| `XF86AudioRaiseVolume` | Up | `spawn,$HOME/.config/end4pC/build/end4pC "volume up"` |
| `XF86AudioLowerVolume` | Down | `spawn,$HOME/.config/end4pC/build/end4pC "volume down"` |
| `XF86AudioMute` | Mute | `spawn,$HOME/.config/end4pC/build/end4pC "volume toggle"` |
| `XF86AudioMicMute` | Mic mute | `spawn,wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle` |

## Media

| Bind | Action | Command/dispatcher |
|---|---|---|
| `Super + Shift + M` | Toggle mute | `spawn,$HOME/.config/end4pC/build/end4pC "volume toggle"` |
| `Super + Alt + M` | Toggle mic | `spawn,wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle` |
| `XF86AudioNext` | Next track | `spawn,playerctl next` |
| `XF86AudioPrev` | Previous track | `spawn,playerctl previous` |
| `XF86AudioPlay` | Play/pause | `spawn,playerctl play-pause` |
| `XF86AudioPause` | Play/pause | `spawn,playerctl play-pause` |

## Window

| Bind | Action | Command/dispatcher |
|---|---|---|
| `Super + Left` | Focus left | `focusdir,left` |
| `Super + Right` | Focus right | `focusdir,right` |
| `Super + Up` | Focus up | `focusdir,up` |
| `Super + Down` | Focus down | `focusdir,down` |
| `Super + H` | Focus previous window | `focuslast` |
| `Super + Shift + Left` | Move left | `move_client,left` |
| `Super + Shift + Right` | Move right | `move_client,right` |
| `Super + Shift + Up` | Move up | `move_client,up` |
| `Super + Shift + Down` | Move down | `move_client,down` |
| `Super + Shift + Z` | Swap with master | `zoom` |
| `Ctrl + Alt + Left` | Resize left | `smartresizewin,left` |
| `Ctrl + Alt + Right` | Resize right | `smartresizewin,right` |
| `Ctrl + Alt + Up` | Resize up | `smartresizewin,up` |
| `Ctrl + Alt + Down` | Resize down | `smartresizewin,down` |
| `Super + Q` | Close | `killclient` |
| `Super + Alt + space` | Float/Tile | `togglefloating` |
| `Super + D` | Maximize | `togglemaximizescreen` |
| `Super + F` | Fullscreen | `togglefullscreen` |
| `Super + P` | Pin to all tags | `toggleglobal` |
| `Super + Alt + C` | Center floating | `centerwin` |
| `Super + I` | Minimize to scratchpad | `minimized` |
| `Super + Shift + I` | Restore minimized | `restore_minimized` |
| `Super + Alt + O` | Toggle overlay | `toggleoverlay` |
| `Super + Alt + F` | Fake fullscreen | `togglefakefullscreen` |
| `Super + S` | Toggle scratchpad | `toggle_scratchpad` |
| `Super + Alt + S` | Special workspace | `tag_special_tag` |
| `Super + Alt + T` | Toggle special workspace | `toggle_special_tag` |
| `Super + Shift + 1` | Move to tag 1 | `tag,1,0` |
| `Super + Shift + 2` | Move to tag 2 | `tag,2,0` |
| `Super + Shift + 3` | Move to tag 3 | `tag,3,0` |
| `Super + Shift + 4` | Move to tag 4 | `tag,4,0` |
| `Super + Shift + 5` | Move to tag 5 | `tag,5,0` |
| `Super + Shift + 6` | Move to tag 6 | `tag,6,0` |
| `Super + Shift + 7` | Move to tag 7 | `tag,7,0` |
| `Super + Shift + 8` | Move to tag 8 | `tag,8,0` |
| `Super + Shift + 9` | Move to tag 9 | `tag,9,0` |
| `Super + Alt + 1` | Send silently to tag 1 | `tagsilent,1` |
| `Super + Alt + 2` | Send silently to tag 2 | `tagsilent,2` |
| `Super + Alt + 3` | Send silently to tag 3 | `tagsilent,3` |
| `Super + Alt + 4` | Send silently to tag 4 | `tagsilent,4` |
| `Super + Alt + 5` | Send silently to tag 5 | `tagsilent,5` |
| `Super + Alt + 6` | Send silently to tag 6 | `tagsilent,6` |
| `Super + Alt + 7` | Send silently to tag 7 | `tagsilent,7` |
| `Super + Alt + 8` | Send silently to tag 8 | `tagsilent,8` |
| `Super + Alt + 9` | Send silently to tag 9 | `tagsilent,9` |
| `Super + Shift + Page_Up` | Move to previous tag | `tagtoleft,0` |
| `Super + Shift + Page_Down` | Move to next tag | `tagtoright,0` |
| `Alt + Tab` | Cycle windows | `overcircle,next` |

## Monitor

| Bind | Action | Command/dispatcher |
|---|---|---|
| `Alt + Shift + Left` | Focus left | `focusmon,left` |
| `Alt + Shift + Right` | Focus right | `focusmon,right` |
| `Super + Alt + Left` | Move window left | `tagmon,left,0` |
| `Super + Alt + Right` | Move window right | `tagmon,right,0` |

## Workspace

| Bind | Action | Command/dispatcher |
|---|---|---|
| `Super + 1` | Switch to 1 | `view,1,0` |
| `Super + 2` | Switch to 2 | `view,2,0` |
| `Super + 3` | Switch to 3 | `view,3,0` |
| `Super + 4` | Switch to 4 | `view,4,0` |
| `Super + 5` | Switch to 5 | `view,5,0` |
| `Super + 6` | Switch to 6 | `view,6,0` |
| `Super + 7` | Switch to 7 | `view,7,0` |
| `Super + 8` | Switch to 8 | `view,8,0` |
| `Super + 9` | Switch to 9 | `view,9,0` |
| `Super + 0` | Show all tags | `view,00,0` |
| `Super + Page_Up` | Previous | `viewtoleft,0` |
| `Super + Page_Down` | Next | `viewtoright,0` |
| `Ctrl + Super + Left` | Previous occupied | `viewtoleft_have_client,0` |
| `Ctrl + Super + Right` | Next occupied | `viewtoright_have_client,0` |

## Layout

| Bind | Action | Command/dispatcher |
|---|---|---|
| `Super + Alt + Tab` | Cycle layout | `switch_layout` |
| `Super + Alt + N` | Tile | `setlayout,tile` |
| `Super + Ctrl + Up` | Increase master count | `incnmaster,1` |
| `Super + Ctrl + Down` | Decrease master count | `incnmaster,-1` |
| `Alt + Shift + Up` | Wider master area | `setmfact,0.05` |
| `Alt + Shift + Down` | Narrower master area | `setmfact,-0.05` |

## Gaps

| Bind | Action | Command/dispatcher |
|---|---|---|
| `Super + Alt + Up` | Increase | `incgaps,1` |
| `Super + Alt + Down` | Decrease | `incgaps,-1` |
| `Super + Alt + G` | Toggle | `togglegaps` |
| `Alt + Shift + X` | Increase | `incgaps,1` |
| `Alt + Shift + Z` | Decrease | `incgaps,-1` |
| `Alt + Shift + R` | Toggle | `togglegaps` |

## WM

| Bind | Action | Command/dispatcher |
|---|---|---|
| `Super + Alt + R` | Reload config | `reload_config` |
| `Super + Shift + Escape` | Quit MangoWM | `quit` |

## Input

| Bind | Action | Command/dispatcher |
|---|---|---|
| `Alt + Shift + space` | Switch keyboard layout | `switch_keyboard_layout` |

## Session

| Bind | Action | Command/dispatcher |
|---|---|---|
| `Super + L` | Lock | `spawn,$HOME/.config/end4pC/build/end4pC lock` |
| `Super + Shift + L` | Suspend | `spawn_shell,systemctl suspend \|\| loginctl suspend` |

## App

| Bind | Action | Command/dispatcher |
|---|---|---|
| `Super + Return` | Terminal | `spawn_shell,~/.config/mango/launch_first_available.sh foot kitty alacritty wezterm konsole kgx uxterm xterm` |
| `Super + E` | File manager | `spawn,$HOME/.config/end4pC/build/end4pC fil3s` |
| `Super + W` | Browser | `spawn_shell,~/.config/mango/launch_first_available.sh google-chrome-stable zen-browser firefox brave chromium` |
| `Super + C` | Code editor | `spawn_shell,~/.config/mango/launch_first_available.sh code codium cursor zed kate` |
| `Super + X` | Text editor | `spawn,$HOME/.config/end4pC/build/end4pC t3xt` |
| `Super + Alt + I` | System settings | `spawn_shell,~/.config/mango/launch_first_available.sh systemsettings gnome-control-center` |
| `Ctrl + Super + V` | Volume mixer | `spawn_shell,~/.config/mango/launch_first_available.sh pavucontrol-qt pavucontrol` |
| `Super + Shift + Return` | Terminal (end4pC) | `spawn,$HOME/.config/end4pC/build/end4pC t3rminal` |
| `Super + Shift + P` | Music player | `spawn,$HOME/.config/end4pC/build/end4pC play3r` |
| `Super + Shift + O` | Image viewer | `spawn,$HOME/.config/end4pC/build/end4pC imag3s` |
| `Super + Shift + D` | Calculator | `spawn,$HOME/.config/end4pC/build/end4pC calculat3` |
| `Super + Shift + K` | Disk manager | `spawn,$HOME/.config/end4pC/build/end4pC diskmanag3r` |
| `Super + Shift + V` | PDF viewer | `spawn,$HOME/.config/end4pC/build/end4pC view3r` |
| `Super + Shift + G` | Video player | `spawn,$HOME/.config/end4pC/build/end4pC vid3os` |
| `Super + Shift + W` | Software store | `spawn,$HOME/.config/end4pC/build/end4pC softwar3` |
| `Super + Shift + N` | Notification panel | `spawn,$HOME/.config/end4pC/build/end4pC panel` |

## Mouse / axis / gestures

| Bind | Action | Command/dispatcher |
|---|---|---|
| `Super + btn_left` | Move (mouse) | `moveresize,curmove` |
| `Super + btn_right` | Resize (mouse) | `moveresize,curresize` |
| `btn_middle` | togglemaximizescreen,0 | `togglemaximizescreen,0` |
| `Super + UP` | viewtoleft_have_client | `viewtoleft_have_client` |
| `Super + DOWN` | viewtoright_have_client | `viewtoright_have_client` |
| `left` | 3,focusdir,left | `3,focusdir,left` |
| `right` | 3,focusdir,right | `3,focusdir,right` |
| `up` | 3,focusdir,up | `3,focusdir,up` |
| `down` | 3,focusdir,down | `3,focusdir,down` |
| `up` | 4,enterworkspaceoverview | `4,enterworkspaceoverview` |
| `down` | 4,leaveworkspaceoverview | `4,leaveworkspaceoverview` |

