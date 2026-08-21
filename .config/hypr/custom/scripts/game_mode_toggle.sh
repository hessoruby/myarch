#!/usr/bin/env bash
# Toggle Game Mode: pauses live wallpaper and sets performance power profile
set -euo pipefail

STATE_FILE="${XDG_STATE_HOME:-$HOME/.local/state}/gamemode-active"

if [ -f "$STATE_FILE" ]; then
    # Disable Game Mode
    rm -f "$STATE_FILE"
    if pidof mpvpaper >/dev/null 2>&1; then
        kill -CONT $(pidof mpvpaper) 2>/dev/null || true
    fi
    if command -v powerprofilesctl >/dev/null 2>&1; then
        powerprofilesctl set balanced 2>/dev/null || true
    fi
    notify-send -a "Game Mode" -i "applications-games" "Game Mode Disabled" "Live wallpaper resumed • Power profile: Balanced"
else
    # Enable Game Mode
    mkdir -p "$(dirname "$STATE_FILE")"
    touch "$STATE_FILE"
    if pidof mpvpaper >/dev/null 2>&1; then
        kill -STOP $(pidof mpvpaper) 2>/dev/null || true
    fi
    if command -v powerprofilesctl >/dev/null 2>&1; then
        powerprofilesctl set performance 2>/dev/null || true
    fi
    notify-send -a "Game Mode" -i "applications-games" "Game Mode Enabled" "Live wallpaper paused • Power profile: Performance"
fi
