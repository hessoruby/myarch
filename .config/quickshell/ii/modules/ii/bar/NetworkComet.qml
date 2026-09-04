pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.services
import qs.modules.common
import qs.modules.common.widgets

MouseArea {
    id: root

    readonly property real downloadStrength: Math.min(1, Math.log(1 + NetworkTraffic.downloadBytesPerSecond) / Math.log(10000001))
    readonly property real uploadStrength: Math.min(1, Math.log(1 + NetworkTraffic.uploadBytesPerSecond) / Math.log(10000001))
    readonly property real activityStrength: Math.max(downloadStrength, uploadStrength)
    property real phase: 0

    implicitWidth: contentRow.implicitWidth
    implicitHeight: Appearance.sizes.baseBarHeight
    hoverEnabled: true
    acceptedButtons: Qt.NoButton

    Timer {
        interval: NetworkTraffic.active ? 70 : 320
        repeat: true
        running: root.visible
        onTriggered: {
            root.phase += NetworkTraffic.active ? 0.22 : 0.08;
            comet.requestPaint();
        }
    }

    RowLayout {
        id: contentRow
        anchors.centerIn: parent
        spacing: 5

        Canvas {
            id: comet
            Layout.alignment: Qt.AlignVCenter
            implicitWidth: 55
            implicitHeight: 22
            antialiasing: true

            onPaint: {
                const context = getContext("2d");
                const primary = Appearance.m3colors.m3primary;
                const tertiary = Appearance.m3colors.m3tertiary;
                const headX = width - 7;
                const headY = height / 2 + Math.sin(root.phase) * 1.2;
                const downTail = 9 + root.downloadStrength * 37;
                const upTail = 7 + root.uploadStrength * 33;
                const pulse = 0.72 + 0.20 * Math.sin(root.phase * 1.7);

                context.clearRect(0, 0, width, height);

                for (let layer = 3; layer >= 0; --layer) {
                    const fade = (4 - layer) / 4;
                    context.beginPath();
                    context.moveTo(headX - downTail - layer * 1.8, headY + 2.2 + layer * 0.35);
                    context.quadraticCurveTo(headX - downTail * 0.42, headY + 5 + Math.sin(root.phase + layer) * 1.5, headX, headY);
                    context.lineWidth = 0.7 + layer * 0.35;
                    context.strokeStyle = Qt.rgba(primary.r, primary.g, primary.b, 0.10 + fade * 0.22 * pulse);
                    context.stroke();

                    context.beginPath();
                    context.moveTo(headX - upTail - layer * 1.6, headY - 2.4 - layer * 0.28);
                    context.quadraticCurveTo(headX - upTail * 0.46, headY - 5 - Math.cos(root.phase + layer) * 1.4, headX, headY);
                    context.lineWidth = 0.7 + layer * 0.32;
                    context.strokeStyle = Qt.rgba(tertiary.r, tertiary.g, tertiary.b, 0.08 + fade * 0.20 * pulse);
                    context.stroke();
                }

                context.beginPath();
                context.arc(headX, headY, 5.2 + root.activityStrength * 1.4, 0, Math.PI * 2);
                context.fillStyle = Qt.rgba(primary.r, primary.g, primary.b, 0.15 + root.activityStrength * 0.13);
                context.fill();

                context.beginPath();
                context.arc(headX, headY, 2.25 + root.activityStrength, 0, Math.PI * 2);
                context.fillStyle = Qt.rgba(0.88, 0.96, 1, 0.96);
                context.fill();

                context.beginPath();
                context.moveTo(headX - 5.5, headY);
                context.lineTo(headX + 5.5, headY);
                context.moveTo(headX, headY - 5.5);
                context.lineTo(headX, headY + 5.5);
                context.lineWidth = 0.65;
                context.strokeStyle = Qt.rgba(0.88, 0.96, 1, 0.54 + root.activityStrength * 0.28);
                context.stroke();
            }
        }

        StyledText {
            Layout.alignment: Qt.AlignVCenter
            text: "↓" + NetworkTraffic.formatRate(NetworkTraffic.downloadBytesPerSecond, true)
                + "  ↑" + NetworkTraffic.formatRate(NetworkTraffic.uploadBytesPerSecond, true)
            color: Appearance.colors.colOnLayer0
            opacity: NetworkTraffic.active ? 0.92 : 0.58
            font.family: Appearance.font.family.numbers
            font.pixelSize: 9
            font.weight: Font.Medium
        }
    }

}
