#!/bin/bash
set -eu
cd "$(dirname "$0")/.."
mkdir -p build
export XDG_DATA_HOME=$(mktemp -d)
godot --path game --fixed-fps 15 --write-movie "$XDG_DATA_HOME/family.avi" --script ../tools/family.gd -- --test >build/family.log 2>&1
grep 'PASS family previews' build/family.log
ffmpeg -v error -y -i "$XDG_DATA_HOME/family.avi" -vcodec libx264 -pix_fmt yuv420p -preset veryfast -an -movflags +faststart build/family.mp4
