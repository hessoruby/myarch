pragma ComponentBehavior: Bound

import qs.services
import qs.modules.common
import QtQuick
import QtQuick.Layouts

Item {
    id: clockRoot

    property bool isVertical: Config.options.background.widgets.clock.digital.vertical
    property color colText: Appearance.colors.colOnSecondaryContainer
    property var textHorizontalAlignment: Text.AlignHCenter

    readonly property string hours: DateTime.time.split(":")[0].padStart(2, "0")
    readonly property string minutes: DateTime.time.split(":")[1].split(" ")[0].padStart(2, "0")
    readonly property int seconds: DateTime.clock.seconds
    readonly property string meridiem: DateTime.time.indexOf(" ") >= 0 ? DateTime.time.split(" ").pop() : ""

    implicitWidth: Math.max(360, content.implicitWidth + 68)
    implicitHeight: content.implicitHeight + 52

    // A soft glass silhouette keeps the clock readable on light and dark wallpapers.
    Rectangle {
        anchors.fill: parent
        radius: 34
        color: Qt.rgba(0.035, 0.045, 0.075, 0.72)
        border.width: 1
        border.color: Qt.rgba(clockRoot.colText.r, clockRoot.colText.g, clockRoot.colText.b, 0.22)

        Rectangle {
            anchors.fill: parent
            anchors.margins: 8
            radius: 27
            color: "transparent"
            border.width: 1
            border.color: Qt.rgba(clockRoot.colText.r, clockRoot.colText.g, clockRoot.colText.b, 0.07)
        }

        Rectangle {
            width: parent.width * 0.42
            height: 2
            anchors.top: parent.top
            anchors.topMargin: 1
            anchors.horizontalCenter: parent.horizontalCenter
            radius: 1
            color: clockRoot.colText
            opacity: 0.9
        }
    }

    ColumnLayout {
        id: content
        anchors.centerIn: parent
        width: parent.width - 52
        spacing: 8

        RowLayout {
            Layout.fillWidth: true
            Layout.leftMargin: 5
            Layout.rightMargin: 5
            spacing: 8

            Rectangle {
                implicitWidth: 7
                implicitHeight: 7
                radius: 4
                color: clockRoot.colText

                SequentialAnimation on opacity {
                    loops: Animation.Infinite
                    NumberAnimation { to: 0.25; duration: 900; easing.type: Easing.InOutSine }
                    NumberAnimation { to: 1; duration: 900; easing.type: Easing.InOutSine }
                }
            }

            ClockText {
                Layout.fillWidth: true
                text: "LOCAL TIME"
                animateChange: false
                color: clockRoot.colText
                opacity: 0.68
                font.pixelSize: 11
                font.weight: Font.DemiBold
                font.letterSpacing: 2.4
                horizontalAlignment: Text.AlignLeft
            }

            ClockText {
                visible: clockRoot.meridiem.length > 0
                text: clockRoot.meridiem
                animateChange: false
                color: clockRoot.colText
                font.pixelSize: 12
                font.weight: Font.Bold
            }
        }

        RowLayout {
            Layout.alignment: Qt.AlignHCenter
            spacing: clockRoot.isVertical ? 0 : 4

            ClockText {
                text: clockRoot.isVertical ? clockRoot.hours + "\n" + clockRoot.minutes : clockRoot.hours
                color: clockRoot.colText
                horizontalAlignment: Text.AlignHCenter
                lineHeight: 0.78
                font {
                    pixelSize: Config.options.background.widgets.clock.digital.font.size
                    weight: Config.options.background.widgets.clock.digital.font.weight
                    family: Config.options.background.widgets.clock.digital.font.family
                    letterSpacing: -2
                    variableAxes: ({
                            "wdth": Config.options.background.widgets.clock.digital.font.width,
                            "ROND": Config.options.background.widgets.clock.digital.font.roundness
                        })
                }
            }

            ClockText {
                visible: !clockRoot.isVertical
                Layout.alignment: Qt.AlignVCenter
                Layout.bottomMargin: 8
                text: ":"
                animateChange: false
                color: "#f4f4f5"
                font.pixelSize: Math.max(36, Config.options.background.widgets.clock.digital.font.size * 0.72)
                font.weight: Font.Light

                SequentialAnimation on opacity {
                    loops: Animation.Infinite
                    NumberAnimation { to: 0.3; duration: 500; easing.type: Easing.InOutQuad }
                    NumberAnimation { to: 1; duration: 500; easing.type: Easing.InOutQuad }
                }
            }

            ClockText {
                visible: !clockRoot.isVertical
                text: clockRoot.minutes
                color: clockRoot.colText
                horizontalAlignment: Text.AlignHCenter
                font {
                    pixelSize: Config.options.background.widgets.clock.digital.font.size
                    weight: Config.options.background.widgets.clock.digital.font.weight
                    family: Config.options.background.widgets.clock.digital.font.family
                    letterSpacing: -2
                    variableAxes: ({
                            "wdth": Config.options.background.widgets.clock.digital.font.width,
                            "ROND": Config.options.background.widgets.clock.digital.font.roundness
                        })
                }
            }
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.leftMargin: 5
            Layout.rightMargin: 5
            implicitHeight: 3
            radius: 2
            color: Qt.rgba(clockRoot.colText.r, clockRoot.colText.g, clockRoot.colText.b, 0.12)

            Rectangle {
                width: parent.width * ((clockRoot.seconds + 1) / 60)
                height: parent.height
                radius: parent.radius
                color: clockRoot.colText

                Behavior on width {
                    NumberAnimation { duration: 250; easing.type: Easing.OutCubic }
                }
            }
        }

        ClockText {
            visible: Config.options.background.widgets.clock.digital.showDate
            Layout.fillWidth: true
            Layout.topMargin: 2
            text: DateTime.longDate.toUpperCase()
            color: clockRoot.colText
            opacity: 0.82
            horizontalAlignment: Text.AlignHCenter
            font.pixelSize: 14
            font.weight: Font.Medium
            font.letterSpacing: 1.2
        }

        ClockText {
            visible: Config.options.background.widgets.clock.quote.enable && Config.options.background.widgets.clock.quote.text.length > 0
            Layout.fillWidth: true
            Layout.maximumWidth: 440
            Layout.topMargin: 2
            font.pixelSize: Appearance.font.pixelSize.normal
            font.italic: true
            text: Config.options.background.widgets.clock.quote.text
            animateChange: false
            color: clockRoot.colText
            opacity: 0.72
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.WordWrap
        }
    }
}
