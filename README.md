# myarch

Personal Arch Linux desktop customizations for the end-4 Hyprland and
Quickshell setup.

## Included

- Hyprland custom keybindings, startup hooks, and layer rules
- Reliable `Super+Insert` live-wallpaper cycling
- Automatic live-wallpaper discovery and multi-monitor restoration
- `add-live-wallpaper` helper command
- Quickshell GitHub contribution heatmap
- Customized clock, alarm, itch.io widget, lock screen, and background layout

## Live wallpapers

Wallpaper media is intentionally not committed. Put supported files in:

```text
~/.local/share/live-wallpapers
```

Or add one with:

```bash
add-live-wallpaper /path/to/wallpaper.mp4
```

Supported formats are MP4, WebM, MKV, MOV, AVI, and GIF. Press
`Super+Insert` to cycle through them.

## Dependencies

- Hyprland
- Quickshell with the end-4 `ii` configuration
- `mpvpaper`
- `jq`, `flock`, and standard GNU/Linux utilities

The tracked paths mirror their locations under `$HOME`, making it clear where
each customization belongs. Review differences before copying these files onto
another installation.
