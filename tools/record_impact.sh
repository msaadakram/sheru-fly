#!/bin/bash
set -eu
cd "$(dirname "$0")/.."
mkdir -p build
export XDG_DATA_HOME=$(mktemp -d)
godot --path game --fixed-fps 24 --write-movie "$XDG_DATA_HOME/impact.avi" --script ../tools/demolition.gd >build/impact.log 2>&1
grep -E 'Broken beams [1-9]' build/impact.log
ffmpeg -v error -y -i "$XDG_DATA_HOME/impact.avi" -vcodec libx264 -pix_fmt yuv420p -preset veryfast -acodec aac -movflags +faststart build/impact.mp4
