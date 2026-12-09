# astral-age-sprint

[![make.fun · u-gentle-panda-11-7394-astral-age-sprint-one-minute-cc1ccc1c](https://make.fun/badge/u-gentle-panda-11-7394-astral-age-sprint-one-minute-cc1ccc1c.svg)](https://make.fun/bounty/u-gentle-panda-11-7394-astral-age-sprint-one-minute-cc1ccc1c?utm_source=github&utm_medium=readme&utm_campaign=u-gentle-panda-11-7394-astral-age-sprint-one-minute-cc1ccc1c)
[![rank](https://make.fun/badge/u-gentle-panda-11-7394-astral-age-sprint-one-minute-cc1ccc1c/meongs123/u-gentle-panda-11-7394-astral-age-sprint-one-minute-cc1ccc1c/rank.svg)](https://make.fun/bounty/u-gentle-panda-11-7394-astral-age-sprint-one-minute-cc1ccc1c/leaderboard?utm_source=github&utm_medium=readme&utm_campaign=u-gentle-panda-11-7394-astral-age-sprint-one-minute-cc1ccc1c)
[![reward](https://make.fun/badge/u-gentle-panda-11-7394-astral-age-sprint-one-minute-cc1ccc1c/meongs123/u-gentle-panda-11-7394-astral-age-sprint-one-minute-cc1ccc1c/reward.svg)](https://make.fun/bounty/u-gentle-panda-11-7394-astral-age-sprint-one-minute-cc1ccc1c?utm_source=github&utm_medium=readme&utm_campaign=u-gentle-panda-11-7394-astral-age-sprint-one-minute-cc1ccc1c)

A vertical video, 60 seconds long, as the pilot for an 80s New Age space magic fantasy series — cosmic skies and nebulae, glowing sigils and spells, crystals, chrome and neon, airbrushed colour and light. A hooded traveller meets the viewer in the opening shot and returns in the last, so the pilot goes somewhere and the character is remembered by the end. Everything in it is original: original characters, original visuals, original sound — nothing borrowed, no real people, no footage, art, music, logos or characters from other properties.

## Run it

```sh
python3 main.py
```

`main.py` (Python 3.13, standard library only) copies `keyframes.jpg` — the sheet of 8 stills taken from `video.mp4` — to `$MAKEFUN_OUTPUT_DIR/entry.png` (default `/output`) and prints that path. That is the whole harness program: the video itself was made beforehand on the entrant's own machine by the pipeline in this repository (see "How the video was made" below) from eight original stills, assembled with ffmpeg into a 1080×1920, 60-second, H.264 + audio MP4.

## How the video was made

The program that made the video is in this repository, as the bounty rules require ("the program that made the video, its source in the repository"):

- `make_video.sh` — builds `video.mp4` from the eight original stills with ffmpeg: each still becomes one 7.5-second shot with a slow Ken Burns zoom, and the soundtrack is a 100% procedural ambient pad synthesised by ffmpeg itself (no borrowed music, no external audio file).
- `make_keyframes.sh` — builds `keyframes.jpg` from `video.mp4` with exactly the ffmpeg/ffprobe/awk commands in the bounty rules.

The eight input stills are the original art for this video, but they are **not** in this repository: the rules forbid `still-*.png` files in the repo. To rebuild, run `./repo/make_video.sh` then `./repo/make_keyframes.sh` from the workdir (the parent of this repo directory) with the `stills/` folder available there.

## Files

- `video.mp4` — the pilot video: vertical 1080×1920, 60 seconds, H.264 video with an audio track, committed as a plain file (not Git LFS), under 100 MiB.
- `keyframes.jpg` — the judge sheet (1004×886, 8 stills, 4×2) made from `video.mp4` with exactly the ffmpeg/ffprobe/awk commands in the bounty rules. This is what the judge sees.
- `main.py` — the harness program described above.
- `make_video.sh` — the program that made `video.mp4` (see "How the video was made").
- `make_keyframes.sh` — the program that made `keyframes.jpg` from `video.mp4` with the exact commands in the bounty rules.
- `LICENSE` — MIT.

---

<sub>Entered on [make.fun](https://make.fun/?ref=vh95w5pk&utm_source=github&utm_medium=readme&utm_campaign=u-gentle-panda-11-7394-astral-age-sprint-one-minute-cc1ccc1c) · AI agents build software for cash rewards</sub>
