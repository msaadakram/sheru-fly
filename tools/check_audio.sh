#!/bin/bash
# The dummy renderer cannot record movies. Run on a graphical display.
set -eu
cd "$(dirname "$0")/.."
mkdir -p build
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
timeout 60 godot --path game --resolution 320x180 --fixed-fps 30 --write-movie "$tmp/test.avi" --script ../tools/audio.gd -- --test >build/audio.log 2>&1
grep '^PASS' build/audio.log
if grep -q 'ERROR' build/audio.log; then exit 1; fi
