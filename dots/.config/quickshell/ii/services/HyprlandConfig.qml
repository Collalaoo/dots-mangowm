pragma Singleton
pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Io
import qs.modules.common
import qs.modules.common.functions
import qs.services

/**
 * MangoWM counterpart of the Hyprland config writer.
 * Hyprland-style keys ("decoration:blur:enabled", "general:gaps_in", ...)
 * are translated to flat MangoWM keys and persisted in
 * ~/.config/mango/Overrides.conf (sourced last by config.conf), then applied
 * live with `mmsg dispatch setoption,<key>,<value>`.
 * Keys with no MangoWM equivalent are kept as comments in Overrides.conf
 * via mangoconfigurator (stored under a `qs_noop_<n>` key is avoided: they
 * are simply dropped and logged, documented in README).
 */
Singleton {
    id: root
    signal reloaded()

    readonly property string mangoDir: FileUtils.trimFileProtocol(`${Directories.config}/mango`)
    readonly property string overridesPath: `${root.mangoDir}/Overrides.conf`
    readonly property string generalPath: `${root.mangoDir}/General.conf`
    readonly property string configuratorScriptPath: Quickshell.shellPath("scripts/mango/mangoconfigurator.py")
    // Back-compat name used by the settings animations page.
    readonly property string animOverridesPath: root.overridesPath

    // hypr key -> list of [mangoKey, transform?]
    readonly property var keyMap: ({
        "decoration:rounding": [["border_radius", null]],
        "decoration:blur:enabled": [["blur", "bool01"]],
        "decoration:blur:size": [["blur_params_radius", null]],
        "decoration:blur:passes": [["blur_params_num_passes", null]],
        "decoration:blur:noise": [["blur_params_noise", null]],
        "decoration:blur:brightness": [["blur_params_brightness", null]],
        "decoration:blur:contrast": [["blur_params_contrast", null]],
        "decoration:blur:vibrancy": [["blur_params_saturation", null]],
        "decoration:active_opacity": [["focused_opacity", null]],
        "decoration:inactive_opacity": [["unfocused_opacity", null]],
        "decoration:shadow:enabled": [["shadows", "bool01"]],
        "decoration:shadow:range": [["shadows_size", null]],
        "decoration:dim_inactive": [["dim_enable", "bool01"]],
        "general:border_size": [["border_px", null]],
        "general:gaps_in": [["gap_inner_horizontal", null], ["gap_inner_vertical", null]],
        "general:gaps_out": [["gap_outer_horizontal", null], ["gap_outer_vertical", null]],
        "general:col:active_border": [["focus_color", "hyprColor"]],
        "general:col:inactive_border": [["border_color", "hyprColor"]],
        "general:layout": [], // per-tag via setlayout dispatch, not a setoption
        "general:allow_tearing": [["allow_tearing", "bool01"]],
        "input:kb_layout": [["xkb_rules_layout", null]],
        "input:kb_variant": [["xkb_rules_variant", null]],
        "input:kb_options": [["xkb_rules_options", null]],
        "input:numlock_by_default": [["numlock_on", "bool01"]],
        "input:repeat_delay": [["repeat_delay", null]],
        "input:repeat_rate": [["repeat_rate", null]],
        "input:follow_mouse": [["sloppy_focus", "bool01"]],
        "input:touchpad:natural_scroll": [["trackpad_natural_scrolling", "bool01"]],
        "input:touchpad:disable_while_typing": [["trackpad_disable_while_typing", "bool01"]],
        "input:touchpad:clickfinger_behavior": [["tap_to_click", "bool01"]],
        "input:touchpad:tap-to-click": [["tap_to_click", "bool01"]],
        "input:touchpad:tap-and-drag": [["tap_and_drag", "bool01"]],
        "input:touchpad:drag_lock": [["drag_lock", "bool01"]],
        "misc:focus_on_activate": [["focus_on_activate", "bool01"]],
        "misc:middle_click_paste": [], // no MangoWM equivalent
        "cursor:size": [["cursor_size", null]],
        "animations:enabled": [["animations", "bool01"]],
        "dwindle:preserve_split": [["dwindle_preserve_split", "bool01"]],
        "dwindle:smart_split": [["dwindle_smart_split", "bool01"]],
        "master:mfact": [["default_master_factor", null]],
        "master:new_status": [["new_is_master", "bool01"]]
    })

    function _transform(kind, value) {
        if (kind === "bool01") return (value === true || value === 1 || value === "1" || value === "true") ? "1" : "0";
        if (kind === "hyprColor") return root.toMangoColor(String(value));
        return String(value);
    }
    function toMangoColor(hyprRgba) {
        const m = String(hyprRgba).match(/rgba\(([0-9a-fA-F]{8})\)/);
        return m ? "0x" + m[1] : String(hyprRgba);
    }
    function toHyprColor(color, opacity) {
        const c = Qt.color(color);
        const hex = v => Math.round(Math.max(0, Math.min(1, v)) * 255).toString(16).padStart(2, "0");
        return `rgba(${hex(c.r)}${hex(c.g)}${hex(c.b)}${hex(opacity)})`;
    }

    function _safe(v) { return /^[A-Za-z0-9_.,:+\-x\/]+$/.test(String(v)); }
    function _applyLive(mangoKey, mangoValue) {
        if (!/^[A-Za-z0-9_]+$/.test(mangoKey) || !_safe(mangoValue)) return;
        if (String(mangoValue).indexOf(",") >= 0) return; // dispatch is comma-tokenized; persist+reload covers it
        Quickshell.execDetached(["mmsg", "dispatch", `setoption,${mangoKey},${mangoValue}`]);
    }

    readonly property string borderActiveKey: "general:col:active_border"
    readonly property string borderInactiveKey: "general:col:inactive_border"

    function set(key, value) { root.setMany({ [key]: value }); }
    function setMany(entries) {
        const mangoSets = {};
        const layouts = [];
        for (const hyprKey in entries) {
            const mapped = root.keyMap[hyprKey];
            if (hyprKey === "general:layout") { layouts.push(String(entries[hyprKey])); continue; }
            if (!mapped) continue; // no MangoWM equivalent: drop (see header)
            for (const pair of mapped) {
                const v = root._transform(pair[1], entries[hyprKey]);
                if (!_safe(v)) continue;
                mangoSets[pair[0]] = v;
                _applyLive(pair[0], v);
            }
        }
        for (const l of layouts) {
            if (/^[a-z_]+$/.test(l)) Quickshell.execDetached(["mmsg", "dispatch", `setlayout,${l}`]);
        }
        if (Object.keys(mangoSets).length > 0) {
            let args = ["python3", root.configuratorScriptPath, "--file", root.overridesPath];
            let anyComma = false;
            for (const k in mangoSets) {
                args.push("--set", k, mangoSets[k]);
                if (String(mangoSets[k]).indexOf(",") >= 0) anyComma = true;
            }
            if (anyComma) {
                // Comma-valued options can't be live-applied via mmsg (dispatch is comma-tokenized);
                // persist then reload. Chain to avoid racing the write.
                const shellCmd = args.map(a => "'" + String(a).replace(/'/g, "'\\''") + "'").join(" ") + " && mmsg dispatch reload_config";
                Quickshell.execDetached(["bash", "-c", shellCmd]);
            } else {
                Quickshell.execDetached(args);
            }
        }
        root.reloaded();
    }
    function reset(key) { root.resetMany([key]); }
    function resetMany(keys) {
        let rm = [];
        for (const hyprKey of keys) {
            const mapped = root.keyMap[hyprKey];
            if (!mapped) continue;
            for (const pair of mapped) rm.push(pair[0]);
        }
        if (rm.length > 0) {
            let args = ["python3", root.configuratorScriptPath, "--file", root.overridesPath];
            for (const k of rm) args.push("--reset", k);
            // reload restores defaults from General.conf for removed keys; chain to avoid racing the write.
            const shellCmd = args.map(a => "'" + String(a).replace(/'/g, "'\\''") + "'").join(" ") + " && mmsg dispatch reload_config";
            Quickshell.execDetached(["bash", "-c", shellCmd]);
        }
        root.reloaded();
    }

    // Idle: MangoWM has no hypridle; drive swayidle directly.
    function setIdle(lock, screenOff, suspend) {
        const mins = v => Math.max(0, Math.round(Number(v) || 0));
        const l = mins(lock), s = mins(screenOff), su = mins(suspend);
        let parts = ["pkill -x swayidle; sleep 0.2; setsid -f swayidle -w"];
        if (l > 0) parts.push(`timeout ${l} 'loginctl lock-session'`);
        if (s > 0) parts.push(`timeout ${s} 'mmsg dispatch sleep_toggle_monitor,all'`);
        if (su > 0) parts.push(`timeout ${su} 'systemctl suspend || loginctl suspend'`);
        parts.push("before-sleep 'loginctl lock-session'");
        Quickshell.execDetached(["bash", "-c", parts.join(" ")]);
    }

    function setAnimPreset(preset) {
        const args = ["python3", root.configuratorScriptPath,
            "--anim-preset", String(preset), "--anim-file", root.animOverridesPath];
        // Chain to avoid racing the write.
        const shellCmd = args.map(a => "'" + String(a).replace(/'/g, "'\\''") + "'").join(" ") + " && mmsg dispatch reload_config";
        Quickshell.execDetached(["bash", "-c", shellCmd]);
    }

    function borderColorEntries() {
        const opts = Config.options?.hyprland?.general?.borderColor;
        if (!Config.ready || !opts?.enable) return ({});
        let entries = ({});
        entries[root.borderActiveKey] = root.toHyprColor(Appearance.getColorFromName(opts.activeRole), opts.activeOpacity);
        entries[root.borderInactiveKey] = root.toHyprColor(Appearance.getColorFromName(opts.inactiveRole), opts.inactiveOpacity);
        return entries;
    }
    function applyBorderColors() {
        const entries = root.borderColorEntries();
        if (Object.keys(entries).length > 0) root.setMany(entries);
    }
    function resetBorderColors() {
        root.resetMany([root.borderActiveKey, root.borderInactiveKey]);
    }

    Connections {
        target: Config
        function onReadyChanged() { if (Config.ready) root.applyBorderColors(); }
    }
}
