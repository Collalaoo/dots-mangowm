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
    readonly property bool fetching: false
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
        root.set = v !== undefined;
        if (v !== undefined) root.value = v;
    }
    function fetch() {
        HyprlandOptions.refresh();
        root._syncFromOptions();
    }
    function setValue(newValue) {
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
