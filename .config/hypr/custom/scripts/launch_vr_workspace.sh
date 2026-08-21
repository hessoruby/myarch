#!/usr/bin/env bash
# Quick launcher for VR / Mixed Reality Workspace (Immersed / ALVR)
set -euo pipefail

if command -v immersed >/dev/null 2>&1 || [ -f "$HOME/.local/bin/immersed" ]; then
    notify-send -a "VR Workspace" -i "input-gaming" "Launching Immersed" "Starting Mixed Reality Remote Desktop..."
    if command -v powerprofilesctl >/dev/null 2>&1; then
        powerprofilesctl set performance 2>/dev/null || true
    fi
    exec "${HOME}/.local/bin/immersed"
elif command -v alvr >/dev/null 2>&1 || [ -f "$HOME/.local/bin/alvr" ]; then
    notify-send -a "VR Workspace" -i "input-gaming" "Launching ALVR" "Starting SteamVR streaming..."
    exec alvr
else
    notify-send -u critical -a "VR Workspace" "VR Software Not Found" "Please install Immersed or ALVR."
fi
