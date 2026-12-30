#!/bin/bash
set -eu
source "$(dirname "$0")/env.sh"
apksigner verify --verbose "$1"
zipalign -c 4 "$1"
apkanalyzer manifest application-id "$1"
apkanalyzer manifest min-sdk "$1"
apkanalyzer manifest target-sdk "$1"
for abi in arm64-v8a armeabi-v7a; do
 unzip -Z1 "$1" | grep -Fx "lib/$abi/libgodot_android.so"
done
perms=$(apkanalyzer manifest permissions "$1")
echo "$perms"
grep -q 'android.permission.VIBRATE' <<< "$perms"
if grep -Eq 'INTERNET|EXTERNAL_STORAGE|CAMERA|RECORD_AUDIO' <<< "$perms"; then exit 1; fi
