#!/usr/bin/env bash
# Feather — child-side video library launcher.
# Lists ~/Videos in fuzzel (dmenu mode) and plays the choice in mpv.
# Bind it in Sway, e.g.:  bindsym $mod+v exec feather-videos
set -eu

VIDEO_DIR="${FEATHER_VIDEO_DIR:-${HOME}/Videos}"

command -v fuzzel >/dev/null 2>&1 || { printf 'fuzzel not installed\n' >&2; exit 1; }
command -v mpv >/dev/null 2>&1 || { printf 'mpv not installed\n' >&2; exit 1; }
mkdir -p "$VIDEO_DIR"

# Newest first, friendly relative names, common containers only.
list="$(cd "$VIDEO_DIR" && find . -type f \
  \( -iname '*.mp4' -o -iname '*.mkv' -o -iname '*.webm' -o -iname '*.mov' \) \
  -printf '%T@ %P\n' 2>/dev/null | sort -rn | cut -d' ' -f2-)"

if [ -z "$list" ]; then
  printf 'No videos yet\n' | fuzzel --dmenu --prompt='Videos: ' >/dev/null || true
  exit 0
fi

choice="$(printf '%s\n' "$list" | fuzzel --dmenu --prompt='Videos: ' --lines=12)" || exit 0
[ -n "$choice" ] || exit 0

exec mpv -- "${VIDEO_DIR}/${choice}"
