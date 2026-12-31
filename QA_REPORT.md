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

The campaign test uses Godot physics at a fixed 60 Hz. Each layout settles
for 60 ticks before the first launch. The suite checks guards for drift
from their spawn position. It sends synthetic button presses and releases
through the game's input handler. Aiming uses guard locations and the wind
model. For difficult levels the script retries with different aim offsets
(up to 44 attempts, including high arcs and middle-tower shots). A win requires every defender to drop by more
than 0.68 world units and all mission objectives to be met before the shot budget expires. The tests use the
normal win logic. Playthroughs are independent of the unlock sequence.

See towers.log (Classic), mode0.log (Casual), mode2.log (Expert) mode3.log (Legend) and mode4.log (Siege) in
the package. Each line records shots remaining, the successful attempt and
its pull vectors. These are solvability checks, not human playtesting.
Navigation tests separately cover pausing a moving projectile, resuming,
retrying, unlocking, refusing a locked level, reloading selections,
difficulty budgets and returning to Distance. The navigation suite calls
the win handler directly to isolate save and unlock logic.

Godot Movie Maker captures a run via software OpenGL and scripted controls.
The video uses 20 fps offline capture. To record without touching progress,
set XDG_DATA_HOME to a temporary directory and run the following command
on a display from the repository root with a build directory.

    godot --path game --fixed-fps 20 --write-movie build/run.avi --script ../tools/record.gd

tools/gallery.gd uses a temporary test profile and sample progress for its
level map screenshot. The game starts with level 1 unlocked. Re-run
tools/run_tests.sh after importing the project for the headless suites.

No phone appeared in adb devices. Android installation, device speed, touch
and haptics are untested. The stock Godot template targets SDK 36 using
installed Build Tools 35.0.1. See signature.txt for APK verification.

tools/progress.gd moves a guard sideways and then down to test the scoring
threshold. It invokes the win handler for subsequent stages to test the
entire sequence of unlocks, reload, preservation of a better rating and reset.
These transition checks are separate from the 500 physics-based clears.
tools/record.sh creates the Level 1 and 100 videos under an isolated temporary profile.
For the final level capture it sets prior levels to two stars so the last
stage can be accessed directly. The actual shots are scripted drag inputs.

## Version 8.1 verification

| Mode | Cleared | Levels requiring a retry | Most attempts |
|---|---:|---:|---:|
| Casual | 100 | 1 | 2 |
| Classic | 100 | 1 | 2 |
| Expert | 100 | 6 | 4 |
| Legend | 100 | 27 | 18 |
| Siege | 100 | 7 | 17 |

Each mode ran from level 1 to 100 in a separate Godot process.
The solver targets intermediate floors. Siege structures stay fixed until
the first launch. The separate siege.gd test observes level 94 over 300
physics ticks including a pause. It checks synthetic pinch cancellation,
wheel zoom, reset, zoom bounds, camera size and material
damage thresholds. These simulated inputs do not measure phone gestures.

There were no initial guard stability warnings. The four earlier modes use
20 plan templates with chapter-specific changes for the 100 tower
layouts. Test wins demonstrate a solution under the tested physics settings.
A phone's timing and human accuracy may differ.

The controls suite loads an older save without the new preferences, rotates
a hero, cancels a drag, checks angle and power limits, blocks duplicate
shots, and verifies that pause and out-of-range taps preserve abilities.
It checks single use for all twelve moves and reloads the new preferences.
The campaign clears use drag inputs without special moves.

The 8.1 Android debug build uses the same signing certificate as the 8.0
APK. Its application ID is unchanged. The manifest targets SDK 36 with a
minimum of 24. Verification passed for v2 and v3 signatures, ZIP integrity
and alignment. The only requested permission is vibration.

The 8.1 tower runs rotate through all twelve heroes and record broken beam
counts. tools/materials.gd tests the thirteen scenery options through save and
reload. The same test injects velocity changes into an ice post and a
timber plank. It checks free fall, different damage thresholds, progressive
damage, the number of wood pieces, their total mass and linear momentum.
It is a controlled logic test. The campaign runs separately exercise real
Godot collisions. Particle shards from ice, brick and stone are visual effects. Only the
timber halves are new physical bodies.

tools/demolition.gd records the Level 97 Siege zoom and opening shot at 24 fps with Sunrise
Plains selected. This short clip shows the impact and is separate from the
full campaign tests. Run it with a temporary XDG_DATA_HOME and the Godot
--write-movie option.

The finale video shows level 100 on Legend. The recorded inputs are
scripted. Level 96 took 18 attempts in the full Legend test. Results can
vary with the physics step and contact order. Replay difficulty and
comfort with the smaller aiming guide still need human testing.

The family ability suite fires a live physics shot for each new hero and
checks velocity, gravity, mass, bounce or nearby tower motion as applicable.
The navigation suite verifies the multi-digit hero IDs, wrapping in both
directions, return to the level map and persistence after reload. The silent
family.mp4 preview is rendered from the live roster at 15 fps.


tools/missions.gd checks that removing guards alone cannot clear an
unfinished ring, marked roof, demolition or combined mission. It moves
physics bodies directly to isolate objective logic. It also checks missed
and repeat crowns, milestone rewards, trail thresholds, save reload and
reset. Campaign tests exercise actual launches. They verify level clears,
not a perfect crown run. The mission walkthrough starts with three sample
clears and enters Level 4 via the mission board.

## Version 8.1 audio

Run tools/check_audio.sh with a graphical display. Godot Movie Maker
drives the audio mixer during the test. The headless dummy renderer
cannot record this movie. The test captures a launch on the Effects bus
with music muted, checks cooldown and muting, starts all 32 effects and
voice assets, checks item and power mappings and triggers a steel impact.
See audio.log for the capture result. The listening reel contains only
the 21 new effects. The roster preview remains silent.
