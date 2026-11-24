#!/usr/bin/env bash
set -euo pipefail

state_dir="${XDG_STATE_HOME:-$HOME/.local/state}"
selection_file="$state_dir/live-wallpaper-selection"
wall_dir="$HOME/.local/share/live-wallpapers"
log="$state_dir/mpvpaper.log"
lock_file="$state_dir/live-wallpaper.lock"
player="$(command -v mpvpaper || true)"
player="${player:-$HOME/.local/bin/mpvpaper}"
mkdir -p "$state_dir" "$wall_dir"
if [[ ! -x "$player" ]]; then
    printf 'mpvpaper executable not found\n' >"$log"
    exit 1
fi
exec 9>"$lock_file"
flock -w 5 9 || exit 1

mapfile -d '' wallpapers < <(find "$wall_dir" -maxdepth 1 -type f \
    \( -iname '*.mp4' -o -iname '*.webm' -o -iname '*.mkv' -o -iname '*.mov' \
    -o -iname '*.avi' -o -iname '*.gif' \) -printf '%f\0' | sort -z)

if ((${#wallpapers[@]} == 0)); then
    notify-send -a "Live Wallpaper" "No live wallpapers found" "$wall_dir" 2>/dev/null || true
    exit 1
fi

selected="$(sed -n '1p' "$selection_file" 2>/dev/null || true)"
case "$selected" in
    serious) selected="serious-girl.1920x1080.mp4" ;;
    knight) selected="dark-thorn-knight.1920x1080.mp4" ;;
    crimson) selected="crimson-silence.1920x1080.mp4" ;;
    celestial) selected="celestial-veil.1920x1080.mp4" ;;
esac

wallpaper="$wall_dir/$selected"
if [[ ! -f "$wallpaper" ]]; then
    selected="${wallpapers[0]}"
    wallpaper="$wall_dir/$selected"
fi
printf '%s\n' "$selected" >"$selection_file"

pkill -TERM -x mpvpaper 2>/dev/null || true
for _ in {1..20}; do
    pgrep -x mpvpaper >/dev/null 2>&1 || break
    sleep 0.05
done
pkill -KILL -x mpvpaper 2>/dev/null || true

mapfile -t monitors < <(hyprctl monitors -j 2>/dev/null | jq -r '.[].name')
if ((${#monitors[@]} == 0)); then
    printf 'No active Hyprland monitors found.\n' >"$log"
    exit 1
fi

: >"$log"
for monitor in "${monitors[@]}"; do
    setsid -f "$player" \
        -o "no-audio loop-file=inf hwdec=auto-safe scale=bilinear dscale=bilinear interpolation=no video-sync=display-resample load-scripts=no cache=no demuxer-readahead-secs=0" \
        "$monitor" "$wallpaper" >>"$log" 2>&1 9>&-
done
