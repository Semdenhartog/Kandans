#!/bin/bash
# Maakt tech-film 2 (27 s, met echte loopbeelden): tools/insta/tech/render2.sh <werkmap> <uit.mp4>
# In <werkmap> hoort kaart.png (zie ../promo/render.sh) en de map v/ (zie beeld.sh). Bronnen: marketing-2026-12/bronnen.txt.
set -e
H=$(dirname "$0"); D=$(realpath "$1"); mkdir -p "$D/f"; export BEELDEN=810
cp "$H"/*.js assets/fonts/{Saira-ExtraBold,DejaVuSansMono}.ttf assets/logo/k_goud.webp "$D/"; cp "$H/film2.html" "$D/film.html"
python3 "$H/muziek2.py" "$D/muziek.wav"
for k in 0 1 2 3; do node "$H/../promo/render.js" "$D" "$D/f" $k 4 & P+=($!); done; for p in "${P[@]}"; do wait $p; done
ffmpeg -v error -y -framerate 30 -i "$D/f/%04d.jpg" -i "$D/muziek.wav" -vf format=yuv420p -c:v libx264 -preset medium -crf 23 -maxrate 9M -bufsize 18M \
  -c:a aac -b:a 192k -af loudnorm=I=-14:TP=-1.5:LRA=9 -ar 44100 -shortest -movflags +faststart "$2"
