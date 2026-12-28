---
name: draft-poster
description: "Create square episode artwork from a staged video frame and Community Service Hour branding. Use for episode posters, podcast artwork, and square thumbnails."
---

# Draft poster

Create a square podcast poster for the staged episode. A YouTube thumbnail is a separate landscape image; do not stretch or replace it with this poster. Keep the source video and existing outputs unchanged. Do not upload anything.

## Requirements

[Apple Podcasts episode art](https://podcasters.apple.com/support/5516-episode-art-template) submitted by RSS must be square, between 1400×1400 and 3000×3000 pixels, in PNG or JPEG, with no transparency or alpha channel. Apple prefers 3000×3000. Apple recommends avoiding text in episode art; our poster uses a short title when requested, so check the result at small sizes.

The branding folder at `~/Documents/LEARNING AND WORKING/COMMUNITY SERVICE/branding/` contains the purple and pink squiggles and rounded mask. The poster uses the source SVGs from its `Elements/` directory. It follows the established square layout: light text above a rounded video still on the squiggle background. The example uses Avenir Next, as in the earlier picture-production script.

## Choose the picture

Run `bash .agents/scripts/staged-episode.sh` from the repository root. Stop on an error, a missing or empty `.production/$EPISODE.mp4`, or an existing `.production/$EPISODE.png`; do not overwrite or rename an existing poster. Require `ffmpeg`, `magick`, `rsvg-convert`, and the branding assets and font used by the script.

Inspect frames from several points in the finished video. Pick a clear, representative image with the subject visible, without private information, transition effects, or an awkward expression. Note its time in seconds. Read the current title in `_episodes/$EPISODE.md` and use it for the poster, splitting it into lines where that helps readability. The completed poster needs human review for legibility, cropping, and privacy.

## Create and check

```sh
bash .agents/skills/draft-poster/scripts/create-poster.sh \
  ".production/$EPISODE.mp4" ".production/$EPISODE.png" \
  SECONDS $'A short title\non two lines'
magick identify -format '%wx%h %[channels] %[colorspace]\n' ".production/$EPISODE.png"
```

Replace the example time and title with the selected frame and episode title. The script does not overwrite an existing output. It renders the brand SVGs at output size, crops the video frame to 16:9, applies the rounded mask, and exports an opaque 3000×3000 sRGB PNG.

Open the image and inspect it both full size and small. Confirm the title is readable and not clipped, the subject and framing are appropriate, and no private details are visible. Confirm `identify` reports `3000x3000`, RGB rather than RGBA, and sRGB. If anything fails, report it and obtain approval before replacing the poster. The episode file should point to the PNG when the poster is deployed.
