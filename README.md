# myarch

Personal Arch Linux desktop customizations for the end-4 Hyprland and
Quickshell setup.

![Desktop](screenshots/desktop.png)
![Desktop Widgets](screenshots/desktop-widgets.png)

## Included

- Hyprland custom keybindings, startup hooks, and layer rules
- Reliable `Super+Insert` live-wallpaper cycling
- Automatic live-wallpaper discovery and multi-monitor restoration
- `add-live-wallpaper` helper command
- Night Light toggle via `hyprsunset` (`Super+Alt+N` or `nightlight` alias)
- Game Mode toggle with wallpaper suspension and power profile switching (`Super+F10` or `gamemode` alias)
- VR / Meta Quest 3 Mixed Reality launcher (`Super+F11` or `vr` alias)
- Quickshell GitHub contribution heatmap
- Celestial day/night clock with alarm, reactive audio constellation, and network comet
- Crisp ChatGPT launcher icon, itch.io widget, lock screen, and background layout
- Fastfetch system dashboard with boot time, dual GPUs, zram, disk, battery, and network status
- Interactive Fish shell with a single startup dashboard, Starship, workflow aliases, and enhanced `eza` commands
- Kitty layout with tuned opacity, padding, tabs, splits, navigation, and font sizing

## Keybindings & Shortcuts

| Shortcut | Description |
| :--- | :--- |
| `Super + Insert` | Cycle live wallpapers dynamically |
| `Super + Alt + N` | Toggle Night Light (Hyprsunset 3800K) |
| `Super + F10` | Toggle Game Mode (pause wallpaper & set CPU/GPU Performance) |
| `Super + F11` | Launch VR / Mixed Reality Workspace (Immersed) |
| `Super + V` | Search clipboard history (cliphist + fuzzel) |
| `Super + S` | Toggle special scratchpad workspace |

## Live Wallpapers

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
- `hyprsunset`
- `powerprofilesctl`
- `cliphist`, `fuzzel`, `fastfetch`, `fish`, `starship`, `cava`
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
