pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import qs.modules.common
import qs.services

/**
 * Live MangoWM tiling-layout + keymode status.
 * Port of x0d7x/mangowm-status (Noctalia plugin) to this Quickshell shell:
 * layout comes from HyprlandData (mmsg all-monitors/all-tags streams),
 * keymode from a dedicated `mmsg watch keymode` stream (no poll fallback).
 * Layout switching uses `mmsg dispatch setlayout,<name>`.
 */
Singleton {
    id: root

    // code -> display meta. Code is Mango's layout symbol; letter is the
    // one-letter badge text (CT -> C, VS -> V, ... like upstream).
    // Fallback until `mmsg get layouts` loads (symbol+name from mango).
    property var layoutMeta: ({
        "T":  { name: "tile",              letter: "T", glyph: "view_column_2" },
        "S":  { name: "scroller",          letter: "S", glyph: "menu" },
        "G":  { name: "grid",              letter: "G", glyph: "dashboard" },
        "M":  { name: "monocle",           letter: "M", glyph: "web_asset" },
        "K":  { name: "deck",              letter: "K", glyph: "layers" },
        "CT": { name: "center_tile",       letter: "C", glyph: "center_focus_strong" },
        "RT": { name: "right_tile",        letter: "R", glyph: "dock_to_right" },
        "DW": { name: "dwindle",           letter: "D", glyph: "call_split" },
        "F":  { name: "fair",              letter: "F", glyph: "grid_view" },
        "VS": { name: "vertical_scroller", letter: "V", glyph: "swap_vert" },
        "VT": { name: "vertical_tile",     letter: "V", glyph: "view_column" },
        "VG": { name: "vertical_grid",     letter: "G", glyph: "dashboard" },
        "VK": { name: "vertical_deck",     letter: "K", glyph: "layers" },
        "VF": { name: "vertical_fair",     letter: "F", glyph: "grid_view" }
    })
    // Picker order (all 14) and scroll-cycling order (core layouts).
    property var layoutOrder: ["T", "S", "G", "M", "K", "CT", "RT", "DW", "F", "VS", "VT", "VG", "VK", "VF"]
    readonly property list<string> coreOrder: ["T", "S", "G", "M", "K", "CT", "RT", "DW", "F"]

    property string layoutCode: "T"
    property string keymode: "default"
    readonly property var currentMeta: layoutMeta[layoutCode] ?? layoutMeta["T"]
    readonly property string layoutName: currentMeta.name
    readonly property string layoutLetter: currentMeta.letter
    readonly property string layoutGlyph: currentMeta.glyph

    property bool _initialized: false
    property bool _layoutInitialized: false
    property string _pendingLayoutCode: ""

    signal layoutSwitched()

    function _enabled() {
        return Config.options?.bar?.mangowmStatus?.enable ?? true;
    }
    function _isMango() {
        return WM.compositor === "mango";
    }
    property int _keymodeBackoff: 1000

    function _applyLayoutCode(code) {
        if (!code || !layoutMeta[code]) return;
        if (!root._layoutInitialized) {
            root._layoutInitialized = true;
            if (code !== root.layoutCode) root.layoutCode = code;
            root._pendingLayoutCode = "";
            return;
        }
        if (code === root.layoutCode) {
            if (root._pendingLayoutCode === code) root._pendingLayoutCode = "";
            return;
        }
        if (root._pendingLayoutCode !== "") {
            if (code === root._pendingLayoutCode) {
                // Only emission site: confirmation of a user setlayout.
                root.layoutCode = code;
                root._pendingLayoutCode = "";
                root.layoutSwitched();
            } else {
                root.layoutCode = code; // stale/intermediate while pending: silent
            }
            return;
        }
        root.layoutCode = code; // tag/monitor/external change: silent
    }

    function _deriveLayout() {
        const m = HyprlandData.focusedMonitor;
        let code = m?.layoutSymbol ?? "";
        if (!code || !layoutMeta[code]) {
            const ws = HyprlandData.activeWorkspace;
            code = ws?.layout ?? "";
        }
        root._applyLayoutCode(code);
    }

    function _applyKeymode(mode, notify) {
        if (!mode || mode === root.keymode) return;
        const first = !root._initialized;
        root.keymode = mode;
        root._initialized = true;
        if (!first && notify && (Config.options?.bar?.mangowmStatus?.notifyOnChange ?? true)) {
            Quickshell.execDetached(["notify-send",
                Translation.tr("Keymode changed"), mode, "-a", "Shell"]);
        }
    }

    function refresh() {
        if (!_isMango()) return;
        HyprlandData.updateMonitors();
        root._deriveLayout();
        getKeymode.running = false;
        getKeymode.running = true;
    }

    function setLayoutByCode(code) {
        if (!_isMango()) return;
        const meta = layoutMeta[code];
        if (!meta) return;
        HyprlandData.dispatchMango("setlayout", meta.name);
        // No optimistic apply/emit: HyprlandData streams confirm, then
        // _applyLayoutCode emits layoutSwitched from this pending path only.
        if (code !== root.layoutCode && root._layoutInitialized) {
            root._pendingLayoutCode = code;
            pendingLayoutClear.restart();
        }
    }

    function cycle(steps) {
        if (!_isMango()) return;
        const n = coreOrder.length;
        let idx = coreOrder.indexOf(root.layoutCode);
        // Non-core (vertical) start: forward wraps to first core, backward
        // steps to last core (verticals sit after the core block).
        if (idx < 0) idx = steps >= 0 ? -1 : 0;
        idx = ((idx + steps) % n + n) % n;
        setLayoutByCode(coreOrder[idx]);
    }

    Connections {
        target: HyprlandData
        function onMonitorsChanged() { root._deriveLayout(); }
        function onWorkspacesChanged() { root._deriveLayout(); }
        function onFocusedWorkspaceChanged(id) { root._deriveLayout(); }
        function onFocusedMonitorChanged() { root._deriveLayout(); }
    }

    Process {
        id: getLayouts
        command: ["mmsg", "get", "layouts"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const j = JSON.parse(text);
                    const arr = j.layouts ?? [];
                    if (arr.length === 0) return;
                    const next = Object.assign({}, root.layoutMeta);
                    const order = [];
                    for (const e of arr) {
                        if (!e.symbol) continue;
                        order.push(e.symbol);
                        const prev = next[e.symbol];
                        next[e.symbol] = { name: e.name ?? prev?.name ?? e.symbol, letter: prev?.letter ?? e.symbol.charAt(0), glyph: prev?.glyph ?? "dashboard" };
                    }
                    root.layoutMeta = next;
                    if (order.length > 0) root.layoutOrder = order;
                    root._deriveLayout();
                } catch (e) { console.log("[MangowmStatus] layouts parse:", e); }
            }
        }
    }

    Process {
        id: getKeymode
        command: ["mmsg", "get", "keymode"]
        stdout: StdioCollector {
            onStreamFinished: {
                try { const j = JSON.parse(text); if (j && j.keymode) root._applyKeymode(j.keymode, false); }
                catch (e) { console.log("[MangowmStatus] keymode parse:", e); }
            }
        }
    }

    Process {
        id: watchKeymode
        command: ["mmsg", "watch", "keymode"]
        stdout: SplitParser {
            splitMarker: "\n"
            onRead: (line) => {
                if (!line || line.trim().length === 0) return;
                root._keymodeBackoff = 1000;
                try { const j = JSON.parse(line); if (j && j.keymode) root._applyKeymode(j.keymode, true); } catch (e) {}
            }
        }
        onExited: (code, status) => { keymodeRestart.interval = root._keymodeBackoff; keymodeRestart.restart(); root._keymodeBackoff = Math.min(root._keymodeBackoff * 2, 30000); }
    }
    Timer { id: keymodeRestart; interval: 1000; onTriggered: { if (root._isMango()) watchKeymode.running = true; } }

    // Clears a pending user-requested layout if confirmation never arrives
    // (e.g. overridden by an external change during the pending window).
    Timer {
        id: pendingLayoutClear
        interval: 2000
        onTriggered: root._pendingLayoutCode = ""
    }

    IpcHandler {
        target: "mangowmStatus"

        function refresh(): void { root.refresh(); }
        function cycle(): void { root.cycle(1); }
        function setLayout(code: string): void { root.setLayoutByCode(code); }
        function getStatus(): string {
            return JSON.stringify({
                layout: root.layoutCode,
                layout_name: root.layoutName,
                keymode: root.keymode
            });
        }
    }

    Component.onCompleted: {
        if (!_isMango()) return;
        root._deriveLayout();
        getLayouts.running = true;
        getKeymode.running = true;
        watchKeymode.running = true;
    }
}
