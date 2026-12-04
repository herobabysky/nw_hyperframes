#!/bin/bash
# Break a reference video down so Claude can study its motion design shot by shot.
#
#   scripts/study-reference.sh <video> [out-dir] [scene-threshold]
#
# Writes to out-dir (default: refs/<video-name>/, gitignored):
#   probe.json      duration, fps, size
#   cuts.txt        timestamp of every detected cut (one per line, seconds)
#   shots/NN.jpg    one still from the middle of each shot
#   contact.jpg     every shot still on one sheet, labelled with its start time
#   motion/NN/      4 fps frame strip of each shot (read these to see easing,
#                   entrances, exits and transitions, not just the poses)
#   motion/NN.jpg   the same strip tiled into one sheet
#   audio.wav       the soundtrack, if any (feed to `hyperframes beats`)
#
# Lower the threshold (default 0.3) when soft cuts or whip pans are missed.
set -euo pipefail

src=${1:?usage: study-reference.sh <video> [out-dir] [scene-threshold]}
name=$(basename "${src%.*}")
out=${2:-refs/$name}
thr=${3:-0.3}
font=/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf

mkdir -p "$out/shots" "$out/motion"

ffprobe -v error -select_streams v:0 \
  -show_entries stream=width,height,r_frame_rate:format=duration \
  -of json "$src" > "$out/probe.json"
dur=$(ffprobe -v error -show_entries format=duration -of csv=p=0 "$src")

# Cut detection: scene-change score above the threshold marks a new shot.
ffmpeg -hide_banner -nostats -i "$src" \
  -vf "select='gt(scene,$thr)',showinfo" -an -f null - 2>&1 \
  | grep -o 'pts_time:[0-9.]*' | cut -d: -f2 > "$out/cuts.txt" || true

# Shot boundaries: 0, each cut, end.
mapfile -t bounds < <( { echo 0; cat "$out/cuts.txt"; echo "$dur"; } )
n=$(( ${#bounds[@]} - 1 ))
echo "$n shot(s), ${dur}s"

for ((i = 0; i < n; i++)); do
  a=${bounds[i]} b=${bounds[i+1]}
  id=$(printf %02d "$i")
  mid=$(awk "BEGIN{print ($a+$b)/2}")
  len=$(awk "BEGIN{print $b-$a}")
  label=$(printf '%s  %.2fs-%.2fs' "$id" "$a" "$b")

  ffmpeg -hide_banner -loglevel error -y -ss "$mid" -i "$src" -frames:v 1 \
    -vf "scale=360:-2,drawtext=fontfile=$font:text='$label':x=8:y=8:fontsize=18:fontcolor=white:box=1:boxcolor=black@0.6:boxborderw=4" \
    "$out/shots/$id.jpg"

  mkdir -p "$out/motion/$id"
  ffmpeg -hide_banner -loglevel error -y -ss "$a" -t "$len" -i "$src" \
    -vf "fps=4,scale=240:-2,drawtext=fontfile=$font:text='%{pts\:hms}':x=4:y=4:fontsize=14:fontcolor=white:box=1:boxcolor=black@0.6" \
    "$out/motion/$id/%03d.jpg"
  frames=$(ls "$out/motion/$id" | wc -l)
  cols=$(( frames < 6 ? frames : 6 )); rows=$(( (frames + cols - 1) / cols ))
  ffmpeg -hide_banner -loglevel error -y -framerate 4 -i "$out/motion/$id/%03d.jpg" \
    -vf "tile=${cols}x${rows}:padding=4:color=black" -frames:v 1 "$out/motion/$id.jpg"
done

cols=$(( n < 4 ? n : 4 )); rows=$(( (n + cols - 1) / cols ))
ffmpeg -hide_banner -loglevel error -y -framerate 1 -i "$out/shots/%02d.jpg" \
  -vf "tile=${cols}x${rows}:padding=6:color=black" -frames:v 1 "$out/contact.jpg"

if ffprobe -v error -select_streams a -show_entries stream=index -of csv=p=0 "$src" | grep -q .; then
  ffmpeg -hide_banner -loglevel error -y -i "$src" -vn -ac 1 -ar 44100 "$out/audio.wav"
fi

echo "done: $out (start with contact.jpg, then motion/NN.jpg per shot)"
