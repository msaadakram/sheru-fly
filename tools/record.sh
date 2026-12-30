#!/bin/bash
set -eu
cd "$(dirname "$0")/.."
export XDG_DATA_HOME=$(mktemp -d)
mkdir -p build
for name in gameplay finale; do
  log=build/$name.log
  godot --path game --write-movie "$XDG_DATA_HOME/$name.avi" --fixed-fps 20 --script ../tools/record.gd -- "--$name" >"$log" 2>&1
  grep 'Rendered score' "$log"
  ffmpeg -v error -y -i "$XDG_DATA_HOME/$name.avi" -vcodec libx264 -pix_fmt yuv420p -preset veryfast -acodec aac -movflags +faststart "build/$name.mp4"
done
cp build/gameplay.log build/visual.log
