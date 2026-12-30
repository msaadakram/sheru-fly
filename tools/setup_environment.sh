#!/bin/bash
set -eu
cd "$(dirname "$0")"
source env.sh
godot --version | grep '^4.7.2.stable'
cache=$HOME/.cache/sheru
mkdir -p "$cache"
cd "$cache"
if ! test -x "$JAVA_HOME/bin/java"; then
 curl -fLsS 'https://github.com/adoptium/temurin17-binaries/releases/download/jdk-17.0.21.1%2B2/OpenJDK17U-jdk_x64_linux_hotspot_17.0.21.1_2.tar.gz' -o java.tgz
 mkdir -p "$JAVA_HOME"
 tar xf java.tgz -C "$JAVA_HOME" --strip-components=1
fi
if ! test -x "$ANDROID_HOME/cmdline-tools/latest/bin/sdkmanager"; then
 curl -fsSL https://dl.google.com/android/repository/commandlinetools-linux-13114758_latest.zip -o cli.zip
 mkdir -p "$ANDROID_HOME/cmdline-tools"
 unzip -qo cli.zip
 mv cmdline-tools "$ANDROID_HOME/cmdline-tools/latest"
fi
JAVA_TOOL_OPTIONS="-Djavax.net.ssl.trustStore=/etc/ssl/certs/java/cacerts" sdkmanager 'build-tools;35.0.1' platform-tools 'platforms;android-35' 'ndk;28.1.13356709' 'cmake;3.10.2.4988404'
dest=$HOME/.local/share/godot/export_templates/4.7.2.stable
if ! test -f "$dest/android_debug.apk"; then
 curl -fLsS https://github.com/godotengine/godot-builds/releases/download/4.7.2-stable/Godot_v4.7.2-stable_export_templates.tpz -o godot.tpz
 unzip -jo godot.tpz 'templates/android*' -d "$dest"
fi
