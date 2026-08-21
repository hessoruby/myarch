-- This file will not be overwritten across dots-hyprland updates.
-- The file name is for the sake of organization and does not matter
-- See the corresponding files in ~/.config/hypr/hyprland for examples

-- Live Wallpaper: Switch dynamically discovered wallpapers
hl.bind("SUPER + Insert",
    hl.dsp.exec_cmd("$HOME/.config/hypr/custom/scripts/toggle_live_wallpaper.sh"),
    { description = "Wallpaper: Switch live wallpaper" })

-- Night Light: Toggle warm display color temperature (Hyprsunset)
hl.bind("SUPER + ALT + N",
    hl.dsp.exec_cmd("$HOME/.config/hypr/custom/scripts/toggle_nightlight.sh"),
    { description = "Display: Toggle night light" })

-- Game Mode: Pause live wallpaper and set performance power profile
hl.bind("SUPER + F10",
    hl.dsp.exec_cmd("$HOME/.config/hypr/custom/scripts/game_mode_toggle.sh"),
    { description = "Performance: Toggle Game Mode" })

-- VR Workspace: Launch Immersed / ALVR for Meta Quest
hl.bind("SUPER + F11",
    hl.dsp.exec_cmd("$HOME/.config/hypr/custom/scripts/launch_vr_workspace.sh"),
    { description = "VR: Launch Mixed Reality workspace" })
