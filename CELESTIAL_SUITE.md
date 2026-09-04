# Celestial desktop suite

This optional overlay groups the experimental Quickshell redesign so each feature
can be reviewed or reverted independently.

| Feature | Main files |
| --- | --- |
| Expandable Now Playing | `MiniVisualizer.qml`, `MediaControls.qml`, `Cava.qml` |
| Constellation workspaces | `Workspaces.qml` |
| Celestial control center | `sidebarRight/` |
| Meteor notifications | `NotificationGroup.qml`, `NotificationUnreadCount.qml` |
| Moon battery | `BatteryIndicator.qml`, `CelestialStatusRow.qml` |
| Cosmic OSD | `OsdValueIndicator.qml` |
| Orbit launcher | `SearchWidget.qml` |
| Celestial lock screen | `LockSurface.qml` |
| Smart widget visibility | `Background.qml`, `Config.qml` |
| Wallpaper-aware transitions | widget and panel color behaviors; existing Matugen wallpaper extraction is retained |
| Focus mode | `FocusOrbit.qml`, `TimerService.qml` |
| Performance refinement | `Cava.qml`, `celestial_output_config.txt`, `NetworkTraffic.qml` |

Desktop widgets accept an optional `screenList` in
`~/.config/illogical-impulse/config.json`. An empty list shows the widget on
every monitor; for example, `["eDP-1"]` restricts it to the laptop display.
