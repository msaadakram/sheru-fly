#!/bin/bash
set -eu
cd "$(dirname "$0")/.."
mkdir -p build
timeout 60 godot --headless --path game --script ../tools/tests.gd -- --test >build/tests.log 2>&1
cat build/tests.log
grep -q '^PASS' build/tests.log
! grep -E 'ERROR|UNSTABLE' build/tests.log
for suite in towers navigation progress controls materials abilities missions siege; do
 timeout 480 godot --headless --path game --fixed-fps 60 --script ../tools/$suite.gd -- --test >build/$suite.log 2>&1
 cat build/$suite.log
 if grep -E 'ERROR|UNSTABLE' build/$suite.log; then exit 1; fi
done
test "$(grep -c 'won true' build/towers.log)" = 100
grep -q '^PASS' build/navigation.log
grep -q "^PASS" build/controls.log
grep -q "^PASS" build/materials.log
grep -q "^PASS" build/missions.log
grep -q "^PASS" build/siege.log
test "$(grep -c "^PASS" build/abilities.log)" = 7
for mode in 0 2 3 4; do
 log=build/mode$mode.log
 timeout 480 godot --headless --path game --fixed-fps 60 --script ../tools/towers.gd -- --test 0 100 "$mode" >"$log" 2>&1
 if grep -E 'ERROR|FAILED|UNSTABLE' "$log"; then exit 1; fi
 test "$(grep -c 'won true' "$log")" = 100
done
