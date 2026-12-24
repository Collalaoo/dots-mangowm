pragma ComponentBehavior: Bound
import qs.services
import qs.modules.common
import qs.modules.common.widgets
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io

Item {
    id: root

    property string currentLayout: "tile"
    property bool cycleOnClick: false

    signal layoutChanged(string layout)

    // MangoWM layout names (mmsg dispatch setlayout,<name>); symbols from
    // `mmsg get layouts` are mapped back to names for display.
    readonly property var layouts: [
        { id: "tile",             label: "Tile",      icon: "⊞" },
        { id: "scroller",         label: "Scroller",  icon: "⊟" },
        { id: "grid",             label: "Grid",      icon: "⊞" },
        { id: "monocle",          label: "Monocle",   icon: "⊡" },
        { id: "deck",             label: "Deck",      icon: "⊞" },
        { id: "center_tile",      label: "Center",    icon: "⊟" },
        { id: "right_tile",       label: "Right",     icon: "⊞" },
        { id: "vertical_scroller", label: "VScroll",  icon: "⊡" },
        { id: "vertical_tile",    label: "VTile",     icon: "⊞" },
        { id: "vertical_grid",    label: "VGrid",     icon: "⊞" },
        { id: "vertical_deck",    label: "VDeck",     icon: "⊡" },
        { id: "dwindle",          label: "Dwindle",   icon: "⟳" },
        { id: "fair",             label: "Fair",      icon: "⊕" },
        { id: "vertical_fair",    label: "VFair",     icon: "⊕" },
    ]
    readonly property var symbolToName: ({
        "T": "tile", "S": "scroller", "G": "grid", "M": "monocle", "K": "deck",
        "CT": "center_tile", "RT": "right_tile", "VS": "vertical_scroller",
        "VT": "vertical_tile", "VG": "vertical_grid", "VK": "vertical_deck",
        "DW": "dwindle", "F": "fair", "VF": "vertical_fair"
    })

    function fetchLayout() {
        const m = HyprlandData.focusedMonitor;
        if (!m) return;
        const id = root.symbolToName[m.layoutSymbol] ?? m.layout ?? root.currentLayout;
        if (id && id !== root.currentLayout) {
            root.currentLayout = id;
            root.layoutChanged(id);
        }
    }

    Connections {
        target: HyprlandData
        function onMonitorsChanged() { root.fetchLayout(); }
        function onWorkspacesChanged() { root.fetchLayout(); }
    }
    Component.onCompleted: fetchLayout()

    function switchTo(layoutId) {
        HyprlandData.dispatchMango("setlayout", layoutId);
        root.currentLayout = layoutId;
        root.layoutChanged(layoutId);
    }

    function cycle() {
        var ids = layouts.map(function(l) { return l.id })
        var idx = ids.indexOf(root.currentLayout)
        if (idx < 0) idx = 0
        var next = (idx + 1) % ids.length
        switchTo(ids[next])
    }

    RowLayout {
        anchors.fill: parent
        spacing: 4

        StyledText {
            text: {
                for (var i = 0; i < root.layouts.length; i++) {
                    if (root.layouts[i].id == root.currentLayout)
                        return root.layouts[i].icon + " " + root.layouts[i].label
                }
                return root.currentLayout
            }
            color: Appearance.colors.colOnLayer1
            font.pixelSize: Appearance.font.pixelSize.small
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea {
            anchors.fill: parent
            onClicked: {
                if (root.cycleOnClick) {
                    root.cycle()
                } else {
                    layoutPanel.toggle()
                }
            }
        }
    }

    Popup {
        id: layoutPanel
        width: 280
        height: 420
        modal: true

        background: Rectangle {
            color: Appearance.colors.colBackgroundSurfaceContainer
            radius: Appearance.rounding.large
        }

        contentItem: ColumnLayout {
            anchors.fill: parent
            anchors.margins: Appearance.sizes.elevationMargin
            spacing: 8

            StyledText {
                text: Translation.tr("Layouts")
                color: Appearance.colors.colOnLayer1
                font.pixelSize: Appearance.font.pixelSize.medium
                font.bold: true
            }

            Flow {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 8

                Repeater {
                    model: root.layouts

                    delegate: Rectangle {
                        id: layoutDelegate
                        required property var modelData
                        width: (layoutPanel.width - Appearance.sizes.elevationMargin * 2 - 16) / 3
                        height: 72
                        radius: Appearance.rounding.medium
                        color: modelData.id == root.currentLayout
                            ? ColorUtils.transparentize(Appearance.colors.colSecondary, 0.3)
                            : Appearance.colors.colLayer1

                        ColumnLayout {
                            anchors.centerIn: parent
                            spacing: 4

                            StyledText {
                                text: layoutDelegate.modelData.icon
                                color: modelData.id == root.currentLayout
                                    ? Appearance.colors.colOnSecondary
                                    : Appearance.colors.colOnLayer1
                                font.pixelSize: 24
                                anchors.horizontalCenter: parent.horizontalCenter
                            }

                            StyledText {
                                text: layoutDelegate.modelData.label
                                color: Appearance.colors.colSubtext
                                font.pixelSize: Appearance.font.pixelSize.smallest
                                anchors.horizontalCenter: parent.horizontalCenter
                            }
                        }

                        MouseArea {
                            anchors.fill: parent
                            hoverEnabled: true
                            onEntered: layoutDelegate.color = modelData.id == root.currentLayout
                                ? ColorUtils.transparentize(Appearance.colors.colSecondary, 0.4)
                                : Appearance.colors.colLayer1Hover
                            onExited: layoutDelegate.color = modelData.id == root.currentLayout
                                ? ColorUtils.transparentize(Appearance.colors.colSecondary, 0.3)
                                : Appearance.colors.colLayer1
                            onClicked: root.switchTo(layoutDelegate.modelData.id)
                        }
                    }
                }
            }
        }
    }
}
