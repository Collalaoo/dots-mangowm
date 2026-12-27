pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import qs.modules.common
import qs.services

/**
 * MangoWM keyboard layout service (same shape as the Hyprland/Niri ones).
 * `mmsg get keyboardlayout` returns the active layout code directly
 * (e.g. "us"), and `mmsg watch keyboardlayout` streams changes.
 */
Singleton {
    id: root
    property list<string> layoutCodes: []
    property var cachedLayoutCodes: ({})
    property string currentLayoutName: ""
    property string currentLayoutCode: ""
    property string baseLayoutFilePath: "/usr/share/X11/xkb/rules/base.lst"
    property bool needsLayoutRefresh: false
    property int _kbBackoff: 1000

    onCurrentLayoutNameChanged: root.updateLayoutCode()

    function updateLayoutCode() {
        if (!root.currentLayoutName) return;
        if (cachedLayoutCodes.hasOwnProperty(currentLayoutName)) {
            root.currentLayoutCode = cachedLayoutCodes[currentLayoutName];
        } else if (/^[a-z]{2,3}([,_-].*)?$/.test(root.currentLayoutName)) {
            // mmsg already reports a code; keep it as the display code.
            root.currentLayoutCode = root.currentLayoutName.split(/[,;+]/)[0];
        } else {
            getLayoutProc.running = true;
        }
    }

    function _applyLayout(code) {
        if (!code) return;
        const parts = String(code).split(/[,;+]/).map(s => s.trim()).filter(s => s.length > 0);
        if (parts.length > 0) root.layoutCodes = parts;
        const active = parts.length > 0 ? parts[0] : String(code);
        if (active !== root.currentLayoutName) {
            root.currentLayoutName = active;
            Config.options.osk.layout = active.split(" (")[0];
        }
    }

    Process {
        id: getLayoutProc
        command: ["cat", root.baseLayoutFilePath]
        onExited: (code, status) => { if (code !== 0) console.log("[HyprlandXkb] cat", root.baseLayoutFilePath, "failed:", code); }
        stdout: StdioCollector {
            onStreamFinished: {
                const lines = text.split("\n");
                const target = root.currentLayoutName;
                for (const line of lines) {
                    const t = line.trim();
                    if (!t || t.startsWith("!")) continue;
                    const m = t.match(/^\s*(\S+)\s+(.+)$/);
                    if (m && m[2] === target) {
                        root.cachedLayoutCodes[m[2]] = m[1];
                        root.currentLayoutCode = m[1];
                        return;
                    }
                }
            }
        }
    }

    Process {
        id: fetchKbLayout
        command: ["mmsg", "get", "keyboardlayout"]
        stdout: StdioCollector {
            onStreamFinished: {
                try { const j = JSON.parse(text); if (j && j.layout) root._applyLayout(j.layout); }
                catch (e) { console.log("[HyprlandXkb] parse:", e); }
            }
        }
    }

    Process {
        id: watchKbLayout
        command: ["mmsg", "watch", "keyboardlayout"]
        stdout: SplitParser {
            splitMarker: "\n"
            onRead: (line) => {
                if (!line || line.trim().length === 0) return;
                root._kbBackoff = 1000;
                try { const j = JSON.parse(line); if (j && j.layout) root._applyLayout(j.layout); } catch (e) {}
            }
        }
        onExited: (code, status) => { kbRestart.interval = root._kbBackoff; kbRestart.restart(); root._kbBackoff = Math.min(root._kbBackoff * 2, 30000); }
    }
    Timer { id: kbRestart; interval: 1000; onTriggered: { if (WM.compositor === "mango") watchKbLayout.running = true; } }

    // layoutCodes seed: xkb_rules_layout from the Mango config.
    Process {
        id: fetchConfiguredLayouts
        command: ["python3", HyprlandConfig.configuratorScriptPath, "--dump",
                  HyprlandConfig.generalPath, HyprlandConfig.overridesPath]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const flat = JSON.parse(text);
                    const raw = flat["xkb_rules_layout"] ?? "";
                    if (raw) root.layoutCodes = raw.split(",").map(s => s.trim()).filter(s => s.length > 0);
                } catch (e) {}
            }
        }
    }

    Component.onCompleted: {
        if (WM.compositor !== "mango") return;
        fetchKbLayout.running = true;
        fetchConfiguredLayouts.running = true;
        watchKbLayout.running = true;
    }
}
