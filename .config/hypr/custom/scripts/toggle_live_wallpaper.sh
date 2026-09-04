#!/usr/bin/env bash
set -euo pipefail

state_dir="${XDG_STATE_HOME:-$HOME/.local/state}"
selection_file="$state_dir/live-wallpaper-selection"
wall_dir="$HOME/.local/share/live-wallpapers"
switchwall="$HOME/.config/quickshell/ii/scripts/colors/switchwall.sh"
mkdir -p "$state_dir" "$wall_dir"

mapfile -d '' wallpapers < <(find "$wall_dir" -maxdepth 1 -type f \
    \( -iname '*.mp4' -o -iname '*.webm' -o -iname '*.mkv' -o -iname '*.mov' \
    -o -iname '*.avi' -o -iname '*.gif' \) -printf '%f\0' | sort -z)

if ((${#wallpapers[@]} == 0)); then
    notify-send -a "Live Wallpaper" "No live wallpapers found" "$wall_dir" 2>/dev/null || true
    exit 1
fi

current="$(sed -n '1p' "$selection_file" 2>/dev/null || true)"
if [[ -n "$current" ]]; then
    current="$(basename -- "$current")"
fi
next_index=0
for index in "${!wallpapers[@]}"; do
    if [[ "${wallpapers[$index]}" == "$current" ]]; then
        next_index=$(((index + 1) % ${#wallpapers[@]}))
        break
    fi
done

next="${wallpapers[$next_index]}"
printf '%s\n' "$next" >"$selection_file"
"$switchwall" --image "$wall_dir/$next"
notify-send -a "Live Wallpaper" "Wallpaper switched" "$next" 2>/dev/null || true
