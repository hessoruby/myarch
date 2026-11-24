#!/usr/bin/env bash
# Event-driven monitor watcher for live wallpaper restoration.
# Listens to Hyprland's socket2 for zero-CPU idle monitoring.
set -euo pipefail

state_dir="${XDG_STATE_HOME:-$HOME/.local/state}"
lock_file="$state_dir/watch-wallpaper-monitors.lock"
restore_script="$HOME/.config/hypr/custom/scripts/__restore_video_wallpaper.sh"

mkdir -p "$state_dir"
exec 9>"$lock_file"
flock -n 9 || exit 0

# Python event-driven listener on Hyprland IPC socket2
exec python3 -u -c '
import os, socket, subprocess, sys, time

xdg_runtime = os.environ.get("XDG_RUNTIME_DIR", f"/run/user/{os.getuid()}")
restore_script = os.path.expanduser("~/.config/hypr/custom/scripts/__restore_video_wallpaper.sh")

def find_socket():
    signature = os.environ.get("HYPRLAND_INSTANCE_SIGNATURE")
    if not signature:
        return None
    path = os.path.join(xdg_runtime, "hypr", signature, ".socket2.sock")
    return path if os.path.exists(path) else None

sock_path = find_socket()
for _ in range(15):
    if sock_path:
        break
    time.sleep(2)
    sock_path = find_socket()
if not sock_path:
    sys.exit("Hyprland event socket was not found for this session")

s = socket.socket(socket.AF_UNIX, socket.SOCK_STREAM)
try:
    s.connect(sock_path)
except Exception as e:
    sys.exit(1)

buffer = ""
last_restore = 0
while True:
    try:
        data = s.recv(4096).decode("utf-8", errors="ignore")
        if not data:
            break
        buffer += data
        while "\n" in buffer:
            line, buffer = buffer.split("\n", 1)
            line = line.strip()
            if line.startswith("monitoradded>>") or line.startswith("monitorremoved>>"):
                now = time.time()
                # Debounce rapid monitor events (1.5s window)
                if now - last_restore > 1.5:
                    last_restore = now
                    time.sleep(0.5)
                    subprocess.Popen([restore_script], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    except Exception:
        break
'
