#!/bin/bash
# Reapply the active video wallpaper whenever Hyprland's output list changes.

set -u

state_dir="${XDG_STATE_HOME:-$HOME/.local/state}"
restore_script="$HOME/.config/hypr/custom/scripts/__restore_video_wallpaper.sh"
lock_file="$state_dir/watch-wallpaper-monitors.lock"

mkdir -p "$state_dir"
exec 9>"$lock_file"
flock -n 9 || exit 0

get_monitors() {
    hyprctl monitors -j 2>/dev/null | jq -r '.[].name' 2>/dev/null | sort
}

known_monitors="$(get_monitors)"

while true; do
    sleep 2
    monitors="$(get_monitors)"

    [ -n "$monitors" ] || continue
    [ "$monitors" = "$known_monitors" ] && continue

    # Give Hyprland a moment to finish configuring a newly connected output.
    sleep 1
    monitors="$(get_monitors)"
    [ -n "$monitors" ] || continue

    known_monitors="$monitors"
    "$restore_script" &
done
