import QtQuick
import qs.services
import qs.modules.common
import qs.modules.common.widgets

MouseArea {
    id: root
    readonly property real progress: 1 - Math.max(0, Math.min(1, TimerService.pomodoroSecondsLeft / Math.max(1, TimerService.pomodoroLapDuration)))
    implicitWidth: 35
    implicitHeight: 35
    hoverEnabled: true
    acceptedButtons: Qt.LeftButton | Qt.RightButton
    cursorShape: Qt.PointingHandCursor
    onClicked: event => event.button === Qt.RightButton ? TimerService.resetPomodoro() : TimerService.togglePomodoro()

    Canvas {
        id: orbit
        anchors.fill: parent
        antialiasing: true
        onPaint: {
            const ctx = getContext("2d");
            const cx = width / 2;
            const cy = height / 2;
            const radius = Math.min(width, height) / 2 - 4;
            ctx.clearRect(0, 0, width, height);
            ctx.beginPath();
            ctx.arc(cx, cy, radius, 0, Math.PI * 2);
            ctx.strokeStyle = Qt.rgba(Appearance.m3colors.m3primary.r, Appearance.m3colors.m3primary.g, Appearance.m3colors.m3primary.b, 0.22);
            ctx.lineWidth = 1.5;
            ctx.stroke();
            ctx.beginPath();
            ctx.arc(cx, cy, radius, -Math.PI / 2, -Math.PI / 2 + Math.PI * 2 * root.progress);
            ctx.strokeStyle = TimerService.pomodoroBreak ? Appearance.m3colors.m3tertiary : Appearance.m3colors.m3primary;
            ctx.lineWidth = 2.8;
            ctx.lineCap = "round";
            ctx.stroke();
            const angle = -Math.PI / 2 + Math.PI * 2 * root.progress;
            ctx.beginPath();
            ctx.arc(cx + Math.cos(angle) * radius, cy + Math.sin(angle) * radius, 2.4, 0, Math.PI * 2);
            ctx.fillStyle = Appearance.m3colors.m3tertiary;
            ctx.fill();
        }
        Connections { target: TimerService; function onPomodoroSecondsLeftChanged() { orbit.requestPaint(); } }
    }
    MaterialSymbol {
        anchors.centerIn: parent
        text: TimerService.pomodoroBreak ? "coffee" : "flare"
        iconSize: 15
        color: Appearance.colors.colOnLayer0
    }
}
