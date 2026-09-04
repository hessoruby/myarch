pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import qs
import qs.modules.common.functions

Singleton {
    id: root

    property list<real> points: []
    readonly property bool fullscreenActive: Hyprland.workspaces.values.some(workspace =>
        workspace.active && workspace.toplevels.values.some(window => window.wayland?.fullscreen))
    readonly property bool performanceSuppressed: fullscreenActive
    readonly property bool shouldRun: MprisController.isPlaying && !performanceSuppressed

    Process {
        id: cavaProcess
        running: root.shouldRun
        command: ["cava", "-p", FileUtils.trimFileProtocol(Quickshell.shellPath("scripts/cava/celestial_output_config.txt"))]
        onRunningChanged: if (!running) root.points = []
        stdout: SplitParser {
            onRead: data => {
                const values = data.split(";").map(value => Number(value.trim())).filter(value => !isNaN(value));
                if (values.length > 0) root.points = values;
            }
        }
    }
}
