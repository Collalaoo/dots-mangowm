pragma ComponentBehavior: Bound
import QtQml
import QtQuick
import Quickshell.Io
import qs.services
import "../"

/**
 * MangoWM-backed config option accessor. Reads through MangoOptions
 * (mango flat config dump) and writes through MangoConfig.
 */
NestableObject {
    id: root

    required property string key
    property bool fetching: false
    property bool set: false
    property var value: undefined

    Component.onCompleted: root.fetch()

    Connections {
        target: MangoConfig
        function onReloaded() { root.fetch(); }
    }
    Connections {
        target: MangoOptions
        function onValuesChanged() { root._syncFromOptions(); }
    }

    function _syncFromOptions() {
        const v = MangoOptions.values[root.key];
        root.fetching = false;
        root.set = v !== undefined;
        if (v !== undefined) root.value = v;
    }
    function fetch() {
        root.fetching = true;
        MangoOptions.refresh();
        // Sync now only from already-loaded values; otherwise fetching
        // stays true until MangoOptions.values changes.
        if (MangoOptions.values[root.key] !== undefined) root._syncFromOptions();
    }
    function setValue(newValue) {
        // Surface failure instead of optimistic-then-silent: unmapped keys
        // are dropped (and logged) by MangoConfig, so revert here.
        const mapped = MangoConfig.keyMap[root.key];
        if (mapped === undefined || mapped.length === 0) {
            console.log("[MangoConfigOption] no MangoWM mapping for", root.key, "- value not applied");
            return;
        }
        root.value = newValue;
        root.set = true;
        MangoConfig.set(root.key, newValue);
    }
    function reset() {
        root.set = false;
        MangoConfig.reset(root.key);
        root.fetch();
    }
}
