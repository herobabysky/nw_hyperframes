#!/bin/bash
# Put the reference and our render side by side, same height and frame rate,
# so the two can be judged shot by shot.
#
#   scripts/compare-to-reference.sh <reference> <our-render> [out.mp4]
#
# Also writes <out>-sheet.jpg: matching stills every second, reference on the left.
set -euo pipefail

ref=${1:?usage: compare-to-reference.sh <reference> <our-render> [out.mp4]}
ours=${2:?usage: compare-to-reference.sh <reference> <our-render> [out.mp4]}
out=${3:-compare.mp4}

ffmpeg -hide_banner -loglevel error -y -i "$ref" -i "$ours" -filter_complex \
  "[0:v]fps=30,scale=-2:960,setsar=1[a];[1:v]fps=30,scale=-2:960,setsar=1[b];[a][b]hstack=inputs=2:shortest=1[v]" \
  -map "[v]" -an -c:v libx264 -crf 20 -pix_fmt yuv420p "$out"

ffmpeg -hide_banner -loglevel error -y -i "$out" \
  -vf "fps=1,scale=480:-2,tile=3x4:padding=4:color=black" -frames:v 1 "${out%.*}-sheet.jpg"

echo "done: $out and ${out%.*}-sheet.jpg"
