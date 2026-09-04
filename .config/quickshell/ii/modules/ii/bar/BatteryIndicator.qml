import QtQuick
import qs.modules.common
import qs.modules.common.widgets
import qs.services

MouseArea {
    id: root
    readonly property bool isCharging: Battery.isCharging
    readonly property real percentage: Battery.percentage
    readonly property bool isLow: percentage <= Config.options.battery.low / 100

    implicitWidth: 42
    implicitHeight: Appearance.sizes.barHeight
    hoverEnabled: !Config.options.bar.tooltips.clickToShow
    cursorShape: Qt.PointingHandCursor

    Item {
        id: moon
        anchors.centerIn: parent
        width: 30
        height: 30

        Rectangle {
            id: lowGlow
            anchors.centerIn: parent
            width: 25
            height: 25
            radius: width / 2
            color: "transparent"
            border.width: 4
            border.color: root.isLow && !root.isCharging
                ? Qt.rgba(Appearance.m3colors.m3error.r, Appearance.m3colors.m3error.g, Appearance.m3colors.m3error.b, 0.25)
                : Qt.rgba(Appearance.m3colors.m3primary.r, Appearance.m3colors.m3primary.g, Appearance.m3colors.m3primary.b, 0.12)
        }

        Item {
            id: chargingHalo
            anchors.fill: parent
            visible: root.isCharging
            Canvas {
                anchors.fill: parent
                onPaint: {
                    const ctx = getContext("2d");
                    ctx.clearRect(0, 0, width, height);
                    ctx.beginPath();
                    ctx.arc(width / 2, height / 2, 13.3, -0.4, 1.65);
                    ctx.strokeStyle = Appearance.m3colors.m3tertiary;
                    ctx.lineWidth = 1.7;
                    ctx.lineCap = "round";
                    ctx.stroke();
                    ctx.beginPath();
                    ctx.arc(width / 2, height / 2, 13.3, 2.74, 4.78);
                    ctx.stroke();
                }
            }
            RotationAnimation on rotation {
                from: 0
                to: 360
                duration: 3600
                loops: Animation.Infinite
                running: root.isCharging && !Cava.performanceSuppressed
            }
        }

        Canvas {
            id: moonCanvas
            anchors.centerIn: parent
            width: 23
            height: 23
            antialiasing: true
            onPaint: {
                const ctx = getContext("2d");
                const r = width / 2 - 1;
                const cx = width / 2;
                const cy = height / 2;
                const p = Math.max(0.02, Math.min(1, root.percentage));
                ctx.clearRect(0, 0, width, height);
                ctx.beginPath();
                ctx.arc(cx, cy, r, 0, Math.PI * 2);
                ctx.fillStyle = Qt.rgba(Appearance.m3colors.m3onSurface.r, Appearance.m3colors.m3onSurface.g, Appearance.m3colors.m3onSurface.b, 0.16);
                ctx.fill();
                ctx.save();
                ctx.beginPath();
                ctx.arc(cx, cy, r, 0, Math.PI * 2);
                ctx.clip();
                const lit = Math.max(1.5, (width - 2) * p);
                ctx.fillStyle = root.isLow && !root.isCharging ? Appearance.m3colors.m3error : Appearance.m3colors.m3onSurface;
                ctx.fillRect(1, 1, lit, height - 2);
                ctx.restore();
            }
            Connections { target: root; function onPercentageChanged() { moonCanvas.requestPaint(); } }
        }

        MaterialSymbol {
            visible: root.isCharging
            anchors.centerIn: parent
            text: "bolt"
            fill: 1
            iconSize: 12
            color: Appearance.m3colors.m3onSurface
        }
    }

    StyledText {
        anchors {
            right: parent.right
            bottom: parent.bottom
            rightMargin: -1
            bottomMargin: 2
        }
        text: Math.round(root.percentage * 100)
        font.pixelSize: 8
        font.weight: Font.Bold
        color: root.isLow && !root.isCharging ? Appearance.m3colors.m3error : Appearance.colors.colOnLayer0
    }

    BatteryPopup {
        id: batteryPopup
        hoverTarget: root
    }
}
