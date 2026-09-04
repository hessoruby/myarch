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
    implicitWidth: 332
    implicitHeight: 184
    x: scaledScreenWidth - width - 34 - canvasOffsetX
    y: 50 - canvasOffsetY
    cursorShape: Qt.PointingHandCursor
    hoverEnabled: true

    property string lastTriggeredDate: ""
    property date currentDate: new Date()
    property int animationTick: 0

    readonly property int nowMinutes: currentDate.getHours() * 60 + currentDate.getMinutes()
    readonly property int sunriseMinutes: 6 * 60
    readonly property int sunsetMinutes: 18 * 60
    readonly property int dawnStart: Math.max(0, sunriseMinutes - 60)
    readonly property int dawnEnd: sunriseMinutes + 45
    readonly property int duskStart: sunsetMinutes - 60
    readonly property int duskEnd: Math.min(1439, sunsetMinutes + 45)
    readonly property string solarPhase: {
        if (nowMinutes >= dawnStart && nowMinutes < dawnEnd) return "DAWN";
        if (nowMinutes >= dawnEnd && nowMinutes < duskStart) return "DAYLIGHT";
        if (nowMinutes >= duskStart && nowMinutes < duskEnd) return "SUNSET";
        return "NIGHT";
    }
    readonly property bool nightMode: solarPhase === "NIGHT"
    // Neutral translucent glass lets the wallpaper provide the dominant colour.
    readonly property color skyTop: Qt.rgba(0.012, 0.025, 0.055, 0.68)
    readonly property color skyBottom: solarPhase === "DAWN" ? Qt.rgba(0.025, 0.10, 0.18, 0.50)
        : solarPhase === "DAYLIGHT" ? Qt.rgba(0.02, 0.12, 0.22, 0.46)
        : solarPhase === "SUNSET" ? Qt.rgba(0.025, 0.07, 0.15, 0.50)
        : Qt.rgba(0.01, 0.04, 0.10, 0.56)
    readonly property color celestialAccent: solarPhase === "NIGHT" ? "#a9ddff" : "#ffd166"
    readonly property real starsOpacity: solarPhase === "NIGHT" ? 0.92
        : solarPhase === "SUNSET" ? 0.48
        : solarPhase === "DAWN" ? 0.30
        : 0.10
    readonly property real orbitProgress: {
        if (!nightMode) {
            return Math.max(0, Math.min(1, (nowMinutes - sunriseMinutes) / Math.max(1, sunsetMinutes - sunriseMinutes)));
        }
        const elapsed = nowMinutes >= sunsetMinutes ? nowMinutes - sunsetMinutes : nowMinutes + 1440 - sunsetMinutes;
        return Math.max(0, Math.min(1, elapsed / Math.max(1, sunriseMinutes + 1440 - sunsetMinutes)));
    }
    readonly property string displayHour: Qt.formatTime(currentDate, "HH")
    readonly property string displayMinute: Qt.formatTime(currentDate, "mm")
    readonly property string displaySecond: Qt.formatTime(currentDate, "ss")

    function alphaColor(color, alpha) {
        return Qt.rgba(color.r, color.g, color.b, alpha);
    }

    function padded(value) { return String(value).padStart(2, "0"); }
    function alarmText() { return padded(configEntry.alarmHour) + ":" + padded(configEntry.alarmMinute); }
    function checkAlarm() {
        if (!configEntry.alarmEnabled) return;
        const now = root.currentDate;
        const dateKey = now.getFullYear() + "-" + now.getMonth() + "-" + now.getDate();
        if (now.getHours() === configEntry.alarmHour && now.getMinutes() === configEntry.alarmMinute && lastTriggeredDate !== dateKey) {
            lastTriggeredDate = dateKey;
            Quickshell.execDetached(["notify-send", "Alarm", "It is " + alarmText(), "--urgency=critical"]);
        }
    }

    onClicked: configEntry.alarmEnabled = !configEntry.alarmEnabled

    Timer {
        interval: 1000
        repeat: true
        running: root.visible && !Cava.performanceSuppressed
        onTriggered: {
            root.currentDate = new Date();
            root.animationTick++;
            root.checkAlarm();
        }
    }

    DropShadow {
        anchors.fill: card
        source: card
        verticalOffset: 7
        radius: 18
        samples: 31
        color: "#50000000"
        transparentBorder: true
    }

    Rectangle {
        id: card
        anchors.fill: parent
        anchors.margins: 7
        radius: 22
        clip: true
        border.width: 1
        border.color: root.alphaColor(root.containsMouse ? root.celestialAccent : "#69c7ff",
                                      root.containsMouse ? 0.72 : 0.24)
        gradient: Gradient {
            GradientStop {
                position: 0
                color: root.skyTop
                Behavior on color { ColorAnimation { duration: 1200; easing.type: Easing.InOutCubic } }
            }
            GradientStop {
                position: 1
                color: root.skyBottom
                Behavior on color { ColorAnimation { duration: 1200; easing.type: Easing.InOutCubic } }
            }
        }

        Rectangle {
            anchors.fill: parent
            color: root.alphaColor("#020817", 0.06)
        }

        Repeater {
            model: 22
            delegate: Rectangle {
                required property int index
                readonly property real twinkle: 0.55 + 0.35 * Math.sin(root.animationTick * 0.075 + index * 1.73)
                x: 13 + ((index * 47) % 292)
                y: 10 + ((index * 31) % 109)
                width: index % 5 === 0 ? 3 : 2
                height: width
                radius: width / 2
                color: index % 6 === 0 ? "#ffd36b" : "#d8efff"
                opacity: root.starsOpacity * twinkle
                Behavior on opacity { NumberAnimation { duration: 900 } }
            }
        }

        Item {
            id: orbit
            anchors.fill: parent

            Rectangle {
                id: celestialBody
                width: 27
                height: 27
                radius: width / 2
                x: 26 + root.orbitProgress * (orbit.width - width - 52)
                y: 29 - Math.sin(root.orbitProgress * Math.PI) * 17
                color: root.celestialAccent
                opacity: 0.90

                Behavior on x { NumberAnimation { duration: 900; easing.type: Easing.OutCubic } }
                Behavior on y { NumberAnimation { duration: 900; easing.type: Easing.OutCubic } }
                Behavior on color { ColorAnimation { duration: 1200 } }

                Rectangle {
                    visible: root.nightMode
                    width: parent.width
                    height: parent.height
                    radius: width / 2
                    x: 8
                    y: -4
                    color: root.skyTop
                    Behavior on color { ColorAnimation { duration: 1200 } }
                }
            }

            Glow {
                anchors.fill: celestialBody
                source: celestialBody
                radius: root.nightMode ? 12 : 18
                samples: 25
                spread: 0.12
                color: root.celestialAccent
                opacity: 0.48 + 0.10 * Math.sin(root.animationTick * 0.06)
            }
        }

        Rectangle {
            anchors { left: parent.left; right: parent.right; top: parent.top }
            height: 2
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0; color: "transparent" }
                GradientStop { position: 0.5; color: root.alphaColor(root.celestialAccent, 0.92) }
                GradientStop { position: 1; color: "transparent" }
            }
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 17
            spacing: 2

            RowLayout {
                Layout.fillWidth: true
                spacing: 7

                Rectangle {
                    implicitWidth: 6
                    implicitHeight: 6
                    radius: 3
                    color: root.celestialAccent
                    opacity: 0.80
                }

                StyledText {
                    Layout.fillWidth: true
                    text: root.solarPhase
                    color: "#eef8ff"
                    opacity: 0.82
                    font.family: Appearance.font.family.main
                    font.pixelSize: 10
                    font.weight: Font.DemiBold
                    font.letterSpacing: 2.2
                }

                StyledText {
                    text: root.displaySecond
                    color: "#eef8ff"
                    opacity: 0.68
                    font.family: Appearance.font.family.numbers
                    font.pixelSize: 11
                    font.weight: Font.Medium
                }
            }

            Item { Layout.fillHeight: true }

            RowLayout {
                Layout.alignment: Qt.AlignHCenter
                spacing: 8

                StyledText {
                    text: root.displayHour
                    color: "#f6fbff"
                    font.family: Appearance.font.family.numbers
                    font.pixelSize: 59
                    font.weight: Font.DemiBold
                    font.letterSpacing: -2
                }

                Column {
                    Layout.alignment: Qt.AlignVCenter
                    spacing: 10
                    Rectangle { width: 5; height: 5; radius: 3; color: root.celestialAccent }
                    Rectangle { width: 5; height: 5; radius: 3; color: root.celestialAccent }
                }

                StyledText {
                    text: root.displayMinute
                    color: "#f6fbff"
                    font.family: Appearance.font.family.numbers
                    font.pixelSize: 59
                    font.weight: Font.DemiBold
                    font.letterSpacing: -2
                }
            }

            Item { Layout.fillHeight: true }

            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                StyledText {
                    Layout.fillWidth: true
                    text: Qt.locale().toString(root.currentDate, "ddd · dd MMM").toUpperCase()
                    color: "#e6f4ff"
                    opacity: 0.78
                    font.pixelSize: 10
                    font.weight: Font.Medium
                    font.letterSpacing: 0.8
                    elide: Text.ElideRight
                }

                Rectangle {
                    implicitWidth: alarmRow.implicitWidth + 16
                    implicitHeight: 25
                    radius: 13
                    color: root.alphaColor(configEntry.alarmEnabled ? root.celestialAccent : "#dcecff",
                                           configEntry.alarmEnabled ? 0.24 : 0.10)
                    border.width: 1
                    border.color: root.alphaColor(configEntry.alarmEnabled ? root.celestialAccent : "#dcecff",
                                                  configEntry.alarmEnabled ? 0.62 : 0.20)

                    Row {
                        id: alarmRow
                        anchors.centerIn: parent
                        spacing: 4
                        MaterialSymbol {
                            text: configEntry.alarmEnabled ? "alarm_on" : "alarm_off"
                            iconSize: 14
                            color: configEntry.alarmEnabled ? root.celestialAccent : "#dcecff"
                            opacity: configEntry.alarmEnabled ? 1 : 0.62
                        }
                        StyledText {
                            text: configEntry.alarmEnabled ? root.alarmText() : "OFF"
                            color: configEntry.alarmEnabled ? root.celestialAccent : "#dcecff"
                            opacity: configEntry.alarmEnabled ? 1 : 0.62
                            font.pixelSize: 10
                            font.weight: Font.Bold
                        }
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.topMargin: 5
                implicitHeight: 2
                radius: 1
                color: root.alphaColor("#e8f5ff", 0.12)

                Rectangle {
                    width: parent.width * ((root.currentDate.getMinutes() * 60 + root.currentDate.getSeconds()) / 3600)
                    height: parent.height
                    radius: 1
                    color: root.celestialAccent
                    opacity: 0.92
                    Behavior on width { NumberAnimation { duration: 280; easing.type: Easing.OutCubic } }
                }
            }
        }
    }
}
