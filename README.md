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

## Install

Clone the repository and run:

```bash
./install.sh
```

The installer copies only the tracked customization files. Existing files are
backed up under `~/.local/state/myarch-backups/` before replacement. Set a
different GitHub username for the heatmap if it does not match your Linux user:

```bash
MYARCH_GITHUB_USERNAME=your-github-name ./install.sh
```

Preview the operation without changing files:

```bash
./install.sh --dry-run
```
