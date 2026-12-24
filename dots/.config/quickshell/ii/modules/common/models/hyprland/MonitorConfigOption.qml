pragma ComponentBehavior: Bound
import QtQml
import QtQuick
import Quickshell
import Quickshell.Io
import qs.services
import qs.modules.common
import qs.modules.common.functions
import "../"

/**
 * MangoWM monitor config model (same interface as the Hyprland one).
 * Source of truth: HyprlandData.monitors (mmsg get all-monitors).
 * Persists `monitor_rule=name:^<name>$,...` lines to ~/.config/mango/Monitors.conf
 * via mangoconfigurator --set-monitor, applies with `mmsg dispatch reload_config`
 * (plus enable/disable_monitor for the disabled toggle).
 */
NestableObject {
    id: root

    property var monitors: []
    property var _pendingChanges: ({})

    readonly property string configuratorScriptPath: Quickshell.shellPath("scripts/mango/mangoconfigurator.py")
    readonly property string monitorsConfPath: FileUtils.trimFileProtocol(`${Directories.config}/mango/Monitors.conf`)
    // Kept for interface compatibility with the Hyprland version.
    readonly property string capsScriptPath: ""
    readonly property string monitorsLuaPath: root.monitorsConfPath

    Component.onCompleted: refresh()

    function refresh() {
        root.monitors = HyprlandData.monitors.map(m => ({
            name: m.name,
            description: m.name,
            width: m.width,
            height: m.height,
            refreshRate: 0,
            x: m.x,
            y: m.y,
            scale: m.scale ?? 1,
            transform: m.transform ?? 0,
            disabled: false,
            availableModes: [`${m.width}x${m.height}@0Hz`],
            currentMode: `${m.width}x${m.height}@0Hz`,
            cm: "auto",
            sdrBrightness: m.sdrBrightness ?? 1.0,
            sdrSaturation: m.sdrSaturation ?? 1.0,
            sdrMinLuminance: m.sdrMinLuminance ?? 0,
            sdrMaxLuminance: m.sdrMaxLuminance ?? 0,
            vrr: m.vrr ?? false,
            bitdepth: null,
            minLuminance: null,
            maxLuminance: null,
            maxAvgLuminance: null,
            hdrSupported: null,
            maxBpc: null
        }));
    }

    Connections {
        target: HyprlandData
        function onMonitorsChanged() { root.refresh(); }
    }

    function updateMonitor(index, changes) {
        let m = root.monitors.slice();
        m[index] = Object.assign({}, m[index], changes);
        root.monitors = m;
        let pending = Object.assign({}, root._pendingChanges);
        pending[index] = Object.assign({}, pending[index] || {}, changes);
        root._pendingChanges = pending;
    }

    function _monitorRuleSpec(m) {
        const parts = m.currentMode ? String(m.currentMode).match(/(\d+)x(\d+)@([\d.]+)Hz/) : null;
        const w = m.width, h = m.height, r = parts ? parts[3] : "0";
        let fields = [`width:${w}`, `height:${h}`];
        if (Number(r) > 0) fields.push(`refresh:${r}`);
        fields.push(`x:${m.x | 0}`, `y:${m.y | 0}`, `scale:${m.scale}`, `rr:${m.transform ?? 0}`, `vrr:${m.vrr ? 1 : 0}`);
        if (m.disabled) fields.push("disable:1");
        if (m.cm === "hdr" || m.cm === "hdredid") {
            fields.push("hdr:1");
            if (m.maxLuminance) fields.push(`hdr_max_lum:${Math.round(m.maxLuminance)}`);
            if (m.maxAvgLuminance) fields.push(`hdr_max_avg_lum:${Math.round(m.maxAvgLuminance)}`);
            if (m.minLuminance) fields.push(`hdr_min_lum:${Math.round(m.minLuminance)}`);
        }
        return fields.join(",");
    }

    function save(index) {
        const m = root.monitors[index];
        if (!m || !m.name) return;
        saveProc.command = ["python3", root.configuratorScriptPath, "--file", root.monitorsConfPath,
                            "--set-monitor", m.name, root._monitorRuleSpec(m)];
        saveProc.running = true;
        let pending = Object.assign({}, root._pendingChanges);
        delete pending[index];
        root._pendingChanges = pending;
    }

    function applyMonitor(m) {
        if (!m || !m.name) return;
        if (m.disabled) HyprlandData.dispatchMango("disable_monitor", m.name);
        else HyprlandData.dispatchMango("enable_monitor", m.name);
        Quickshell.execDetached(["mmsg", "dispatch", "reload_config"]);
    }

    function applyAndSave(index) {
        root.applyMonitor(root.monitors[index]);
        root.save(index);
    }
    function saveHdr(index) { root.save(index); }

    function logicalWidth(m) { return (m.transform === 1 || m.transform === 3) ? m.height : m.width; }
    function logicalHeight(m) { return (m.transform === 1 || m.transform === 3) ? m.width : m.height; }

    Process { id: saveProc }
}
