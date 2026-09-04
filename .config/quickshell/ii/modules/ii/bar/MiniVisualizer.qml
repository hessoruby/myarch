pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Mpris
import qs.services
import qs.modules.common
import qs.modules.common.functions

Item {
    id: root

    readonly property MprisPlayer activePlayer: MprisController.activePlayer
    readonly property bool playing: MprisController.isPlaying
    property var visualizerPoints: []
    property real phase: 0

    implicitWidth: 132
    implicitHeight: 34

    function resetPoints() {
        const resting = [];
        for (let i = 0; i < 17; ++i)
            resting.push(0.05 + 0.025 * Math.sin(i * 1.41));
        visualizerPoints = resting;
        constellation.requestPaint();
    }

    Component.onCompleted: resetPoints()
    onPlayingChanged: {
        if (!playing) resetPoints();
    }

    Process {
        id: cavaProc
        running: root.playing && root.visible
        command: ["cava", "-p", FileUtils.trimFileProtocol(Quickshell.shellPath("scripts/cava/raw_output_config.txt"))]
        stdout: SplitParser {
            onRead: data => {
                const raw = data.split(";").map(value => Number(value.trim())).filter(value => !isNaN(value));
                if (raw.length === 0) return;

                const next = [];
                const count = 17;
                for (let i = 0; i < count; ++i) {
                    const rawIndex = Math.min(raw.length - 1, Math.floor(i * raw.length / count));
                    const target = Math.max(0, Math.min(1, raw[rawIndex] / 1000));
                    const previous = root.visualizerPoints[i] ?? 0;
                    next.push(previous * 0.48 + target * 0.52);
                }
                root.visualizerPoints = next;
                root.phase += 0.12;
                constellation.requestPaint();
            }
        }
    }

    Timer {
        interval: 650
        repeat: true
        running: !root.playing
        onTriggered: {
            root.phase += 0.16;
            constellation.requestPaint();
        }
    }

    Canvas {
        id: constellation
        anchors.fill: parent
        antialiasing: true

        onPaint: {
            const context = getContext("2d");
            const points = root.visualizerPoints;
            const count = 17;
            const usableWidth = width - 8;
            const centerY = height / 2;
            const primary = Appearance.m3colors.m3primary;
            const tertiary = Appearance.m3colors.m3tertiary;

            context.clearRect(0, 0, width, height);
            if (points.length < count) return;

            context.beginPath();
            for (let i = 0; i < count; ++i) {
                const amplitude = points[i];
                const x = 4 + i * usableWidth / (count - 1);
                const direction = i % 2 === 0 ? -1 : 1;
                const y = centerY + direction * amplitude * 11 + Math.sin(root.phase + i * 0.82) * (root.playing ? 1.4 : 0.55);
                if (i === 0) context.moveTo(x, y);
                else context.lineTo(x, y);
            }
            context.lineWidth = 1.15;
            context.strokeStyle = Qt.rgba(primary.r, primary.g, primary.b, root.playing ? 0.58 : 0.24);
            context.stroke();

            for (let i = 0; i < count; ++i) {
                const amplitude = points[i];
                const mix = i / (count - 1);
                const x = 4 + i * usableWidth / (count - 1);
                const direction = i % 2 === 0 ? -1 : 1;
                const y = centerY + direction * amplitude * 11 + Math.sin(root.phase + i * 0.82) * (root.playing ? 1.4 : 0.55);
                const red = primary.r * (1 - mix) + tertiary.r * mix;
                const green = primary.g * (1 - mix) + tertiary.g * mix;
                const blue = primary.b * (1 - mix) + tertiary.b * mix;
                const radius = 1.25 + amplitude * 2.25 + (i % 5 === 0 ? 0.45 : 0);

                context.beginPath();
                context.arc(x, y, radius + 2.2, 0, Math.PI * 2);
                context.fillStyle = Qt.rgba(red, green, blue, root.playing ? 0.13 : 0.05);
                context.fill();

                context.beginPath();
                context.arc(x, y, radius, 0, Math.PI * 2);
                context.fillStyle = Qt.rgba(red, green, blue, root.playing ? 0.96 : 0.48);
                context.fill();

                if (amplitude > 0.42) {
                    context.beginPath();
                    context.moveTo(x - radius - 2, y);
                    context.lineTo(x + radius + 2, y);
                    context.moveTo(x, y - radius - 2);
                    context.lineTo(x, y + radius + 2);
                    context.lineWidth = 0.75;
                    context.strokeStyle = Qt.rgba(red, green, blue, 0.55);
                    context.stroke();
                }
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        enabled: root.activePlayer !== null
        onClicked: MprisController.togglePlaying()
    }
}
