#!/bin/bash
set -eu
cd "$(dirname "$0")/.."
mkdir -p build
export XDG_DATA_HOME=$(mktemp -d)
godot --path game --fixed-fps 20 --write-movie "$XDG_DATA_HOME/mission.avi" --script ../tools/mission_demo.gd >build/mission-demo.log 2>&1
grep 'Demolition win true' build/mission-demo.log
ffmpeg -v error -y -i "$XDG_DATA_HOME/mission.avi" -vcodec libx264 -pix_fmt yuv420p -preset veryfast -acodec aac -movflags +faststart build/mission.mp4
