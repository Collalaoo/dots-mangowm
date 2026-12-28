pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.services

Singleton {
    id: root
    property var layers: ({})
    property real barZone: 0
    property string barEdge: "top"
    property real dockZone: 0
    property string dockEdge: "bottom"
    readonly property real topZone: (barEdge === "top" ? barZone : 0) + (dockEdge === "top" ? dockZone : 0)
    readonly property real bottomZone: (barEdge === "bottom" ? barZone : 0) + (dockEdge === "bottom" ? dockZone : 0)
    readonly property real leftZone: (barEdge === "left" ? barZone : 0) + (dockEdge === "left" ? dockZone : 0)
    readonly property real rightZone: (barEdge === "right" ? barZone : 0) + (dockEdge === "right" ? dockZone : 0)

    function refresh() {
        debounce.restart()
    }

    Timer {
        id: debounce
        interval: 40
        onTriggered: MangoData.updateLayers()
    }

    // Layers come from MangoData (mmsg get all-layers, hyprctl-shaped).
    Connections {
        target: MangoData
        function onLayersChanged() { root.layers = MangoData.layers; }
    }
    Component.onCompleted: { root.layers = MangoData.layers; MangoData.updateLayers(); }
}
