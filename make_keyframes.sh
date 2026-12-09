#!/usr/bin/env bash
# NOTE (make.fun rules): this file IS part of the program that made
# video.mp4 / keyframes.jpg — it lives in the repository root so the
# video's source is in the repo. Its input stills
# (stills/still-*.png, the original art) are NOT in the repository:
# the bounty rules forbid still-*.png files in the repo, and the
# intermediate still-*.png frames this script extracts go to a temp
# dir that is deleted. Run this script from the workdir (the parent
# of this repo directory) with repo/video.mp4 available; it writes
# repo/keyframes.jpg next to itself. (WORKDIR below resolves to the
# parent of this script's directory, so it works both as
# scripts/make_keyframes.sh and as here.)
# make_keyframes.sh — build keyframes.jpg from video.mp4 with EXACTLY the
# commands the bounty rules prescribe (ffmpeg + ffprobe + awk).
#
# Output: workdir/repo/keyframes.jpg — 1004x886 JPEG, 8 stills in time
# order, 4 across x 2 down, each fitted inside 248x441 on black.
# Still i is taken at (i+0.5)*duration/8: the first 1/16 into the video,
# each next one 1/8 later.
#
# The intermediate still-*.png files are written to a temp dir and
# deleted — they must NEVER enter the repository.
#
# If keyframes.jpg comes out over 1 MiB, the rules say to re-run the
# final tile command with -q:v 8 instead of -q:v 3; this script does
# exactly that, automatically.
#
# Usage: ./repo/make_keyframes.sh   (run from the workdir)
set -euo pipefail

WORKDIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
REPO="$WORKDIR/repo"
VIDEO="$REPO/video.mp4"
OUT="$REPO/keyframes.jpg"

command -v ffmpeg >/dev/null || { echo "ffmpeg not found" >&2; exit 1; }
command -v ffprobe >/dev/null || { echo "ffprobe not found" >&2; exit 1; }
[ -f "$VIDEO" ] || { echo "missing video: $VIDEO" >&2; exit 1; }

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
cd "$TMP"

# --- EXACT commands from the rules (paths made absolute) ---
D=$(ffprobe -v error -show_entries format=duration -of csv=p=0 "$VIDEO")
for i in 0 1 2 3 4 5 6 7; do
  T=$(awk -v i=$i -v d="$D" 'BEGIN { printf "%.3f", (i + 0.5) * d / 8 }')
  ffmpeg -v error -y -ss "$T" -i "$VIDEO" -frames:v 1 \
    -vf "scale=248:441:force_original_aspect_ratio=decrease,pad=248:441:(ow-iw)/2:(oh-ih)/2:black" still-$i.png
done
ffmpeg -v error -y -i still-%d.png -vf "tile=4x2:padding=4:color=black" -frames:v 1 -q:v 3 "$OUT"
# --- end of exact commands ---

SIZE="$(stat -c%s "$OUT")"
if [ "$SIZE" -gt 1048576 ]; then
    echo "keyframes.jpg is $SIZE bytes (> 1 MiB); re-tiling with -q:v 8 per rules"
    ffmpeg -v error -y -i still-%d.png -vf "tile=4x2:padding=4:color=black" -frames:v 1 -q:v 8 "$OUT"
    SIZE="$(stat -c%s "$OUT")"
fi

DIM="$(ffprobe -v error -select_streams v:0 -show_entries stream=width,height -of csv=p=0 "$OUT")"
echo "built: $OUT"
echo "  dimensions: ${DIM} (want 1004x886)  size: ${SIZE} bytes (gate <= 1048576)"
[ "$SIZE" -le 1048576 ] || { echo "STILL over 1 MiB after -q:v 8" >&2; exit 1; }
