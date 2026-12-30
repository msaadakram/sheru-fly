#!/bin/bash
set -eu
cd "$(dirname "$0")/.."
mkdir -p build
timeout 60 godot --headless --path game --script ../tools/tests.gd -- --test >build/tests.log 2>&1
cat build/tests.log
grep -q '^PASS' build/tests.log
! grep -E 'ERROR|SCRIPT ERROR' build/tests.log
