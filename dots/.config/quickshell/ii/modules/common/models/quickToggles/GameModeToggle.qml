import QtQuick
import Quickshell
import qs.services

QuickToggleModel {
    id: root
    name: Translation.tr("Game mode")
    // Session-only toggled state (base property), set in mainAction below.
    // Truly session-only (like classicStyle/GameMode.qml): live setoption on
    // enable, reload_config on disable — nothing is written to Overrides.conf,
    // so a qs restart (toggled=false) can never leave game values applied.
    icon: "gamepad"

    readonly property var gameModeSets: ({
        "animations": "0", "shadows": "0", "blur": "0",
        "gap_inner_horizontal": "0", "gap_inner_vertical": "0",
        "gap_outer_horizontal": "0", "gap_outer_vertical": "0",
        "border_px": "1", "border_radius": "0", "allow_tearing": "1"
    })

    mainAction: () => {
        root.toggled = !root.toggled;
        if (root.toggled) {
            let parts = [];
            for (const k in root.gameModeSets) parts.push(`mmsg dispatch setoption,${k},${root.gameModeSets[k]}`);
            Quickshell.execDetached(["bash", "-c", parts.join("; ")]);
        } else {
            // setoption is temporary: reloading drops the game-mode values.
            Quickshell.execDetached(["mmsg", "dispatch", "reload_config"]);
        }
    }

    tooltipText: Translation.tr("Game mode (session only)")
}
