import QtQuick
import QtQuick.Layouts
import Qt5Compat.GraphicalEffects
import Quickshell
import qs
import qs.services
import qs.modules.common
import qs.modules.common.widgets
import qs.modules.ii.background.widgets

AbstractBackgroundWidget {
    id: root

    configEntryName: "alarmClock"
    followParallax: false
    draggable: false
    animateXPos: false
    animateYPos: false
    implicitWidth: 300
    implicitHeight: 164
    x: scaledScreenWidth - width - 34 - canvasOffsetX
    y: 50 - canvasOffsetY
    cursorShape: Qt.PointingHandCursor
    hoverEnabled: true
    property string lastTriggeredDate: ""
    readonly property var timeParts: DateTime.time.split(":")
    readonly property string displayHour: timeParts[0] || "00"
    readonly property string displayMinute: (timeParts[1] || "00").split(" ")[0]

    function padded(value) { return String(value).padStart(2, "0"); }
    function alarmText() { return padded(configEntry.alarmHour) + ":" + padded(configEntry.alarmMinute); }
    function checkAlarm() {
        if (!configEntry.alarmEnabled) return;
        const now = new Date();
        const dateKey = now.getFullYear() + "-" + now.getMonth() + "-" + now.getDate();
        if (now.getHours() === configEntry.alarmHour && now.getMinutes() === configEntry.alarmMinute && lastTriggeredDate !== dateKey) {
            lastTriggeredDate = dateKey;
            Quickshell.execDetached(["notify-send", "Alarm", "It is " + alarmText(), "--urgency=critical"]);
        }
    }

    onClicked: configEntry.alarmEnabled = !configEntry.alarmEnabled

    Timer { interval: 1000; repeat: true; running: true; onTriggered: root.checkAlarm() }

    DropShadow {
        anchors.fill: card
        source: card
        verticalOffset: 12
        radius: 22
        samples: 29
        color: "#80000000"
        transparentBorder: true
    }

    Rectangle {
        id: card
        anchors.fill: parent
        anchors.margins: 7
        radius: 26
        color: "#70101010"
        border.width: 1
        border.color: root.containsMouse ? "#80ffffff" : "#45ffffff"

        Rectangle {
            anchors { top: parent.top; left: parent.left; right: parent.right }
            height: 2
            radius: 1
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0; color: "transparent" }
                GradientStop { position: 0.5; color: "#a8ffffff" }
                GradientStop { position: 1; color: "transparent" }
            }
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 14
            spacing: 8

            RowLayout {
                Layout.alignment: Qt.AlignHCenter
                spacing: 7

                TimeTile { value: root.displayHour }

                Column {
                    spacing: 9
                    Rectangle { width: 5; height: 5; radius: 3; color: "#d7d7d7" }
                    Rectangle { width: 5; height: 5; radius: 3; color: "#d7d7d7" }
                }

                TimeTile { value: root.displayMinute }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                StyledText {
                    Layout.fillWidth: true
                    text: DateTime.longDate.toUpperCase()
                    color: "#c4c4c4"
                    font.pixelSize: 10
                    font.weight: Font.Medium
                    elide: Text.ElideRight
                }

                Rectangle {
                    implicitWidth: alarmRow.implicitWidth + 14
                    implicitHeight: 25
                    radius: 13
                    color: configEntry.alarmEnabled ? "#3dfa5c5c" : "#283a3a3a"
                    border.width: 1
                    border.color: configEntry.alarmEnabled ? "#8cfa5c5c" : "#384a4a4a"

                    Row {
                        id: alarmRow
                        anchors.centerIn: parent
                        spacing: 4
                        MaterialSymbol {
                            text: configEntry.alarmEnabled ? "alarm_on" : "alarm_off"
                            iconSize: 14
                            color: configEntry.alarmEnabled ? "#ff8585" : "#a2a2a2"
                        }
                        StyledText {
                            text: configEntry.alarmEnabled ? root.alarmText() : "OFF"
                            color: configEntry.alarmEnabled ? "#ffaaaa" : "#a2a2a2"
                            font.pixelSize: 10
                            font.weight: Font.Bold
                        }
                    }
                }
            }
        }
    }

    component TimeTile: Rectangle {
        required property string value
        implicitWidth: 92
        implicitHeight: 76
        radius: 18
        color: "#b3141414"
        border.width: 1
        border.color: "#354e4e4e"

        Rectangle {
            anchors { left: parent.left; right: parent.right; verticalCenter: parent.verticalCenter }
            height: 1
            color: "#34494949"
        }

        StyledText {
            anchors.centerIn: parent
            text: parent.value
            color: "#f6f6f6"
            font.family: Appearance.font.family.numbers
            font.pixelSize: 48
            font.weight: Font.Medium
        }
    }
}
