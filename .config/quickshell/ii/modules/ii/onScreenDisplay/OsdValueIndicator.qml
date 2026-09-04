import QtQuick
import qs.modules.common
import qs.modules.common.widgets

Item {
    id: root
    required property real value
    required property string icon
    required property string name
    property bool rotateIcon: false
    property bool scaleIcon: false
    property real from: 0
    property real to: 1
    readonly property real normalizedValue: Math.max(0, Math.min(1, (value - from) / Math.max(0.001, to - from)))

    implicitWidth: 132
    implicitHeight: 132

    StyledRectangularShadow { target: card }

    Rectangle {
        id: card
        anchors.fill: parent
        anchors.margins: Appearance.sizes.elevationMargin
        radius: 30
        color: Qt.rgba(Appearance.m3colors.m3surface.r, Appearance.m3colors.m3surface.g, Appearance.m3colors.m3surface.b, 0.94)
        Behavior on color { ColorAnimation { duration: 700; easing.type: Easing.InOutCubic } }
        border.width: 1
        border.color: Qt.rgba(Appearance.m3colors.m3primary.r, Appearance.m3colors.m3primary.g, Appearance.m3colors.m3primary.b, 0.34)

        Canvas {
            id: orbitalArc
            anchors {
                fill: parent
                margins: 12
            }
            antialiasing: true
            onPaint: {
                const ctx = getContext("2d");
                const cx = width / 2;
                const cy = height / 2;
                const radius = Math.min(width, height) / 2 - 5;
                const start = Math.PI * 0.72;
                const span = Math.PI * 1.56;
                ctx.clearRect(0, 0, width, height);
                ctx.beginPath();
                ctx.arc(cx, cy, radius, start, start + span);
                ctx.strokeStyle = Qt.rgba(Appearance.m3colors.m3onSurface.r, Appearance.m3colors.m3onSurface.g, Appearance.m3colors.m3onSurface.b, 0.13);
                ctx.lineWidth = 6;
                ctx.lineCap = "round";
                ctx.stroke();
                ctx.beginPath();
                ctx.arc(cx, cy, radius, start, start + span * root.normalizedValue);
                ctx.strokeStyle = Appearance.m3colors.m3primary;
                ctx.lineWidth = 6;
                ctx.stroke();
                const angle = start + span * root.normalizedValue;
                const x = cx + Math.cos(angle) * radius;
                const y = cy + Math.sin(angle) * radius;
                ctx.beginPath();
                ctx.arc(x, y, 3.7, 0, Math.PI * 2);
                ctx.fillStyle = Appearance.m3colors.m3tertiary;
                ctx.fill();
            }
            Connections { target: root; function onNormalizedValueChanged() { orbitalArc.requestPaint(); } }
        }

        Column {
            anchors.centerIn: parent
            spacing: 1
            MaterialSymbol {
                anchors.horizontalCenter: parent.horizontalCenter
                text: root.icon
                iconSize: 27 + 5 * (root.scaleIcon ? root.normalizedValue : 0)
                rotation: root.rotateIcon ? 120 * root.normalizedValue : 0
                color: Appearance.colors.colOnLayer0
                Behavior on rotation { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
            }
            StyledText {
                anchors.horizontalCenter: parent.horizontalCenter
                text: Math.round(root.normalizedValue * 100)
                font.pixelSize: 18
                font.weight: Font.DemiBold
                color: Appearance.colors.colOnLayer0
            }
            StyledText {
                anchors.horizontalCenter: parent.horizontalCenter
                text: root.name.toUpperCase()
                font.pixelSize: 8
                font.letterSpacing: 1.2
                color: Appearance.colors.colSubtext
            }
        }
    }
}
