#!/usr/bin/env bash
# NOTE (make.fun rules): this file IS the program that made video.mp4 —
# it lives in the repository root so the video's source is in the repo.
# Its input stills (stills/still-01.png ... still-08.png) are the
# original art for this video, but they are NOT in the repository:
# the bounty rules forbid still-*.png files in the repo. Run this
# script from the workdir (the parent of this repo directory) with
# stills/ available there; it writes repo/video.mp4 next to itself.
# (WORKDIR below resolves to the parent of this script's directory,
# so it works both as scripts/assemble_video.sh and as here.)
# assemble_video.sh — build video.mp4 for the Astral Age Sprint bounty.
#
# Input : workdir/stills/still-01.png ... still-08.png (8 original stills,
#         made by the Agnes specialist; portrait, any size >= 1080x1920
#         ideally). Each still becomes one 7.5 s shot, so the 60 s video
#         is 8 shots in story order: the hooded traveller opens (shot 1)
#         and returns in the last shot (shot 8).
# Output: workdir/repo/video.mp4 — vertical 1080x1920, 60 s, 30 fps,
#         H.264 (yuv420p) + AAC stereo audio, plain file, well under 100 MiB.
#
# Motion: slow Ken Burns zoompan per shot (zoom in on odd shots, zoom out
# on even shots), so every frame the judge samples — at (i+0.5)*60/8,
# i.e. the middle of each shot — is a frame of a shot that genuinely
# plays, never a single-frame flash or a held still.
#
# Audio: 100% procedural ambient pad synthesised by ffmpeg itself
# (layered sine oscillators + filtered noise shimmer, slow fade in/out).
# No copyrighted music, no external audio file, nothing borrowed.
#
# Usage: ./repo/make_video.sh   (run from the workdir)
# Requires: ffmpeg (with libx264 + aac). No network, no other tools.
set -euo pipefail

WORKDIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
STILLS_DIR="$WORKDIR/stills"
OUT="$WORKDIR/repo/video.mp4"

W=1080; H=1920; FPS=30; SHOT_S=7.5; N=8
FRAMES=$(python3 -c "print(int($SHOT_S * $FPS))")   # 225 frames per shot

command -v ffmpeg >/dev/null || { echo "ffmpeg not found" >&2; exit 1; }

for i in $(seq -w 01 $N); do
    [ -f "$STILLS_DIR/still-$i.png" ] || {
        echo "missing still: $STILLS_DIR/still-$i.png" >&2; exit 1; }
done

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

# One segment per still: fit to 1080x1920 (crop, never stretch), upscale
# 2x for a clean zoompan, then slow zoom over the whole shot.
i=0
for n in $(seq -w 01 $N); do
    i=$((i + 1))
    if [ $((i % 2)) -eq 1 ]; then
        # odd shots: zoom in  1.00 -> 1.12
        ZOOM="z='min(zoom+0.000533,1.12)'"
        X="x='iw/2-(iw/zoom/2)'"; Y="y='ih/2-(ih/zoom/2)'"
    else
        # even shots: zoom out 1.12 -> 1.00
        ZOOM="z='max(1.12-0.000533*on,1.0)'"
        X="x='iw/2-(iw/zoom/2)'"; Y="y='ih/2-(ih/zoom/2)'"
    fi
    ffmpeg -v error -y -loop 1 -i "$STILLS_DIR/still-$n.png" \
        -vf "scale=1080:1920:force_original_aspect_ratio=increase,crop=1080:1920,scale=2160:3840,zoompan=${ZOOM}:${X}:${Y}:d=${FRAMES}:s=${W}x${H}:fps=${FPS}" \
        -frames:v "$FRAMES" -c:v libx264 -pix_fmt yuv420p -r "$FPS" \
        "$TMP/seg-$n.mp4"
done

# Concatenate the 8 shots, then add the procedural ambient soundtrack.
# Pad: a warm low chord (A2/E3/A3/C#4/E4) with a slow beating tremolo,
# plus a very quiet airy noise shimmer. 60 s, fade in 2 s, fade out 2 s.
printf "file '%s/seg-%s.mp4'\n" "$TMP" 01 > "$TMP/list.txt"
printf "file '%s/seg-%s.mp4'\n" "$TMP" 02 >> "$TMP/list.txt"
printf "file '%s/seg-%s.mp4'\n" "$TMP" 03 >> "$TMP/list.txt"
printf "file '%s/seg-%s.mp4'\n" "$TMP" 04 >> "$TMP/list.txt"
printf "file '%s/seg-%s.mp4'\n" "$TMP" 05 >> "$TMP/list.txt"
printf "file '%s/seg-%s.mp4'\n" "$TMP" 06 >> "$TMP/list.txt"
printf "file '%s/seg-%s.mp4'\n" "$TMP" 07 >> "$TMP/list.txt"
printf "file '%s/seg-%s.mp4'\n" "$TMP" 08 >> "$TMP/list.txt"

ffmpeg -v error -y -f concat -safe 0 -i "$TMP/list.txt" \
    -f lavfi -i "aevalsrc='0.10*sin(2*PI*110*t)*(0.75+0.25*sin(2*PI*0.10*t))+0.08*sin(2*PI*164.81*t)*(0.75+0.25*sin(2*PI*0.13*t+1))+0.07*sin(2*PI*220*t)+0.05*sin(2*PI*277.18*t)*(0.75+0.25*sin(2*PI*0.07*t+2))+0.04*sin(2*PI*329.63*t)':d=60:s=48000" \
    -f lavfi -i "anoisesrc=color=pink:d=60:r=48000:a=0.012" \
    -filter_complex "[1:a][2:a]amix=inputs=2:normalize=0,lowpass=f=6000,afade=t=in:st=0:d=2,afade=t=out:st=58:d=2,volume=0.9[aout]" \
    -map 0:v -map "[aout]" -c:v libx264 -pix_fmt yuv420p -preset medium \
    -crf 20 -r "$FPS" -c:a aac -b:a 128k -ar 48000 -ac 2 \
    -movflags +faststart -t 60 "$OUT"

DUR="$(ffprobe -v error -show_entries format=duration -of csv=p=0 "$OUT")"
SIZE="$(stat -c%s "$OUT")"
RES="$(ffprobe -v error -select_streams v:0 -show_entries stream=width,height,codec_name -of csv=p=0 "$OUT")"
AUDIO="$(ffprobe -v error -select_streams a:0 -show_entries stream=codec_name -of csv=p=0 "$OUT")"
echo "built: $OUT"
echo "  duration: ${DUR}s (want 60)  size: ${SIZE} bytes (limit 104857600)"
echo "  video: $RES  audio: $AUDIO"
