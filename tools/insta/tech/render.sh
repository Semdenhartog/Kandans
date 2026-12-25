#!/bin/bash
# Maakt de tech-film: tools/insta/tech/render.sh <werkmap> <uit.mp4>   (vanuit de repo-root)
# In <werkmap> horen kaart.png, run.png en coach.png (zie ../promo/render.sh). Alles is code: geen foto's, geen AI-beeld.
set -e
H=$(dirname "$0"); D=$(realpath "$1"); mkdir -p "$D/f"; export BEELDEN=600
cp "$H"/{film.html,basis.js,scenes.js} assets/fonts/{Saira-ExtraBold,DejaVuSansMono}.ttf assets/logo/k_goud.webp "$D/"
python3 "$H/muziek.py" "$D/muziek.wav"
for k in 0 1 2 3; do node "$H/../promo/render.js" "$D" "$D/f" $k 4 & P+=($!); done; for p in "${P[@]}"; do wait $p; done
ffmpeg -v error -y -framerate 30 -i "$D/f/%04d.jpg" -i "$D/muziek.wav" -vf format=yuv420p -c:v libx264 -preset slow -crf 23 \
  -c:a aac -b:a 192k -af loudnorm=I=-14:TP=-1.5:LRA=9 -ar 44100 -shortest -movflags +faststart "$2"
