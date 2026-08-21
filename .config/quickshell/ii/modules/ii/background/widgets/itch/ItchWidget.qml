import QtQuick
import Qt5Compat.GraphicalEffects
import Quickshell
import qs
import qs.modules.common
import qs.modules.common.widgets
import qs.modules.ii.background.widgets

AbstractBackgroundWidget {
    id: root

    configEntryName: "itchWidget"
    followParallax: false
    draggable: false
    animateXPos: false
    animateYPos: false
    implicitWidth: 236
    implicitHeight: 300
    x: 40 - canvasOffsetX
    y: 275 - canvasOffsetY
    cursorShape: Qt.PointingHandCursor
    hoverEnabled: true
    onClicked: Quickshell.execDetached(["xdg-open", configEntry.url])

    DropShadow {
        anchors.fill: card
        source: card
        verticalOffset: 12
        radius: 22
        samples: 29
        color: "#78000000"
        transparentBorder: true
    }

    Rectangle {
        id: card
        anchors.fill: parent
        anchors.margins: 8
        radius: 28
        color: root.containsMouse ? "#3d111820" : "#29111820"
        border.width: 1
        border.color: root.containsMouse ? "#b8fa5c5c" : "#52ffffff"
        clip: true
        scale: root.containsMouse ? 1.025 : 1

        Behavior on scale { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
        Behavior on color { ColorAnimation { duration: 150 } }

        Rectangle {
            id: portraitFrame
            anchors { top: parent.top; left: parent.left; right: parent.right; margins: 12 }
            height: 194
            radius: 20
            color: "#40120f1b"
            border.width: 1
            border.color: "#32ffffff"
            clip: true

            Column {
                anchors.centerIn: parent
                spacing: 7
                MaterialSymbol {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: "person"
                    iconSize: 38
                    color: "#b8ffffff"
                }
                StyledText {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: "ADD YOUR PHOTO"
                    color: "#b8ffffff"
                    font.pixelSize: 12
                    font.weight: Font.DemiBold
                }
            }

            Image {
                id: portrait
                anchors.fill: parent
                source: "file://" + Quickshell.env("HOME") + "/.local/share/itch-widget/profile.jpg"
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                cache: false
            }

            Rectangle {
                anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
                height: 58
                visible: portrait.status === Image.Ready
                gradient: Gradient {
                    GradientStop { position: 0; color: "transparent" }
                    GradientStop { position: 1; color: "#b0000000" }
                }
            }
        }

        Row {
            anchors { left: parent.left; right: parent.right; bottom: parent.bottom; leftMargin: 18; rightMargin: 16; bottomMargin: 16 }
            spacing: 10
            Rectangle {
                width: 38
                height: 38
                radius: 12
                color: "#fa5c5c"
                StyledText {
                    anchors.centerIn: parent
                    text: "itch"
                    color: "white"
                    font.pixelSize: 11
                    font.weight: Font.Bold
                }
            }
            Column {
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width - 82
                spacing: 1
                StyledText {
                    text: "MY ITCH.IO"
                    color: "white"
                    font.pixelSize: 14
                    font.weight: Font.Bold
                    font.letterSpacing: 0.8
                }
                StyledText {
                    text: "Click to explore  ↗"
                    color: "#bde8e4eb"
                    font.pixelSize: 11
                }
            }
        }
    }
}
