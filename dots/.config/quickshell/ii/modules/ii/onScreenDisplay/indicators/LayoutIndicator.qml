import qs.modules.common
import qs.modules.common.widgets
import qs.services
import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets

Item {
    id: root

    implicitWidth: Appearance.sizes.osdWidth + 4 * Appearance.sizes.elevationMargin + 80
    implicitHeight: valueIndicator.implicitHeight + 2 * Appearance.sizes.elevationMargin

    Rectangle {
        id: valueIndicator
        anchors {
            fill: parent
            margins: Appearance.sizes.elevationMargin
        }
        radius: Appearance.rounding.full
        color: Appearance.colors.colUiBackground
        implicitWidth: valueRow.implicitWidth
        implicitHeight: valueRow.implicitHeight

        WindowGlass {
            id: glass
            anchors.fill: parent
            glassEnabled: (valueIndicator?.color.a ?? 0) > 0
            cardRadius: valueIndicator.radius
            tint: valueIndicator.color
        }

        RowLayout {
            id: valueRow
            anchors.fill: parent
            anchors.margins: 6
            spacing: 8

            Rectangle {
                id: iconBg
                Layout.fillHeight: true
                Layout.alignment: Qt.AlignVCenter
                width: 40
                radius: height / 2
                color: Appearance.colors.colSecondaryContainer

                MaterialSymbol {
                    anchors.centerIn: parent
                    color: Appearance.colors.colOnSecondaryContainer
                    renderType: Text.QtRendering
                    text: MangowmStatus.layoutGlyph
                    iconSize: 25
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.alignment: Qt.AlignVCenter
                spacing: 0

                StyledText {
                    Layout.fillWidth: true
                    color: Appearance.colors.colSubtext
                    font.pixelSize: Appearance.font.pixelSize.smaller
                    text: Translation.tr("Layout")
                }

                StyledText {
                    Layout.fillWidth: true
                    color: Appearance.colors.colOnLayer0
                    font.pixelSize: Appearance.font.pixelSize.normal
                    text: MangowmStatus.layoutName.replace(/_/g, " ")
                    elide: Text.ElideRight
                }
            }

            Rectangle {
                id: codeBg
                Layout.fillHeight: true
                Layout.alignment: Qt.AlignVCenter
                width: 46
                radius: height / 2
                color: Appearance.colors.colTertiaryContainer

                StyledText {
                    anchors.centerIn: parent
                    color: Appearance.colors.colOnTertiaryContainer
                    font.pixelSize: Appearance.font.pixelSize.normal
                    font.features: { "tnum": 1 }
                    text: MangowmStatus.layoutCode
                }
            }
        }
    }
}
