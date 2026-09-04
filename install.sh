#!/usr/bin/env bash
set -euo pipefail

repo_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
backup_root="${XDG_STATE_HOME:-$HOME/.local/state}/myarch-backups/$(date +%Y%m%d-%H%M%S)"
github_username="${MYARCH_GITHUB_USERNAME:-${USER:-}}"
dry_run=false

if [[ "${1:-}" == "--dry-run" ]]; then
    dry_run=true
elif (($# != 0)); then
    printf 'Usage: %s [--dry-run]\n' "$0" >&2
    exit 2
fi

for command in bash cp install sed; do
    command -v "$command" >/dev/null || {
        printf 'Missing required command: %s\n' "$command" >&2
        exit 1
    }
done

mapfile -d '' files < <(
    cd "$repo_dir"
    find .config .local -type f -print0 | sort -z
)

printf 'Installing %d customization files into %s\n' "${#files[@]}" "$HOME"
for relative in "${files[@]}"; do
    source_file="$repo_dir/$relative"
    target_file="$HOME/$relative"

    if $dry_run; then
        printf '  %s\n' "$target_file"
        continue
    fi

    if [[ -e "$target_file" ]] && ! cmp -s "$source_file" "$target_file"; then
        backup_file="$backup_root/$relative"
        mkdir -p "$(dirname -- "$backup_file")"
        cp -a -- "$target_file" "$backup_file"
    fi

    install -D -m "$(stat -c '%a' "$source_file")" -- "$source_file" "$target_file"
done

if ! $dry_run; then
    config_file="$HOME/.config/quickshell/ii/modules/common/Config.qml"
    if [[ -f "$config_file" ]]; then
        sed -i "s/__MYARCH_GITHUB_USERNAME__/${github_username//\//\\/}/g" "$config_file"
    fi
    printf 'Installed successfully. Backups, when needed: %s\n' "$backup_root"
    printf 'Add live wallpapers with: add-live-wallpaper /path/to/video.mp4\n'
fi
