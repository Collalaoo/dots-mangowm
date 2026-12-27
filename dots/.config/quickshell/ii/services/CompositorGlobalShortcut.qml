import QtQuick
import Quickshell.Hyprland
import qs.services

// MangoWM toggles go through Keybinds.conf IPC (`qs -c ii ipc call ...`),
// so this Hyprland GlobalShortcut loader is inert under mango (by design).
Loader {
    id: root

    property string name: ""
    property string description: ""
    signal pressed()
    signal released()

    active: WM.compositor === "hyprland"

    sourceComponent: GlobalShortcut {
        name: root.name
        description: root.description
        onPressed: root.pressed()
        onReleased: root.released()
    }
}
