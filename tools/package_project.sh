#!/bin/bash
set -eu
cd "$(dirname "$0")/.."
mkdir -p build
temp=$(mktemp -d)
zip -q -r "$temp/Source.zip" game tools *.md .gitignore -x 'game/.godot/*' '*.keystore' '*.jks' '*.fbx' '*.pyc'
zip -q "$temp/Assets.zip" game/{art.gd,stage.gd,sling.gd,campaign.gd,valley.png,worlds.png,skies.png,seasons.png,festival.png,icon.png,*.wav} tools/media.py tools/fracture_audio.py tools/game_fx.py ASSET_LICENSES.md
cd build
sha256sum Sheru.apk >SHA256SUMS
zip -q -j -0 "$temp/Sheru-Package.zip" "$temp/Source.zip" "$temp/Assets.zip" Sheru.apk SHA256SUMS signature.txt tests.log audio.log Effects.wav visual.log mode0.log mode2.log mode3.log mode4.log siege.log towers.log navigation.log progress.log controls.log materials.log missions.log abilities.log screens.log impact.log impact.mp4 family.log family.mp4 mission-demo.log mission.mp4 gameplay.mp4 finale.mp4 finale.log *.png ../QA_REPORT.md ../README.md
for f in "$temp"/*.zip; do
 unzip -tq "$f"
 mv "$f" .
done
rmdir "$temp"
