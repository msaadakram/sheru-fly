#!/bin/bash
set -eu
cd "$(dirname "$0")/.."
source tools/env.sh
mkdir -p build
godot --headless --path game --import
godot --headless --path game --export-debug Android "$PWD/build/Sheru.apk"
tools/verify_apk.sh build/Sheru.apk
