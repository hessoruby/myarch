import QtQuick
import qs.services
import qs.modules.common
import qs.modules.common.widgets

Item {
    id: root
    readonly property bool active: Notifications.silent || Notifications.unread > 0
    implicitWidth: 24
    implicitHeight: 24

    Rectangle {
        anchors.centerIn: parent
        width: 22
        height: 22
        radius: width / 2
        color: "transparent"
        border.width: Notifications.unread > 0 ? 1 : 0
        border.color: Qt.rgba(Appearance.m3colors.m3tertiary.r, Appearance.m3colors.m3tertiary.g, Appearance.m3colors.m3tertiary.b, 0.4)
        opacity: 0.65
        SequentialAnimation on scale {
            running: Notifications.unread > 0 && !Notifications.silent && !Cava.performanceSuppressed
            loops: Animation.Infinite
            NumberAnimation { to: 1.16; duration: 900; easing.type: Easing.InOutSine }
            NumberAnimation { to: 1.0; duration: 900; easing.type: Easing.InOutSine }
        }
    }

    StyledText {
        anchors.centerIn: parent
        text: Notifications.silent ? "✧" : "✦"
        font.pixelSize: Notifications.unread > 0 ? 18 : 15
        color: Notifications.silent ? Appearance.colors.colSubtext : Appearance.m3colors.m3tertiary
    }

    Rectangle {
        visible: !Notifications.silent && Notifications.unread > 0
        anchors {
            right: parent.right
            top: parent.top
        }
        width: Math.max(11, counter.implicitWidth + 5)
        height: 11
        radius: 6
        color: Appearance.m3colors.m3tertiary
        StyledText {
            id: counter
            anchors.centerIn: parent
            text: Notifications.unread
            font.pixelSize: 7
            font.weight: Font.Bold
            color: Appearance.m3colors.m3onTertiary
        }
    }
}
