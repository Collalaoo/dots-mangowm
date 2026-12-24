import qs.modules.common
import qs.modules.common.widgets
import qs.services
import Quickshell
import Quickshell.Io

QuickToggleButton {
    id: root
    buttonIcon: "gamepad"
    toggled: toggled

    readonly property var gameModeSets: ({
        "animations": "0", "shadows": "0", "blur": "0",
        "gap_inner_horizontal": "0", "gap_inner_vertical": "0",
        "gap_outer_horizontal": "0", "gap_outer_vertical": "0",
        "border_px": "1", "border_radius": "0", "allow_tearing": "1"
    })

    function _applySets() {
        let parts = [];
        for (const k in root.gameModeSets) parts.push(`mmsg dispatch setoption,${k},${root.gameModeSets[k]}`);
        Quickshell.execDetached(["bash", "-c", parts.join("; ")]);
    }

    onClicked: {
        root.toggled = !root.toggled;
        if (root.toggled) {
            root._applySets();
        } else {
            // setoption is temporary: reloading drops the game-mode values.
            Quickshell.execDetached(["mmsg", "dispatch", "reload_config"]);
        }
    }
    Process {
        id: fetchActiveState
        running: true
        command: ["bash", "-c", `test "$(python3 ${HyprlandConfig.configuratorScriptPath} --dump ${HyprlandConfig.generalPath} ${HyprlandConfig.overridesPath} | jq -r '.animations // "1"')" = "0"`]
        onExited: (exitCode, exitStatus) => {
            root.toggled = exitCode === 0;
        }
    }
    StyledToolTip {
        text: Translation.tr("Game mode")
    }
}
