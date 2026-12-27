pragma ComponentBehavior: Bound
import QtQml
import QtQuick
import Quickshell.Io
import qs.services
import "../"

/**
 * MangoWM-backed config option accessor. Reads through HyprlandOptions
 * (mango flat config dump) and writes through HyprlandConfig.
 */
NestableObject {
    id: root

    required property string key
    property bool fetching: false
    property bool set: false
    property var value: undefined

    Component.onCompleted: root.fetch()

    Connections {
        target: HyprlandConfig
        function onReloaded() { root.fetch(); }
    }
    Connections {
        target: HyprlandOptions
        function onValuesChanged() { root._syncFromOptions(); }
    }

    function _syncFromOptions() {
        const v = HyprlandOptions.values[root.key];
        root.fetching = false;
        root.set = v !== undefined;
        if (v !== undefined) root.value = v;
    }
    function fetch() {
        root.fetching = true;
        HyprlandOptions.refresh();
        // Sync now only from already-loaded values; otherwise fetching
        // stays true until HyprlandOptions.values changes.
        if (HyprlandOptions.values[root.key] !== undefined) root._syncFromOptions();
    }
    function setValue(newValue) {
        // Surface failure instead of optimistic-then-silent: unmapped keys
        // are dropped (and logged) by HyprlandConfig, so revert here.
        const mapped = HyprlandConfig.keyMap[root.key];
        if (mapped === undefined || mapped.length === 0) {
            console.log("[HyprlandConfigOption] no MangoWM mapping for", root.key, "- value not applied");
            return;
        }
        root.value = newValue;
        root.set = true;
        HyprlandConfig.set(root.key, newValue);
    }
    function reset() {
        root.set = false;
        HyprlandConfig.reset(root.key);
        root.fetch();
    }
}
