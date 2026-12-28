#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 4 ]]; then
  echo "usage: $0 VIDEO OUTPUT.png SECONDS TITLE" >&2
  exit 1
fi

video=$1
output=$2
seconds=$3
title=$4
brand="$HOME/Documents/LEARNING AND WORKING/COMMUNITY SERVICE/branding/Elements"
font="/System/Library/Fonts/Avenir Next.ttc"
background="$brand/Simple square squiggles.svg"
mask="$brand/Rounding mask 16x9.svg"

[[ -s $video ]] || { echo "missing or empty video: $video" >&2; exit 1; }
[[ ! -e $output && ! -L $output ]] || { echo "output already exists: $output" >&2; exit 1; }
[[ $output == *.png ]] || { echo "output must be a PNG" >&2; exit 1; }
[[ $seconds =~ ^[0-9]+([.][0-9]+)?$ ]] || { echo "invalid time in seconds: $seconds" >&2; exit 1; }
[[ $title =~ [^[:space:]] ]] || { echo "title is empty" >&2; exit 1; }
for file in "$background" "$mask" "$font"; do
  [[ -f $file ]] || { echo "missing asset: $file" >&2; exit 1; }
done
for tool in ffmpeg magick rsvg-convert; do
  command -v "$tool" >/dev/null || { echo "missing tool: $tool" >&2; exit 1; }
done

tmp=$(mktemp -d "${TMPDIR:-/tmp}/csh-poster.XXXXXXXX")
cleanup() {
  rm -f -- "$tmp/frame.png" "$tmp/background.png" "$tmp/mask.png" "$tmp/picture.png" "$tmp/title.png"
  rmdir "$tmp"
}
trap cleanup EXIT

ffmpeg -v error -i "$video" -ss "$seconds" -frames:v 1 -n "$tmp/frame.png"
[[ -s $tmp/frame.png ]] || { echo "no video frame at $seconds seconds" >&2; exit 1; }
rsvg-convert -w 3000 -h 3000 -o "$tmp/background.png" "$background"
rsvg-convert -w 2400 -h 1350 -o "$tmp/mask.png" "$mask"
magick "$tmp/frame.png" -resize '2400x1350^' -gravity center -extent 2400x1350 \
  "$tmp/mask.png" -alpha off -compose CopyOpacity -composite "$tmp/picture.png"
magick -background none -fill '#f7f4ee' -font "$font" -gravity northwest \
  -size 2400x750 "caption:$title" "$tmp/title.png"
magick "$tmp/background.png" \
  "$tmp/picture.png" -geometry +300+1350 -compose over -composite \
  "$tmp/title.png" -geometry +300+240 -compose over -composite \
  -background '#341334' -alpha remove -alpha off -colorspace sRGB -type TrueColor \
  "PNG24:$output"
