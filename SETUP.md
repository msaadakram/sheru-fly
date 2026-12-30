Use Linux x86-64 with Godot 4.7.2 Standard on PATH, curl, tar, unzip, zip,
a system Java trust store and Bash. Run tools/setup_environment.sh from the
project root. Review Android licenses if prompted. The helper installs the JDK,
Android components and matching Android templates under the current user's
home. In Godot Editor Settings under Export / Android select ~/jdk17 and
~/Android/Sdk with the actual home path. Run godot --headless --path game --import.
Run tools/run_tests.sh. The generated audio and icon are checked in. To regenerate
them use python3 tools/media.py with NumPy and Pillow.
