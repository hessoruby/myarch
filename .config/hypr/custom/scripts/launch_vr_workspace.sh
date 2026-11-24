#!/usr/bin/env bash
# Quick launcher for VR / Mixed Reality Workspace (Immersed / ALVR)
set -euo pipefail

immersed_path="$(command -v immersed || true)"
alvr_path="$(command -v alvr || true)"
immersed_path="${immersed_path:-$HOME/.local/bin/immersed}"
alvr_path="${alvr_path:-$HOME/.local/bin/alvr}"

if [[ -x "$immersed_path" ]]; then
    notify-send -a "VR Workspace" -i "input-gaming" "Launching Immersed" "Starting Mixed Reality Remote Desktop..."
    if command -v powerprofilesctl >/dev/null 2>&1; then
        powerprofilesctl set performance 2>/dev/null || true
    fi
    exec "$immersed_path"
elif [[ -x "$alvr_path" ]]; then
    notify-send -a "VR Workspace" -i "input-gaming" "Launching ALVR" "Starting SteamVR streaming..."
    exec "$alvr_path"
else
    notify-send -u critical -a "VR Workspace" "VR Software Not Found" "Please install Immersed or ALVR."
    exit 1
fi
