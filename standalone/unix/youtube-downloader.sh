#!/usr/bin/env bash
set -euo pipefail

if ! command -v yt-dlp >/dev/null 2>&1; then
  echo "yt-dlp is required. macOS: brew install yt-dlp ffmpeg" >&2
  echo "Ubuntu/Debian: sudo apt install ffmpeg pipx && pipx install yt-dlp" >&2
  exit 127
fi

url="${1:-}"
mode="${2:-video}"
output_dir="${3:-$PWD}"
[[ -n "$url" ]] || { echo "Usage: $0 URL [video|audio|subtitles] [OUTPUT_DIR]" >&2; exit 2; }
mkdir -p "$output_dir"
common=(--no-overwrites --no-playlist --newline --output "$output_dir/%(title)s [%(id)s].%(ext)s")

case "$mode" in
  video) yt-dlp "${common[@]}" -f "bv*[ext=mp4]+ba[ext=m4a]/b[ext=mp4]/bv*+ba/b" --merge-output-format mp4 "$url" ;;
  audio) yt-dlp "${common[@]}" -f "ba/b" -x --audio-format mp3 --audio-quality 0 "$url" ;;
  subtitles) yt-dlp "${common[@]}" --skip-download --write-subs --write-auto-subs --sub-langs "zh-Hans,zh-Hant,zh.*,en.*" --convert-subs srt "$url" ;;
  *) echo "Unsupported mode: $mode" >&2; exit 2 ;;
esac
