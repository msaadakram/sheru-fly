game/stage.gd coordinates the scene, fixed ticks, sound, camera, scene recycling,
settings and ConfigFile saves. game/flight.gd is a seeded 2D simulation in
a 3D world. It recycles spawn data, limits speed, applies gravity, friction,
altitude gates, single-use effects and a time cap. game/art.gd builds the
articulated characters, launcher, props and city from shared meshes and materials.
game/hud.gd draws touch targets in a 1280 by 720 canvas. The game uses the
Compatibility renderer. No FBX, model textures or standalone animation files
are needed. Save path is user://flight.cfg. Test mode uses user://test.cfg.

In 1.1 the main menu and Sun Towers use game/sling.gd. It owns a camera,
the illustrated backdrop, animated foreground and an isolated set of
Z-constrained rigid bodies. game/hud.gd forwards drag input. Shot preview
samples the gravity parabola before collision. The two modes share progress.

Version 2.0 uses game/campaign.gd for world palettes, district names,
difficulty and floor plans. The 20 base plans vary by chapter, floor
height, support type, width, center of mass and shields. game/sling.gd
creates the articulated human heroes and guards and measures vertical fall.
game/stage.gd stores a 100-entry star array in the towers section of
flight.cfg. The highest unlocked level follows the consecutive wins.
Older saves keep their coins and distance upgrades.
