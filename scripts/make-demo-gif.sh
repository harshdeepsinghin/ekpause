#!/bin/zsh
# Regenerates the demo loop shown in the README and landing page.
# Dev-only: requires ffmpeg (brew install ffmpeg). Users and CI never run this.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

if ! command -v ffmpeg >/dev/null 2>&1; then
    echo "ffmpeg is required to regenerate the demo media. Install it with: brew install ffmpeg" >&2
    exit 1
fi

./scripts/build-app.sh >/dev/null

FRAMES="$(mktemp -d "${TMPDIR:-/tmp}/ekpause-demo.XXXXXX")"
trap 'rm -rf "$FRAMES"' EXIT

./dist/EkPause.app/Contents/MacOS/EkPause --render-demo-frames "$FRAMES"

for frame in pill.png rest-20.png rest-12.png rest-04.png rest-01.png completed.png; do
    [[ -s "$FRAMES/$frame" ]] || { echo "Missing demo frame: $frame" >&2; exit 1; }
done

# 1.5 s heads-up pill, a sped-up 20→1 countdown ring (0.15 s per second), 1.5 s completed card.
LIST="$FRAMES/frames.txt"
{
    echo "file 'pill.png'"
    echo "duration 1.5"
    for remaining in {20..1}; do
        printf "file 'rest-%02d.png'\nduration 0.15\n" "$remaining"
    done
    echo "file 'completed.png'"
    echo "duration 1.5"
    echo "file 'completed.png'"
} > "$LIST"

mkdir -p docs/screenshots site/assets
ffmpeg -y -hide_banner -loglevel error -i "$FRAMES/rest-20.png" \
    -vf "scale=640:466:flags=lanczos" site/assets/demo-poster.png

ffmpeg -y -hide_banner -loglevel error \
    -f concat -safe 0 -i "$LIST" \
    -vf "scale=640:466:flags=lanczos,split[s0][s1];[s0]palettegen=max_colors=96:stats_mode=diff[p];[s1][p]paletteuse=dither=bayer:bayer_scale=4:diff_mode=rectangle" \
    -loop 0 docs/screenshots/demo.gif

cp docs/screenshots/demo.gif site/assets/demo.gif

ls -lh docs/screenshots/demo.gif site/assets/demo.gif site/assets/demo-poster.png
