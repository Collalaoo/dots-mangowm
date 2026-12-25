pragma ComponentBehavior: Bound
import qs.modules.common
import qs.modules.common.functions
import qs.modules.common.widgets
import qs.services
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

// MangoWM layout + keymode badge (port of x0d7x/mangowm-status).
// Click opens the layout picker; scroll cycles core layouts.
MouseArea {
    id: root
    property color contentColor: Appearance.colors.colOnLayer1
    property bool contentColorOverridden: false
    signal styleEditorRequested()

    property bool vertical: false
    property bool isMaterial: Config.options.bar.cornerStyle === 3 || Config.options.bar.cornerStyle === 4

    readonly property var statusOpts: Config.options.bar.mangowmStatus
    readonly property bool isDefaultMode: MangowmStatus.keymode === "default"
    readonly property bool showBadge: (statusOpts?.enable ?? true)
        && (WM.compositor === "mango" || WM.compositor === "unknown")
        && !((statusOpts?.hideOnDefault ?? false) && root.isDefaultMode)

    visible: root.showBadge
    hoverEnabled: !Config.options.bar.tooltips.clickToShow
    acceptedButtons: Qt.LeftButton | Qt.RightButton
    cursorShape: Qt.PointingHandCursor
    implicitWidth: vertical
        ? Appearance.sizes.verticalBarWidth
        : Math.max(contentLoader.item?.implicitWidth ?? 0, Appearance.font.pixelSize.larger) + 8
    implicitHeight: vertical
        ? Math.max(contentLoader.item?.implicitHeight ?? 0, Appearance.font.pixelSize.larger)
        : Appearance.sizes.barHeight

    onClicked: mouse => {
        if (mouse.button === Qt.LeftButton) {
            MangowmStatus.refresh();
            if (layoutPicker.visible) layoutPicker.close();
            else layoutPicker.open();
        }
    }

    onPressAndHold: mouse => {
        if (mouse.button === Qt.RightButton) root.styleEditorRequested();
    }

    onWheel: wheel => {
        const dx = wheel.angleDelta.x || wheel.angleDelta.y
            || wheel.pixelDelta.x || wheel.pixelDelta.y;
        if (dx === 0) return;
        MangowmStatus.cycle(dx > 0 ? 1 : -1);
        wheel.accepted = true;
    }

    StyledToolTip {
        extraVisibleCondition: root.containsMouse
        text: Translation.tr("Layout: %1 (%2) | Mode: %3")
            .arg(MangowmStatus.layoutName)
            .arg(MangowmStatus.layoutCode)
            .arg(MangowmStatus.keymode)
    }

    Loader {
        id: contentLoader
        anchors.centerIn: parent
        sourceComponent: root.vertical ? columnContent : rowContent
    }

    Component {
        id: rowContent
        RowLayout {
            spacing: 4

            MaterialSymbol {
                Layout.alignment: Qt.AlignVCenter
                text: MangowmStatus.layoutGlyph
                iconSize: Appearance.font.pixelSize.larger
                color: root.isMaterial
                    ? Appearance.colors.colOnPrimaryContainer
                    : root.contentColor
            }

            StyledText {
                Layout.alignment: Qt.AlignVCenter
                font.pixelSize: Appearance.font.pixelSize.small
                font.features: { "tnum": 1 }
                color: root.isMaterial
                    ? Appearance.colors.colOnPrimaryContainer
                    : root.contentColor
                text: MangowmStatus.layoutLetter
                    + ((root.statusOpts?.showText ?? true) && !root.isDefaultMode
                        ? ` [${MangowmStatus.keymode}]` : "")
            }
        }
    }

    Component {
        id: columnContent
        ColumnLayout {
            spacing: 0

            MaterialSymbol {
                Layout.alignment: Qt.AlignHCenter
                text: MangowmStatus.layoutGlyph
                iconSize: Appearance.font.pixelSize.larger
                color: root.isMaterial
                    ? Appearance.colors.colOnPrimaryContainer
                    : root.contentColor
            }

            StyledText {
                Layout.alignment: Qt.AlignHCenter
                font.pixelSize: Appearance.font.pixelSize.small
                color: root.isMaterial
                    ? Appearance.colors.colOnPrimaryContainer
                    : root.contentColor
                text: MangowmStatus.layoutLetter
                    + ((root.statusOpts?.showText ?? true) && !root.isDefaultMode
                        ? ` [${MangowmStatus.keymode}]` : "")
            }
        }
    }

    // Layout picker (all 14 MangoWM layouts, current highlighted).
    Popup {
        id: layoutPicker
        width: 300
        height: 440
        modal: true
        padding: 0
        x: Math.max(0, (root.width - width) / 2)
        y: Config.options.bar.bottom ? -height - 8 : root.height + 8

        background: Rectangle {
            color: Appearance.colors.colBackgroundSurfaceContainer
            radius: Appearance.rounding.large
        }

        contentItem: ColumnLayout {
            anchors.fill: parent
            anchors.margins: Appearance.sizes.elevationMargin
            spacing: 6

            StyledText {
                text: Translation.tr("MangoWM layout")
                color: Appearance.colors.colOnLayer1
                font.pixelSize: Appearance.font.pixelSize.normal
                font.bold: true
            }

            Flickable {
                Layout.fillWidth: true
                Layout.fillHeight: true
                contentHeight: pickerColumn.implicitHeight
                clip: true
                boundsBehavior: Flickable.StopAtBounds

                ColumnLayout {
                    id: pickerColumn
                    width: parent.width
                    spacing: 2

                    Repeater {
                        model: MangowmStatus.layoutOrder

                        delegate: Rectangle {
                            required property string modelData
                            readonly property var meta: MangowmStatus.layoutMeta[modelData]
                            readonly property bool isCurrent: MangowmStatus.layoutCode === modelData
                            Layout.fillWidth: true
                            implicitHeight: 38
                            radius: Appearance.rounding.small
                            color: isCurrent
                                ? ColorUtils.transparentize(Appearance.colors.colSecondary, 0.3)
                                : Appearance.colors.colLayer1

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 10
                                anchors.rightMargin: 10
                                spacing: 10

                                MaterialSymbol {
                                    text: parent.parent.meta?.glyph ?? ""
                                    iconSize: Appearance.font.pixelSize.large
                                    color: parent.parent.isCurrent
                                        ? Appearance.colors.colOnSecondary
                                        : Appearance.colors.colOnLayer1
                                }

                                StyledText {
                                    Layout.fillWidth: true
                                    text: `${parent.parent.meta?.letter ?? ""} — ${parent.parent.meta?.name ?? parent.parent.modelData}`
                                    color: parent.parent.isCurrent
                                        ? Appearance.colors.colOnSecondary
                                        : Appearance.colors.colOnLayer1
                                    font.pixelSize: Appearance.font.pixelSize.small
                                }

                                MaterialSymbol {
                                    visible: parent.parent.isCurrent
                                    text: "check"
                                    iconSize: Appearance.font.pixelSize.large
                                    color: Appearance.colors.colOnSecondary
                                }
                            }

                            MouseArea {
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    MangowmStatus.setLayoutByCode(parent.modelData);
                                    layoutPicker.close();
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
