-- This file will not be overwritten across dots-hyprland updates.
-- The file name is for the sake of organization and does not matter
-- See the corresponding files in ~/.config/hypr/hyprland for examples

-- Real compositor blur behind the itch.io portrait widget.
hl.layer_rule({ match = { namespace = "quickshell:itchPortrait" }, blur = true })
hl.layer_rule({ match = { namespace = "quickshell:itchPortrait" }, ignore_alpha = 0.18 })
