pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import qs.services

Singleton {
    id: root

    property real downloadBytesPerSecond: 0
    property real uploadBytesPerSecond: 0
    property real previousRxBytes: -1
    property real previousTxBytes: -1
    property real previousSampleTime: 0

    readonly property real totalBytesPerSecond: downloadBytesPerSecond + uploadBytesPerSecond
    readonly property bool active: totalBytesPerSecond > 1024

    function formatRate(bytes, compact) {
        const value = Math.max(0, bytes);
        if (compact) {
            if (value < 1024) return value < 64 ? "0" : Math.round(value) + "B";
            if (value < 1024 * 1024) return Math.round(value / 1024) + "K";
            if (value < 1024 * 1024 * 1024) return (value / (1024 * 1024)).toFixed(value < 10 * 1024 * 1024 ? 1 : 0) + "M";
            return (value / (1024 * 1024 * 1024)).toFixed(1) + "G";
        }
        if (value < 1024) return Math.round(value) + " B/s";
        if (value < 1024 * 1024) return (value / 1024).toFixed(value < 10 * 1024 ? 1 : 0) + " KiB/s";
        if (value < 1024 * 1024 * 1024) return (value / (1024 * 1024)).toFixed(value < 10 * 1024 * 1024 ? 1 : 0) + " MiB/s";
        return (value / (1024 * 1024 * 1024)).toFixed(1) + " GiB/s";
    }

    function sample() {
        networkStats.reload();
        const lines = networkStats.text().split("\n");
        let rxBytes = 0;
        let txBytes = 0;

        for (let i = 0; i < lines.length; ++i) {
            const match = lines[i].match(/^\s*([^:]+):\s*(\d+)(?:\s+\d+){7}\s+(\d+)/);
            if (!match || match[1].trim() === "lo") continue;
            rxBytes += Number(match[2]);
            txBytes += Number(match[3]);
        }

        const now = Date.now();
        if (previousRxBytes >= 0 && previousTxBytes >= 0 && previousSampleTime > 0) {
            const elapsed = Math.max(0.1, (now - previousSampleTime) / 1000);
            const downloadSample = Math.max(0, rxBytes - previousRxBytes) / elapsed;
            const uploadSample = Math.max(0, txBytes - previousTxBytes) / elapsed;
            downloadBytesPerSecond = downloadBytesPerSecond * 0.45 + downloadSample * 0.55;
            uploadBytesPerSecond = uploadBytesPerSecond * 0.45 + uploadSample * 0.55;
        }

        previousRxBytes = rxBytes;
        previousTxBytes = txBytes;
        previousSampleTime = now;
    }

    Timer {
        interval: 1
        repeat: true
        running: true
        onTriggered: {
            root.sample();
            interval = Battery.available && !Battery.isPluggedIn ? 2500 : 1000;
        }
    }

    FileView {
        id: networkStats
        path: "/proc/net/dev"
    }
}
