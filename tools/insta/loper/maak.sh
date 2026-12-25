#!/bin/bash
# "1.440 keer": tools/insta/loper/maak.sh <werkmap> <uit.mp4>. Werkmap: in/ (loper 30 b/s), knip/ (maskers), man/, isd_062600_2022.gz, kaart.png.
# Volgorde: bijknippen.py, knipsels.py, data.py, windtunnel.py <map> 96 (enkele minuten), dan dit script.
set -e
H=$(dirname "$0"); D=$(realpath "$1"); mkdir -p "$D/f"; export BEELDEN=828
cp "$H"/film.{js,html} assets/fonts/{Saira-ExtraBold,DMSans-SemiBold}.ttf assets/logo/k_goud.webp "$D/"
node "$H/tijd.js" "$D" > "$D/tijden.json"; python3 "$H/geluid.py" "$D/tijden.json" "$D/geluid.wav"
[ -n "$ALLEEN_MONTAGE" ] || { for k in 0 1 2 3; do node "$H/../promo/render.js" "$D" "$D/f" $k 4 & P+=($!); done; for p in "${P[@]}"; do wait $p; done; }
ffmpeg -v error -y -framerate 30 -i "$D/f/%04d.jpg" -i "$D/geluid.wav" -vf format=yuv420p -c:v libx264 -preset medium -crf 21 -maxrate 12M -bufsize 24M \
  -c:a aac -b:a 192k -af loudnorm=I=-15:TP=-1.5:LRA=14 -ar 44100 -shortest -movflags +faststart "$2"
