After SETUP.md run tools/build_android.sh. It imports the project, runs
the standard non-Gradle export and checks signature, alignment, manifest SDKs
and both native libraries. The output is build/Sheru.apk. Package name
com.sherufly.challenge. No signing credentials are included. For a connected
test phone run source tools/env.sh then adb install -r build/Sheru.apk.
The first export can create a local Godot debug signing key. Keep it private.
