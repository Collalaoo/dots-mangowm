pragma Singleton
pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Io
import qs.modules.common.functions
import qs.services

/**
 * MangoWM counterpart of HyprlandOptions: reads the mapped flat MangoWM
 * keys from General.conf + Overrides.conf (via mangoconfigurator --dump)
 * and exposes them under their Hyprland-style names. `apply()` routes
 * through HyprlandConfig (persist + `mmsg dispatch setoption`).
 */
Singleton {
    id: root

    // Only keys with a verified MangoWM equivalent (option_defs.c) belong
    // here; unmappable Hyprland keys were removed instead of silently dropped.
    readonly property list<string> keys: [
        "general:allow_tearing",
        "decoration:shadow:enabled", "decoration:shadow:range", "decoration:dim_inactive",
        "decoration:blur:noise", "decoration:blur:vibrancy", "decoration:blur:brightness", "decoration:blur:contrast",
        "input:accel_profile", "input:left_handed",
        "input:kb_variant", "input:kb_options",
        "input:touchpad:tap-to-click", "input:touchpad:tap-and-drag", "input:touchpad:middle_button_emulation",
        "cursor:size", "cursor:inactive_timeout", "cursor:hide_on_key_press",
        "dwindle:preserve_split", "dwindle:smart_split",
        "master:new_status", "master:mfact"
    ]

    // hypr key -> mango key (first match wins; gaps handled separately)
    readonly property var reverseMap: ({
        "animations:enabled": "animations",
        "general:allow_tearing": "allow_tearing",
        "decoration:shadow:enabled": "shadows",
        "decoration:shadow:range": "shadows_size",
        "decoration:dim_inactive": "dim_enable",
        "decoration:blur:noise": "blur_params_noise",
        "decoration:blur:vibrancy": "blur_params_saturation",
        "decoration:blur:brightness": "blur_params_brightness",
        "decoration:blur:contrast": "blur_params_contrast",
        "input:kb_variant": "xkb_rules_variant",
        "input:kb_options": "xkb_rules_options",
        "input:touchpad:tap-to-click": "tap_to_click",
        "input:touchpad:tap-and-drag": "tap_and_drag",
        "input:touchpad:middle_button_emulation": "trackpad_middle_button_emulation",
        "input:accel_profile": "mouse_accel_profile",
        "input:left_handed": "mouse_left_handed",
        "cursor:size": "cursor_size",
        "cursor:inactive_timeout": "cursor_hide_timeout",
        "cursor:hide_on_key_press": "cursor_hide_on_keypress",
        "dwindle:preserve_split": "dwindle_preserve_split",
        "dwindle:smart_split": "dwindle_smart_split",
        "master:new_status": "new_is_master",
        "master:mfact": "default_master_factor"
    })

    property var values: ({})

    function get(key, fallback) {
        const value = root.values[key];
        return value === undefined ? fallback : value;
    }
    function apply(key, value) {
        const next = Object.assign({}, root.values);
        next[key] = value;
        root.values = next;
        let sent = value;
        if (typeof value === "boolean") sent = value ? 1 : 0;
        else if (value === "") sent = "";
        HyprlandConfig.set(key, sent);
    }
    function refresh() { readProc.running = false; readProc.running = true; }

    function _coerce(raw) {
        if (raw === undefined) return raw;
        const s = String(raw);
        if (s === "1" || s === "0") return s === "1";
        const n = Number(s);
        return (s.trim() !== "" && !isNaN(n)) ? n : s;
    }

    Process {
        id: readProc
        command: ["python3", HyprlandConfig.configuratorScriptPath, "--dump",
                  HyprlandConfig.generalPath, HyprlandConfig.overridesPath]
        stdout: StdioCollector {
            onStreamFinished: {
                let flat = {};
                try { flat = JSON.parse(text); } catch (e) { console.log("[HyprlandOptions] dump parse:", e); }
                const next = {};
                for (const hyprKey in root.reverseMap) {
                    const mk = root.reverseMap[hyprKey];
                    if (flat[mk] !== undefined) next[hyprKey] = root._coerce(flat[mk]);
                }
                // gaps read from the horizontal keys
                if (flat["gap_inner_horizontal"] !== undefined) next["general:gaps_in"] = root._coerce(flat["gap_inner_horizontal"]);
                if (flat["gap_outer_horizontal"] !== undefined) next["general:gaps_out"] = root._coerce(flat["gap_outer_horizontal"]);
                root.values = next;
            }
        }
    }
    Component.onCompleted: refresh()
}
