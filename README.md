# Sheru Bhai – Flying Challenge

## Version 8.1 · Sound effects

[Download the Android APK](https://github.com/msaadakram/sheru-fly/raw/refs/heads/downloads-v8.1/Sheru.apk) · [Complete package ZIP](https://github.com/msaadakram/sheru-fly/archive/refs/heads/downloads-v8.1.zip) · [Screenshots, sound preview and test results](https://github.com/msaadakram/sheru-fly/tree/downloads-v8.1)

Play 100 missions with 12 heroes and five difficulties. Select **Siege / Tall towers** for six-storey fortresses, mixed materials and pinch zoom. Version 8.1 adds 21 original effects. Switch them on or off in **Settings → Audio FX**.

[Level 1](https://raw.githubusercontent.com/msaadakram/sheru-fly/v8.1/videos/v8.1/gameplay.mp4) · [Siege destruction](https://raw.githubusercontent.com/msaadakram/sheru-fly/v8.1/videos/v8.1/impact.mp4) · [Mission walkthrough](https://raw.githubusercontent.com/msaadakram/sheru-fly/v8.1/videos/v8.1/mission.mp4) · [Family roster](https://raw.githubusercontent.com/msaadakram/sheru-fly/v8.1/videos/v8.1/family.mp4) · [Legend finale](https://raw.githubusercontent.com/msaadakram/sheru-fly/v8.1/videos/v8.1/finale.mp4)

Signed debug APK for ARM devices running Android 7.0 or later. All 500 level and difficulty combinations passed automated checks. Physical Android testing is pending.

Use **Settings → Audio FX** to switch sound effects and voices on or off separately from music. Listen for the sling stretching and snapping, the metal clang of a steel beam, falling masonry, a guard dropping and the ring or crown confirmation. Each hero power uses a different combination of sound and pitch. Distance mode adds spring, balloon, fan, magnet and sand effects.

## Version 8.0 · Siege

Select **Siege / Tall towers** on the home screen, then choose an unlocked mission. Siege shares progress with the other four modes. Two or three buildings rise up to six floors. The wind reverses after each shot and a barrier protects the foundations. Try a high arc into the second floor to make the upper floors topple onto the next building.

Pinch or tap + and − to zoom from 80% to 190%. Tap the percentage to reset. Move two fingers vertically while zoomed in to inspect the upper floors or foundations. On desktop, use the wheel or + and −, then 0 to reset. Starting a drag widens the view for aiming. Releasing follows the shot at your selected zoom.

| Material | Impact behavior |
|---|---|
| Blue ice | Shatters with a light hit |
| Red brick | Crumbles under a moderate hit |
| Timber | Splits into two physical pieces. Banded posts take more force |
| Gray stone | Heavy posts resist all but hard or repeated hits |
| Teal steel | Girders stay intact and can slide or topple |

The [gameplay reference](https://en.wikipedia.org/wiki/Angry_Birds_(video_game)#Gameplay) informed the use of weak supports. Sheru uses its own characters, tower layouts and missions.

## Previous downloads · Version 7.0

[Download Android APK](https://github.com/msaadakram/sheru-fly/raw/refs/heads/downloads-v7.0/Sheru.apk) · [Complete package ZIP](https://github.com/msaadakram/sheru-fly/archive/refs/heads/downloads-v7.0.zip) · [Screenshots and test results](https://github.com/msaadakram/sheru-fly/tree/downloads-v7.0)

100 missions, 12 heroes, four difficulties and 100 collectible crowns. Signed Android debug build for ARM devices running Android 7.0 or later. All 400 level and difficulty combinations passed automated gameplay checks. Physical Android testing is pending.

[Mission walkthrough](https://raw.githubusercontent.com/msaadakram/sheru-fly/v7.0/videos/v7.0/mission.mp4) · [Family roster](https://raw.githubusercontent.com/msaadakram/sheru-fly/v7.0/videos/v7.0/family.mp4) · [Level 1](https://raw.githubusercontent.com/msaadakram/sheru-fly/v7.0/videos/v7.0/gameplay.mp4) · [Tower destruction](https://raw.githubusercontent.com/msaadakram/sheru-fly/v7.0/videos/v7.0/impact.mp4) · [Legend finale](https://raw.githubusercontent.com/msaadakram/sheru-fly/v7.0/videos/v7.0/finale.mp4)

## Running the current game

Open game/project.godot in Godot 4.7.2 Standard. Run the main scene or use
`godot --path game` from the repository root. No account or download is needed
during play. The interface is in English.

Select Play to resume at your highest unlocked stage, or open Levels
to choose a hero, adjust the difficulty, browse worlds and replay stages.
Drop every guard and finish the mission objective before running out of shots. Pull left and down, then release. Aim for a support beneath
the guards or hit a guard directly. A horizontal slide alone earns no points.
Return the pointer near its starting point before releasing to cancel.
The dots preview the path until contact. Later worlds add crosswinds.

| World | Levels | Shots in Classic |
|---|---|---|
| Palm Bay | 1–20 | 5 |
| Ember Dunes | 21–40 | 4 |
| Frost Ridge | 41–60 | 4 |
| Jade Falls | 61–80 | 3 |
| Neon Heights | 81–100 | 3 |

## Missions and crowns

Open Missions on the home screen to see five stages per page. Find next
crown jumps to the earliest unlocked stage with an unfinished bonus.
The crown is optional. Every level requires dropping all the guards.

| Mission | Additional requirement |
|---|---|
| Guard patrol | Clear the guards |
| Sky run | Fly through the gold ring |
| Beacon raid | Move, tilt or break the roof marked with a diamond |
| Demolition | Dislodge the requested number of original beams |
| Fortress finale | Pass the ring and dislodge the diamond roof |

Goals accumulate across shots in the same attempt. Beacon raids,
demolitions and fortress finales give one extra shot over the base budget.
A first crown earns 60 coins. Every fifth crown adds 150 more. Mint,
Sunset, Glacier, Orchid, Solar and Prism trails equip automatically at
5, 15, 30, 50, 75 and 100 crowns. Existing saves keep their stars and medals.
Use Scenery to try Sunrise Plains, Glow Grove, Sailor Bay and Festival Palace.

## Difficulty

Tap the mode under the Levels grid to change difficulty.

| Medal | Mode | Shots by world | Challenge |
|---|---|---|---|
| I | Casual | 6 / 5 / 5 / 4 / 4 | Long guide |
| II | Classic | 5 / 4 / 4 / 3 / 3 | Walls at each world finale |
| III | Expert | 4 / 3 / 3 / 2 / 2 | Wall every fifth level, braced timber, reversing wind |
| IV | Legend | 3 / 2 / 2 / 2 / 2 | Taller walls every level, braced timber, stronger reversing wind, seven guide dots |
| V | Siege | 3 / 3 / 2 / 2 / 2 | Multi-storey towers, mixed materials, high walls, reversing wind |

Clear the orange-topped wall with a high arc. Reduce power slightly to land
on a closer tower. In Expert, Legend and Siege, check the wind arrow before each
launch. It flips after a shot. Steel-banded posts resist damage, so try
hitting ice or a crossbeam instead. The map shows the highest medal earned
on each level. Beating your previous medal adds a bonus of 25 coins in
Classic, 50 in Expert, 75 in Legend or 100 in Siege. Old saves retain progress and can
earn medals by replaying levels.

All twelve heroes share the same basic launch physics.
A one-shot win earns three stars, two shots earn two stars, and other wins
earn one. Your best rating per stage is shared across modes. Your progress,
hero, difficulty and coins save locally. Leaving mid-level restarts that level.

## Controls and heroes

Tap All heroes at home or Change hero on the map. Pick a name to preview the model and move. Selections save immediately. The arrows at home also cycle through the roster. Tap Edit to open Hero
Studio, drag to rotate, and tap a kit to buy or equip it. Scenery lets you
keep the current world artwork or use Blossom Lake, Lava Peaks, Aurora Bay
or Sky Citadel across the lobby and towers. Version 4.0 also offers Lantern Rain, Maple Keep, Orbit Isles and Snowbound with moving weather and sky effects. Wind and shot limits still
follow the level. Your scenery and aiming preferences save locally.

Choose Fine aim for 1° angle steps and 2% power steps. Hold a button to
repeat, then tap Fire. Gold dots mark the previous predicted trajectory.
Tap Drag mode to switch back. On desktop use F to switch, arrow keys to
adjust, Space to fire or use a move, P to pause, and R to retry during play.
Back or Escape cancels an active drag or toggles pause during a level.

Tap the named move in flight once per level attempt.

| Hero | Move | Effect |
|---|---|---|
| Sheru | Shockwave | Push nearby blocks away |
| Zara | Sky lift | Jump higher |
| Ayaan | Dash | Increase forward speed |
| Ember | Dive | Plunge down onto the tower |
| Bolt | Gravity pulse | Pull nearby blocks inward |
| Raja (father) | Royal rush | Accelerate forward and upward |
| Noor (mother) | Moon glide | Reduce gravity for the rest of the shot |
| Veer (brother) | Heavy hit | Double mass and drive downward |
| Tara (sister) | Sky turn | Brake and gain height |
| Kabir (cousin) | Ricochet | Increase bounce for the shot |
| Meera (aunt) | Cyclone | Spin nearby beams |
| Baba (grandfather) | Thunder clap | Lift nearby beams and guards |

## Distance

In Sheru's Distance flight, tap the gold end of the moving meter. Tap Boost before landing
to extend a flight. Coins, bounces, launch timing and distance determine the
payout. Spend it on five upgrades or equip one of three kits. Space or Enter
also advances the distance play loop. Settings includes a confirmed local reset.

For Android, copy build/Sheru.apk to the phone, open it and allow the file
manager to install this app if prompted. Revoke that permission afterwards.
The debug signature is for testing. Future updates need the same signing key.
Uninstalling deletes local progress. See BUILD_ANDROID.md and QA_REPORT.md.

## Tower materials in 4.0

Aim near the lower end of a blue ice post to break the support. Timber
resists larger hits and can accumulate damage. A zigzag indicates a crack.
When a plank snaps, the two halves can strike the next tower or support
a guard. Stars still depend on the number of shots used. All guards must
drop, so breaking an empty tower alone does not clear a stage.

The weather effects follow the scenery selection. Reducing graphics quality
in Settings also reduces the number of weather particles.

## Version 4.0 gameplay archive

- [Level 1 · Lantern Rain](https://raw.githubusercontent.com/msaadakram/sheru-fly/main/videos/gameplay.mp4)
- [Level 97 · Tower destruction](https://raw.githubusercontent.com/msaadakram/sheru-fly/main/videos/impact.mp4)
- [Level 100 · Campaign victory](https://raw.githubusercontent.com/msaadakram/sheru-fly/main/videos/finale.mp4)
