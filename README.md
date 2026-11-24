# myarch

Personal Arch Linux desktop customizations for the end-4 Hyprland and
Quickshell setup.

![Desktop](screenshots/desktop.png)
![Desktop Widgets](screenshots/desktop-widgets.png)

## Included

- Hyprland custom keybindings and layer rules
- Reliable `Super+Insert` live-wallpaper cycling
- Wallpaper discovery and an optional monitor watcher
- `add-live-wallpaper` helper command
- Night Light toggle via `hyprsunset` (`Super+Alt+N` or `nightlight` alias)
- Game Mode toggle with wallpaper suspension and power profile switching (`Super+F10` or `gamemode` alias)
- VR / Meta Quest 3 Mixed Reality launcher (`Super+F11` or `vr` alias)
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

The installer copies only paths listed in `install-files.txt`, leaving your Hyprland startup file in place. Existing files are
backed up under a unique `~/.local/state/myarch-backups/` directory before replacement.

Preview the operation without changing files:

```bash
./install.sh --dry-run
```

## Credits & Acknowledgements

This setup is built on top of and inspired by incredible projects from the open-source and Linux ricing communities:

- **[end-4 / dots-hyprland](https://github.com/end-4/dots-hyprland)** (`illogical-impulse`) — Base Hyprland & Quickshell desktop environment, dynamic theming architecture, and custom configuration structure.
- **[Hyprland](https://github.com/hyprwm/Hyprland)** by Vaxry & contributors — Dynamic tiling Wayland compositor.
- **[Quickshell](https://github.com/outfoxxed/quickshell)** by Outfoxxed — Highly flexible QtQuick/QML desktop shell framework.
- **[Matugen](https://github.com/InioX/matugen)** by InioX — Material You color palette generator for dynamic wallpaper-matching themes.
- **[mpvpaper](https://github.com/GhostNaN/mpvpaper)** by GhostNaN — Video wallpaper utility for Wayland.
- **[hyprsunset](https://github.com/hyprwm/hyprsunset)** — Blue light filter & color temperature utility for Hyprland.
- **[cava](https://github.com/karlstav/cava)** by Karl Stavestrand — Console audio visualizer powering reactive desktop elements.
- **[Fastfetch](https://github.com/fastfetch-cli/fastfetch)** by Linus Dierheimer — High-performance system information tool.
- **[Starship](https://starship.rs/)** & **[Fish Shell](https://fishshell.com/)** — Fast customizable prompt and modern interactive command line.
- **[Kitty](https://github.com/kovidgoyal/kitty)** by Kovid Goyal — GPU-accelerated terminal emulator.
- **[cliphist](https://github.com/sentriz/cliphist)** & **[Fuzzel](https://codeberg.org/dnkl/fuzzel)** — Wayland clipboard history management and lightweight app launcher.
- **Artwork & Media**:
  - Starry Night anime aesthetic wallpaper illustration by **[@hopestudio](https://x.com/hopestudio)** (featured in screenshots).
  - Saiki Kusuo artwork (*The Disastrous Life of Saiki K.*) by Shūichi Asō.


## Scope and verification

This repository contains personal configuration overlays. The Quickshell heatmap,
celestial widgets, and application launchers shown in the screenshots depend on
an existing end-4 installation; their QML implementations are not included here.
The installer does not modify that installation's `Config.qml` or set its GitHub
username. Configure those upstream widgets separately.

Run `bash -n install.sh` and `bash install.sh --dry-run` before installing. A dry
run validates the distribution files without changing your desktop. Visual and
hardware behavior still needs testing in a compatible Hyprland session.
