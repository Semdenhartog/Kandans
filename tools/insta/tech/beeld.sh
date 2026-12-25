#!/bin/bash
# Knipt en kleurt de loopbeelden (Pexels) voor film2: tools/insta/tech/beeld.sh <map met v_ID.mp4> <werkmap>
# Per fragment: beelden (naam_0001.jpg) en lichtgevende randen (naam_r0001.jpg) voor de scan.
set -e
B=$(realpath "$1"); D=$(realpath "$2")/v; mkdir -p "$D"
kn(){ # naam id begin duur snelheid uitsnede
  ffmpeg -v error -y -ss $3 -t $4 -i "$B/v_$2.mp4" -filter_complex "[0:v]setpts=PTS/$5,fps=30,scale=-2:'max(ih,1080)',$6,scale=1080:1920:flags=lanczos,split[a][b];\
[a]eq=contrast=1.18:brightness=-0.09:saturation=0.5,colorbalance=bs=.14:rs=-.07:bm=.05:rh=.05[u];[b]scale=540:960,gblur=1.1,edgedetect=low=0.07:high=0.16,format=rgb24,colorchannelmixer=rr=.37:gg=.89:bb=1[r]" \
  -map "[u]" -q:v 3 "$D/$1_%04d.jpg" -map "[r]" -q:v 4 "$D/$1_r%04d.jpg"; }
L="crop=607:1080"
kn plas 5310966 4.1 2.6 1.15 null & kn tel1 8381081 6.4 2.4 1 "$L:525:0" & kn tel2 8381083 5 2.4 1 "$L:570:0" &
kn veters 7884012 24.3 1.6 1.2 "crop=760:1351:0:560" & wait
kn loop 7877146 2 2 1 "crop=1080:1920:0:128" & kn race 12510395 10 1.4 1 "crop=506:900:'1155-265*t':180" & kn duo 7876571 8 1.4 1 "crop=720:1280:0:60" & wait
