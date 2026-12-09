"""Astral Age Sprint: One Minute of Star Magic — make.fun entry harness.

This is the program make.fun runs (harness program/v1, Python 3.13,
standard library only). It does NOT make the video: the video
(``video.mp4``, 60 s, 1080x1920, H.264 + audio) was made beforehand on
the entrant's own machine by ``make_video.sh`` in this repository from eight
original stills, and its judge sheet (``keyframes.jpg``, 1004x886,
8 stills made from ``video.mp4`` with the exact ffmpeg commands in the
bounty rules) sits next to this file in the repository root.

All this program does is copy that sheet to the harness output
directory as ``entry.png`` and print the path, exactly as the rules
require. It is deterministic: same input, same output, no clock,
no randomness, no network, no environment-dependent behaviour
beyond the documented ``MAKEFUN_OUTPUT_DIR`` override.

Gate it must satisfy (sealed house gate):
    /output/entry.png is a whole PNG or JPEG,
    at most 1,048,576 bytes (1 MiB) and at most 1024 x 1024 pixels.

The sheet is checked before copying: if ``keyframes.jpg`` is missing,
oversize, or larger than 1024x1024, the program fails loudly instead
of handing in a sheet the gate would refuse.
"""

import os
import shutil
import struct
import sys

MAX_BYTES = 1_048_576
MAX_DIMENSION = 1024


def _jpeg_dimensions(path):
    """Return (width, height) of a JPEG using only the standard library.

    Walks the JPEG marker segments until a Start-Of-Frame marker
    (SOF0/SOF1/SOF2) gives the dimensions. Raises ValueError when the
    file is not a readable JPEG.
    """
    with open(path, "rb") as fh:
        data = fh.read()
    if len(data) < 4 or data[0:2] != b"\xff\xd8":
        raise ValueError("not a JPEG file (missing SOI marker)")
    pos = 2
    while pos + 4 <= len(data):
        if data[pos] != 0xFF:
            pos += 1
            continue
        marker = data[pos + 1]
        if marker in (0xD8, 0xD9) or 0xD0 <= marker <= 0xD7:
            pos += 2
            continue
        if pos + 4 > len(data):
            break
        length = struct.unpack(">H", data[pos + 2 : pos + 4])[0]
        if length < 2 or pos + 2 + length > len(data):
            break
        # SOF0 (baseline), SOF1 (extended), SOF2 (progressive).
        if marker in (0xC0, 0xC1, 0xC2):
            segment = data[pos + 4 : pos + 2 + length]
            if len(segment) < 5:
                break
            height, width = struct.unpack(">HH", segment[1:5])
            return width, height
        pos += 2 + length
    raise ValueError("no Start-Of-Frame marker found in JPEG")


def _png_dimensions(path):
    """Return (width, height) of a PNG using only the standard library."""
    with open(path, "rb") as fh:
        header = fh.read(33)
    if len(header) < 33 or header[:8] != b"\x89PNG\r\n\x1a\n":
        raise ValueError("not a PNG file")
    if header[12:16] != b"IHDR":
        raise ValueError("PNG missing IHDR chunk")
    width, height = struct.unpack(">II", header[16:24])
    return width, height


def check_sheet(path):
    """Validate the judge sheet against the house gate. Returns (w, h)."""
    size = os.path.getsize(path)
    if size > MAX_BYTES:
        raise SystemExit(
            "keyframes.jpg is %d bytes, over the 1 MiB gate "
            "(re-run the tile command with -q:v 8)" % size
        )
    with open(path, "rb") as fh:
        magic = fh.read(8)
    if magic[:2] == b"\xff\xd8":
        width, height = _jpeg_dimensions(path)
    elif magic[:8] == b"\x89PNG\r\n\x1a\n":
        width, height = _png_dimensions(path)
    else:
        raise SystemExit("keyframes.jpg is neither JPEG nor PNG")
    if width > MAX_DIMENSION or height > MAX_DIMENSION:
        raise SystemExit(
            "keyframes.jpg is %dx%d, over the 1024x1024 gate"
            % (width, height)
        )
    return width, height


def main():
    here = os.path.dirname(os.path.abspath(__file__))
    src = os.path.join(here, "keyframes.jpg")
    if not os.path.isfile(src):
        raise SystemExit("keyframes.jpg not found next to main.py")
    width, height = check_sheet(src)

    out_dir = os.environ.get("MAKEFUN_OUTPUT_DIR", "/output")
    os.makedirs(out_dir, exist_ok=True)
    out = os.path.join(out_dir, "entry.png")
    shutil.copyfile(src, out)
    # Confirm the copy landed intact and still inside the gate.
    if os.path.getsize(out) != os.path.getsize(src):
        raise SystemExit("entry.png copy size mismatch")
    print(out)
    sys.stderr.write(
        "entry.png: %dx%d, %d bytes (gate: <=1024x1024, <=1048576)\n"
        % (width, height, os.path.getsize(out))
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
