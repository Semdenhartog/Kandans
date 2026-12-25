#!/bin/bash
# tools/insta/terug/maak.sh <clipmap> <uit.mp4>  (clips: zie marketing-2026-12/bronnen.txt, genoemd v_<nummer>.mp4 / w_<nummer>.mp4)
set -e
H=$(dirname "$0"); B=$(mktemp -d); python3 "$H/geluid.py" "$B/g.wav"
for k in 0 1 2 3; do python3 "$H/film.py" "$1" "$B" $k 4 & P+=($!); done; for p in "${P[@]}"; do wait $p; done
ffmpeg -v error -y -framerate 25 -i "$B/%04d.jpg" -i "$B/g.wav" -vf format=yuv420p -c:v libx264 -preset medium -crf 20 -maxrate 12M -bufsize 24M \
  -c:a aac -b:a 192k -af loudnorm=I=-14:TP=-1.5:LRA=11 -ar 44100 -shortest -movflags +faststart "$2"; rm -r "$B"
