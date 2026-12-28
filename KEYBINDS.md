# Keybinds (mango)

Generated from `dots/.config/mango/Keybinds.conf` with the same parser shape as the shell cheatsheet (`services/MangoKeybinds.qml`).
Regenerate with `python3 scripts/generate_keybinds_md.py`. Live/config source of truth remains `Keybinds.conf` itself.

## Shell

| Bind | Action | Command/dispatcher |
|---|---|---|
| `Super + Tab` | Toggle overview | `spawn,qs -c ii ipc call search workspacesToggle` |
| `Super + space` | Toggle search/launcher | `spawn,qs -c ii ipc call search toggle` |
| `Super + V` | Toggle clipboard | `spawn,qs -c ii ipc call search clipboardToggle` |
| `Super + Period` | Toggle emoji | `spawn,qs -c ii ipc call search emojiToggle` |
| `Super + A` | Toggle left sidebar | `spawn,qs -c ii ipc call sidebarLeft toggle` |
| `Super + N` | Toggle right sidebar | `spawn,qs -c ii ipc call sidebarRight toggle` |
| `Super + Slash` | Toggle cheatsheet | `spawn,qs -c ii ipc call cheatsheet toggle` |
| `Super + K` | Toggle on-screen keyboard | `spawn,qs -c ii ipc call osk toggle` |
| `Super + M` | Toggle media controls | `spawn,qs -c ii ipc call mediaControls toggle` |
| `Super + G` | Toggle widget overlay | `spawn,qs -c ii ipc call overlay toggle` |
| `Super + J` | Toggle bar | `spawn,qs -c ii ipc call bar toggle` |
| `Super + comma` | Toggle settings | `spawn,qs -c ii ipc call settings toggle` |
| `Ctrl + Alt + Delete` | Toggle session menu | `spawn,qs -c ii ipc call session toggle` |
| `Ctrl + Super + T` | Change wallpaper | `spawn,qs -c ii ipc call wallpaperSelector toggle` |
| `Super + Shift + Y` | Toggle symbols search | `spawn,qs -c ii ipc call search symbolsToggle` |
| `Ctrl + Super + W` | Random wallpaper | `spawn,qs -c ii ipc call wallpaperSelector random` |
| `Ctrl + Super + R` | Restart widgets | `spawn_shell,pkill -f 'qs -c ii' 2>/dev/null; for i in $(seq 20); do pgrep -f 'qs -c ii' >/dev/null \|\| break; sleep 0.1; done; { command -v qs >/dev/null && qs -c ii \|\| quickshell -c ii; } &` |

## Utilities

| Bind | Action | Command/dispatcher |
|---|---|---|
| `Super + Shift + S` | Screen snip | `spawn,qs -c ii ipc call region screenshot` |
| `Super + Shift + A` | Google Lens | `spawn,qs -c ii ipc call region search` |
| `Super + Shift + X` | OCR | `spawn,qs -c ii ipc call region ocr` |
| `Super + Shift + T` | Translate | `spawn,qs -c ii ipc call screenTranslator translate` |
| `Super + Shift + C` | Pick color | `spawn,hyprpicker -a` |
| `Super + Shift + R` | Record region | `spawn,qs -c ii ipc call region record` |
| `Super + Shift + Q` | Scan QR code in region | `spawn,qs -c ii ipc call region qr` |
| `Ctrl + Alt + R` | Record region with sound | `spawn,qs -c ii ipc call region recordWithSound` |
| `Print` | Screenshot to clipboard | `spawn_shell,grim - \| wl-copy` |
| `Ctrl + Print` | Screenshot to file | `spawn_shell,mkdir -p ~/Pictures/Screenshots && grim ~/Pictures/Screenshots/Screenshot_$(date +%Y%m%d%H%M%S).png` |

## Brightness

| Bind | Action | Command/dispatcher |
|---|---|---|
| `XF86MonBrightnessUp` | Up | `spawn,brightnessctl s +5%` |
| `XF86MonBrightnessDown` | Down | `spawn,brightnessctl s 5%-` |

## Volume

| Bind | Action | Command/dispatcher |
|---|---|---|
| `XF86AudioRaiseVolume` | Up | `spawn,wpctl set-volume @DEFAULT_AUDIO_SINK@ 2%+` |
| `XF86AudioLowerVolume` | Down | `spawn,wpctl set-volume @DEFAULT_AUDIO_SINK@ 2%-` |
| `XF86AudioMute` | Mute | `spawn,wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle` |
| `XF86AudioMicMute` | Mic mute | `spawn,wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle` |

## Media

| Bind | Action | Command/dispatcher |
|---|---|---|
| `Super + Shift + M` | Toggle mute | `spawn,wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle` |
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
| `Super + Ctrl + F` | Switch panel layout (ii/waffle) | `spawn,qs -c ii ipc call panelFamily cycle` |
| `Super + Shift + Escape` | Quit MangoWM | `quit` |

## Input

| Bind | Action | Command/dispatcher |
|---|---|---|
| `Alt + Shift + space` | Switch keyboard layout | `switch_keyboard_layout` |

## Session

| Bind | Action | Command/dispatcher |
|---|---|---|
| `Super + L` | Lock | `spawn,loginctl lock-session` |
| `Super + Shift + L` | Suspend | `spawn_shell,systemctl suspend \|\| loginctl suspend` |
| `Super + Ctrl + L` | Lock (shell) | `spawn,qs -c ii ipc call lock activate` |
| `Ctrl + Alt + F` | Re-focus lock screen | `spawn,qs -c ii ipc call lock focus` |

## App

| Bind | Action | Command/dispatcher |
|---|---|---|
| `Super + Return` | Terminal | `spawn_shell,~/.config/quickshell/ii/scripts/mango/launch_first_available.sh foot kitty alacritty wezterm konsole kgx uxterm xterm` |
| `Super + T` | Terminal (alt) | `spawn_shell,~/.config/quickshell/ii/scripts/mango/launch_first_available.sh foot kitty alacritty wezterm konsole` |
| `Super + E` | File manager | `spawn_shell,~/.config/quickshell/ii/scripts/mango/launch_first_available.sh dolphin nautilus nemo thunar` |
| `Super + W` | Browser | `spawn_shell,~/.config/quickshell/ii/scripts/mango/launch_first_available.sh google-chrome-stable zen-browser firefox brave chromium` |
| `Super + C` | Code editor | `spawn_shell,~/.config/quickshell/ii/scripts/mango/launch_first_available.sh code codium cursor zed kate` |
| `Super + X` | Text editor | `spawn_shell,~/.config/quickshell/ii/scripts/mango/launch_first_available.sh kate gnome-text-editor` |
| `Super + Alt + I` | System settings | `spawn_shell,~/.config/quickshell/ii/scripts/mango/launch_first_available.sh systemsettings gnome-control-center` |
| `Ctrl + Super + V` | Volume mixer | `spawn_shell,~/.config/quickshell/ii/scripts/mango/launch_first_available.sh pavucontrol-qt pavucontrol` |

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

