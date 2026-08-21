import QtQuick
import Qt5Compat.GraphicalEffects
import Quickshell
import Quickshell.Io
import qs
import qs.modules.common
import qs.modules.common.widgets
import qs.modules.ii.background.widgets

AbstractBackgroundWidget {
    id: root

    configEntryName: "githubHeatmap"
    followParallax: false
    draggable: false
    animateXPos: false
    animateYPos: false
    cursorShape: Qt.PointingHandCursor
    hoverEnabled: true
    onClicked: Quickshell.execDetached(["xdg-open", "https://github.com/" + configEntry.username])
    implicitWidth: 900
    implicitHeight: 205

    // Graphite-to-silver contribution scale, tuned for the dark knight wallpaper.
    readonly property color githubGreen: "#d9dce1"
    readonly property var levelColors: ["#14171c", "#353941", "#686e78", "#a5aab3", "#f2f3f5"]
    property var contributionDays: []
    property bool loading: true
    property bool loadFailed: false

    function alphaColor(color, alpha) {
        return Qt.rgba(color.r, color.g, color.b, alpha);
    }

    function loadContributions() {
        loading = true;
        loadFailed = false;
        contributionFetcher.running = false;
        contributionFetcher.running = true;
    }

    function applyContributions(payload) {
        try {
            const response = JSON.parse(payload);
            const days = response.contributions || [];
            if (days.length === 0)
                throw new Error("No contribution data");

            // Align the first contribution to Sunday, then retain the latest 53 weeks.
            const firstDay = new Date(days[0].date + "T00:00:00").getDay();
            const padded = [];
            for (let i = 0; i < firstDay; ++i)
                padded.push(null);
            for (let i = 0; i < days.length; ++i)
                padded.push(days[i]);
            while (padded.length % 7 !== 0)
                padded.push(null);
            contributionDays = padded.slice(Math.max(0, padded.length - 53 * 7));
            loading = false;
            loadFailed = false;
        } catch (error) {
            loading = false;
            loadFailed = true;
            console.warn("[GitHub heatmap] Invalid contribution response:", error);
        }
    }

    function monthForColumn(column) {
        const day = contributionDays[column * 7];
        if (!day)
            return "";
        const current = new Date(day.date + "T00:00:00");
        const previousDay = column > 0 ? contributionDays[(column - 1) * 7] : null;
        const previous = previousDay ? new Date(previousDay.date + "T00:00:00") : null;
        if (column !== 0 && previous && current.getMonth() === previous.getMonth())
            return "";
        return Qt.locale("en_US").standaloneMonthName(current.getMonth(), Locale.ShortFormat);
    }

    Component.onCompleted: loadContributions()

    Process {
        id: contributionFetcher
        command: [
            "curl", "--fail", "--silent", "--show-error", "--location",
            "--retry", "3", "--retry-all-errors", "--connect-timeout", "10",
            "--max-time", "30",
            "https://github-contributions-api.jogruber.de/v4/" + root.configEntry.username + "?y=last"
        ]
        stdout: StdioCollector {
            onStreamFinished: root.applyContributions(text)
        }
    }

    Timer {
        interval: root.loadFailed ? 5 * 60 * 1000 : 60 * 60 * 1000
        repeat: true
        running: true
        onTriggered: root.loadContributions()
    }

    // Deep floating shadow beneath the glass bubble.
    DropShadow {
        anchors.fill: glassBubble
        source: glassBubble
        horizontalOffset: 0
        verticalOffset: 14
        radius: 22
        samples: 29
        color: "#78000000"
        transparentBorder: true
        cached: true
    }

    Rectangle {
        id: glassBubble
        anchors.fill: parent
        radius: 30
        color: "transparent"
        border.width: 1
        border.color: root.alphaColor(Appearance.colors.colOutline, 0.42)
        clip: true

        Rectangle {
            id: chartWell
            anchors {
                fill: parent
                margins: 14
            }
            radius: 21
            color: "#52070b10"
            border.width: 1
            border.color: root.alphaColor(Appearance.colors.colOutlineVariant, 0.32)
            clip: true

            Item {
                id: heatmap
                anchors {
                    fill: parent
                    leftMargin: 18
                    rightMargin: 18
                    topMargin: 13
                    bottomMargin: 12
                }

                readonly property real tileSize: 10
                readonly property real tileGap: 3
                readonly property real pitch: tileSize + tileGap

                Row {
                    id: monthLabels
                    x: 40
                    y: 0
                    spacing: heatmap.tileGap

                    Repeater {
                        model: 53

                        Item {
                            required property int index
                            width: heatmap.tileSize
                            height: 18

                            StyledText {
                                text: root.monthForColumn(parent.index)
                                color: Appearance.colors.colOnLayer0
                                font.pixelSize: 10
                                font.weight: Font.Medium
                                style: Text.Outline
                                styleColor: "#d0000000"
                            }
                        }
                    }
                }

                Column {
                    x: 0
                    y: 27
                    spacing: 0

                    Repeater {
                        model: ["", "Mon", "", "Wed", "", "Fri", ""]

                        StyledText {
                            required property string modelData
                            width: 32
                            height: heatmap.pitch
                            text: modelData
                            color: Appearance.colors.colOnLayer0
                            font.pixelSize: 10
                            style: Text.Outline
                            styleColor: "#d0000000"
                            horizontalAlignment: Text.AlignRight
                            verticalAlignment: Text.AlignVCenter
                        }
                    }
                }

                Grid {
                    id: contributionGrid
                    x: 40
                    y: 27
                    rows: 7
                    flow: Grid.TopToBottom
                    rowSpacing: heatmap.tileGap
                    columnSpacing: heatmap.tileGap

                    Repeater {
                        model: root.contributionDays

                        Rectangle {
                            required property var modelData
                            readonly property int level: modelData ? Math.max(0, Math.min(4, modelData.level || 0)) : 0
                            width: heatmap.tileSize
                            height: heatmap.tileSize
                            radius: 3
                            color: modelData ? root.levelColors[level] : "transparent"
                            border.width: 0
                        }
                    }
                }

                StyledText {
                    anchors {
                        left: parent.left
                        bottom: parent.bottom
                    }
                    text: "@" + root.configEntry.username + " · GitHub contributions"
                    color: Appearance.colors.colOnLayer0
                    font.pixelSize: 10
                    style: Text.Outline
                    styleColor: "#d0000000"
                }

                Row {
                    anchors {
                        right: parent.right
                        bottom: parent.bottom
                    }
                    spacing: 4

                    StyledText {
                        anchors.verticalCenter: parent.verticalCenter
                        text: "Less"
                        color: Appearance.colors.colOnLayer0
                        font.pixelSize: 10
                        style: Text.Outline
                        styleColor: "#d0000000"
                    }

                    Repeater {
                        model: root.levelColors

                        Rectangle {
                            required property color modelData
                            anchors.verticalCenter: parent.verticalCenter
                            width: 10
                            height: 10
                            radius: 3
                            color: modelData
                            border.width: 0
                        }
                    }

                    StyledText {
                        anchors.verticalCenter: parent.verticalCenter
                        text: "More"
                        color: Appearance.colors.colOnLayer0
                        font.pixelSize: 10
                        style: Text.Outline
                        styleColor: "#d0000000"
                    }
                }
            }

            Column {
                anchors.centerIn: parent
                spacing: 7
                visible: root.loading || root.loadFailed

                MaterialSymbol {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: root.loadFailed ? "cloud_off" : "progress_activity"
                    iconSize: 28
                    color: root.loadFailed ? Appearance.colors.colError : root.githubGreen
                }

                StyledText {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: root.loadFailed ? "Could not load GitHub contributions" : "Loading contributions…"
                    color: Appearance.colors.colOnLayer0
                    font.pixelSize: 12
                }
            }
        }

    }
}
