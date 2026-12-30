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

The rendered pass used Mesa llvmpipe OpenGL 4.5 and synthetic mouse button
events at UI coordinates. It opened the upgrade, settings and shop screens,
returned to the main menu, launched, boosted and retried. Screenshots are
from the Godot scene. Video is sampled every fourth physics tick at 15 fps,
with the generated gameplay loop added in FFmpeg. No microphone or live
device recording was used. For a repeat run with a display, create
build/frames then run the following from the repository root.

    godot --path game --script ../tools/screens.gd -- --test --frames

The display driver did not support vsync. No Android device appeared in
adb devices. No hardware performance, battery, vibration or touch claims.
The software renderer does not represent mobile GPUs. The Android template
targets SDK 36 and Godot used installed Build Tools 35.0.1. See signature.txt
for the final build checks. No release key was used. The complete project
package is assembled by tools/package_project.sh after export and capture.
