# QA report

The flight suite uses fixed 60 Hz ticks with 120 seeds and varied launch
power, upgrades and boosts. All 120 finished on the ground before the safety
timeout. Distances ranged from 12.19 to 550.85 m. All five district indices
and 15 kinds of item events occurred. These numbers describe simulated runs,
not a hardware speed benchmark or a guarantee of game balance.

The Godot scene checks covered the guide, launch timing, ignored double tap,
boost, pause and resume, result and record handling, payout, insufficient
funds, all five upgrade caps, kit purchase, persistence, invalid save data
and 12 restarts. Run tools/run_tests.sh after importing. The tests use a
separate config file. See tests.log in the full package.

The Sun Towers suite inspected each resting tower and cleared all six layouts
using synthetic pointer events at fixed 60 Hz. A separate navigation pass
checked mid-flight pause and resume, restart, advancing to another level and
switching to distance mode. The navigation check invokes the win handler
directly. The six tower clears use simulated shots and actual rigid bodies.

Godot Movie Maker captured Palm Bay via software OpenGL on Mesa llvmpipe.
The clip is a 20 fps offline capture with game audio, not a device benchmark.
Recreate it from the repository root with a display and a build directory.

    godot --path game --fixed-fps 20 --write-movie build/run.avi --script ../tools/record.gd

Run tools/run_tests.sh after importing to rerun all headless checks. Tests
use test.cfg. The movie script uses the regular local profile and can add coins.

No phone appeared in adb devices. Android installation, device speed, touch
and haptics are untested. The stock Godot template targets SDK 36 using
installed Build Tools 35.0.1. See signature.txt for APK verification.
