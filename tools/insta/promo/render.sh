#!/bin/bash
# Maakt de promofilm: tools/insta/promo/render.sh <werkmap> <uit.mp4>   (vanuit de repo-root)
# In <werkmap> horen: regen.jpg (Pexels 35240746), droog.jpg (Pexels 31664011), kaart.png, opnemen.png, run.png, coach.png, badges.png
# (uitsneden van branch schermen-main: 60_donker_vandaag, 11_opnemen_bezig, 62_donker_run_detail, 66_donker_coach, 08_badges).
set -e
H=$(dirname "$0"); D=$(realpath "$1"); mkdir -p "$D/f"
cp "$H/film.html" assets/fonts/{Saira-ExtraBold,DMSans-Medium,DejaVuSansMono}.ttf assets/logo/k_goud.webp "$D/"
python3 "$H/muziek.py" "$D/muziek.wav"
for k in 0 1 2 3; do node "$H/render.js" "$D" "$D/f" $k 4 & P+=($!); done; for p in "${P[@]}"; do wait $p; done
ffmpeg -v error -y -framerate 30 -i "$D/f/%04d.jpg" -i "$D/muziek.wav" -vf format=yuv420p -c:v libx264 -preset slow -crf 19 \
  -c:a aac -b:a 192k -af loudnorm=I=-14:TP=-1.5:LRA=9 -ar 44100 -shortest -movflags +faststart "$2"
