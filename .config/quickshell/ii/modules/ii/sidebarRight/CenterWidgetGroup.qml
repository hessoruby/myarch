import qs.modules.common
import qs.modules.common.widgets
import qs.services
import qs.modules.ii.sidebarRight.notifications
import Qt5Compat.GraphicalEffects
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Rectangle {
    id: root
    radius: Appearance.rounding.normal
    color: Qt.rgba(Appearance.m3colors.m3surfaceContainer.r, Appearance.m3colors.m3surfaceContainer.g, Appearance.m3colors.m3surfaceContainer.b, 0.68)
    Behavior on color { ColorAnimation { duration: 700; easing.type: Easing.InOutCubic } }
    border.width: 1
    border.color: Qt.rgba(Appearance.m3colors.m3primary.r, Appearance.m3colors.m3primary.g, Appearance.m3colors.m3primary.b, 0.18)

    NotificationList {
        anchors.fill: parent
        anchors.margins: 5
    }
}
