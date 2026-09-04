import QtQuick
import QtQuick.Layouts
import Quickshell.Services.UPower
import qs
import qs.services
import qs.modules.common
import qs.modules.common.widgets

RowLayout {
    id: root
    spacing: 7
    implicitHeight: 62
    Layout.minimumHeight: 62
    Layout.maximumHeight: 62

    component GlassCard: RippleButton {
        Layout.fillWidth: true
        Layout.preferredHeight: 62
        Layout.minimumHeight: 62
        Layout.maximumHeight: 62
        buttonRadius: Appearance.rounding.normal
        colBackground: Qt.rgba(Appearance.m3colors.m3surfaceContainer.r, Appearance.m3colors.m3surfaceContainer.g, Appearance.m3colors.m3surfaceContainer.b, 0.7)
        colBackgroundHover: Appearance.colors.colLayer2Hover
        colRipple: Appearance.colors.colLayer2Active
    }

    GlassCard {
        onClicked: GlobalStates.sessionOpen = true
        contentItem: RowLayout {
            anchors.fill: parent
            anchors.margins: 10
            spacing: 10
            Item {
                Layout.alignment: Qt.AlignVCenter
                implicitWidth: 36
                implicitHeight: 36
                Canvas {
                    id: miniMoon
                    anchors.fill: parent
                    onPaint: {
                        const ctx = getContext("2d");
                        const p = Math.max(0.03, Math.min(1, Battery.percentage));
                        ctx.clearRect(0, 0, width, height);
                        ctx.beginPath();
                        ctx.arc(width / 2, height / 2, 15, 0, Math.PI * 2);
                        ctx.fillStyle = Qt.rgba(Appearance.m3colors.m3onSurface.r, Appearance.m3colors.m3onSurface.g, Appearance.m3colors.m3onSurface.b, 0.15);
                        ctx.fill();
                        ctx.save();
                        ctx.beginPath();
                        ctx.arc(width / 2, height / 2, 15, 0, Math.PI * 2);
                        ctx.clip();
                        ctx.fillStyle = Battery.isLow && !Battery.isCharging ? Appearance.m3colors.m3error : Appearance.m3colors.m3onSurface;
                        ctx.fillRect(3, 3, 30 * p, 30);
                        ctx.restore();
                    }
                    Connections { target: Battery; function onPercentageChanged() { miniMoon.requestPaint(); } }
                }
                MaterialSymbol {
                    visible: Battery.isCharging
                    anchors.centerIn: parent
                    text: "bolt"
                    iconSize: 16
                    color: Appearance.m3colors.m3onSurface
                }
            }
            ColumnLayout {
                spacing: -2
                StyledText {
                    text: "Moon battery"
                    font.pixelSize: Appearance.font.pixelSize.smallie
                    font.weight: Font.DemiBold
                    color: Appearance.colors.colOnLayer1
                }
                StyledText {
                    text: Battery.available ? Math.round(Battery.percentage * 100) + "%" + (Battery.isCharging ? " · charging" : "") : "Desktop power"
                    font.pixelSize: Appearance.font.pixelSize.smaller
                    color: Appearance.colors.colSubtext
                }
            }
        }
    }

    GlassCard {
        onClicked: GlobalStates.sessionOpen = true
        contentItem: RowLayout {
            anchors.fill: parent
            anchors.margins: 10
            spacing: 10
            Rectangle {
                Layout.alignment: Qt.AlignVCenter
                width: 36
                height: 36
                radius: 18
                color: Qt.rgba(Appearance.m3colors.m3tertiary.r, Appearance.m3colors.m3tertiary.g, Appearance.m3colors.m3tertiary.b, 0.18)
                MaterialSymbol {
                    anchors.centerIn: parent
                    text: "power_settings_new"
                    iconSize: 21
                    color: Appearance.m3colors.m3tertiary
                }
            }
            ColumnLayout {
                spacing: -2
                StyledText {
                    text: "Power"
                    font.pixelSize: Appearance.font.pixelSize.smallie
                    font.weight: Font.DemiBold
                    color: Appearance.colors.colOnLayer1
                }
                StyledText {
                    text: "Session controls"
                    font.pixelSize: Appearance.font.pixelSize.smaller
                    color: Appearance.colors.colSubtext
                }
            }
        }
    }
}
