#!/bin/bash
set -eu
cd "$(dirname "$0")/.."
mkdir -p build
timeout 60 godot --headless --path game --script ../tools/tests.gd -- --test >build/tests.log 2>&1
cat build/tests.log
grep -q '^PASS' build/tests.log
! grep -E 'ERROR|SCRIPT ERROR' build/tests.log
for suite in towers navigation; do
 timeout 90 godot --headless --path game --fixed-fps 60 --script ../tools/$suite.gd -- --test >build/$suite.log 2>&1
 cat build/$suite.log
 if grep -E 'ERROR|SCRIPT ERROR' build/$suite.log; then exit 1; fi
done
test "$(grep -c 'won true' build/towers.log)" = 6
grep -q '^PASS' build/navigation.log
