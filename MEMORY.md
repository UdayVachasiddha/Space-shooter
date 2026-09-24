# 🧠 Space Shooter Project Memory & Roadmap

> [!IMPORTANT]
> ## AI ASSISTANT INSTRUCTION (MANDATORY DIRECTIVE)
> 1. Read this file at the start of any new session to understand current status, active files, and remaining tasks.
> 2. Whenever you finish a task, check it off in the roadmap below and move completed items to the **Completed Milestones** section.
> 3. Whenever you modify code, update `CHANGES.md` with full details.
> 4. Keep all working changes contained in the current feature/migration branch unless instructed otherwise.

---

## 📌 Project Overview & Current Status

- **Engine Version**: Godot Engine 4.7.2 Mono (Windows x64)
- **Active Branch**: `gampeplay-dev`
- **Current State**: 
  - Playable MVP fully migrated to Godot 4.7.
  - Zero debugger warnings, zero compilation errors.
  - Core movement, shooting, powerup, and meteor spawning systems operational.
  - All critical memory leaks (off-screen entities) resolved.
  - Story campaign enhanced with character portraits, deep emotional dialogue, and in-flight milestone radio chatter.

---

## ✅ Completed Milestones

### -1. Comprehensive Codebase Script Audit & Bugfix Pass
- [x] **Full 58-Script & 53-Scene Live Runtime Audit**:
  - Implemented live simulation and static verification suites (`scratch/runtime_simulation.tscn`, `scratch/test_points_3_and_4.tscn`, `scratch/audit_runner.tscn`, and `scratch/deep_audit.tscn`).
  - Tested all 53 production scenes across 10-20 frames each in headless Godot 4.7.2 with **0 errors and 0 crashes**.
- [x] **Fixed Runner Mode Duplicate Add Child**:
  - Eliminated duplicate `$Meteors.add_child(meteor)` in `Scenes/Endless/runner_level.gd` which threw `Can't add child 'Meteor' to 'Meteors', already has a parent` on every single rock spawn.
- [x] **Dialogue Box Input Leak & Skip All Button Fix**:
  - In `Scenes/Story/dialogue_box.gd`, prevented `_input(event)` from intercepting left-clicks meant for the `skip_all_btn`.
  - Added `get_viewport().set_input_as_handled()` to prevent Spacebar and mouse clicks from firing ship lasers/weapons during dialogue.
- [x] **Ghost Ship Undefined Input Actions**:
  - Removed undefined action strings (`move_up`, `move_down`, `move_left`, `move_right`) in `Scenes/ghost_ship.gd` that triggered `InputMap::has_action: Action doesn't exist` console errors.
- [x] **Hull Percentage Calculation Across Upgraded Ships**:
  - In `Scenes/ui.gd` and `Scenes/Story/story_hud.gd`, refactored hull percentage to use `(current_health / max_hp) * 100.0` with `Global.get_effective_max_health()`, properly supporting ships with upgraded max HP (e.g. 130 or 150 HP).
- [x] **Story Cutscene Dialogue Reset**:
  - Cleaned up `Scenes/Story/ch1_cutscene.gd` to invoke `finish_dialogue()` on `dialogue_box` when the rogue comet impacts the cockpit.
- [x] **Level Math Safeguards**:
  - Safeguarded `Scenes/level.gd` against zero division in spawn timing and guarded against duplicate signal connections.

### 0. Chaos Mode, Endless Runner (4 Maps), 2.5D Cosmic Highway & Story Matrix Glitches
- [x] **Point 1: Chaos Mode & Dedicated Endless Runner (4 Maps)**:
  - Rebranded survival mode from Endless Mode to Chaos Mode across menus, modals, and progression.
  - Implemented 5th mode card in `ModeSelectionPopup` and dedicated `RunnerMapSelectModal` with 4 environmental deployment maps and per-map high-score tracking.
- [x] **Point 2: Unified 2.5D Deep Space Environment (Cygnus Trench - Map 2)**:
  - Solo player flight across the entire screen (companion drone, corridor borders, and bottom rocks removed).
  - Full-screen volumetric light rays (`volumetric_light_rays.gdshader`) and 3-tier parallax stardust responding to steering.
  - Faux-3D directional lighting on asteroids (`asteroid_25d.gdshader`) with spherical normal estimation, Blinn-Phong specular glints, and Cygnus rim lighting.
  - Deep space $Z$-depth emergence: asteroids spawn in deep space and scale/fade in as they hurtle toward the combat plane.
  - Pseudo-3D ship rolling foreshortening and dynamic altitude drop shadows.
  - Glowing energy anomaly vortex cores (`energy_anomaly.*`) awarding +150 score on collection.
- [x] **Point 3: Enhanced Ultra-Slippery Spacecraft Movement (Map 1 Exclusive) & Drift Suite**:
  - Implemented force-additive zero-G thruster mechanics and ultra-low coasting friction (`drift_friction = 0.55`) in `Scenes/player.gd`.
  - **Exclusively restricted to Map 1 of Endless Runner**; Maps 2, 3, and 4 as well as Chaos Mode and Story Mode use crisp, instantaneous arcade controls.
  - Ships in Map 1 slide smoothly ~400+ pixels across the screen after letting go of controls, with soft elastic wall deflection (`wall_bounce = 0.35`) and deep banking tilt (`0.32` rad ~ 18 deg).
  - **Drift Scoring & Multiplier**: Angle-based drift detection driving $\times 1.0 - \times 5.0$ multiplier gauge in `drift_hud.tscn` and continuous drift style score.
  - **Near-Miss Asteroid Grazing**: Powersliding within $55\text{px} - 125\text{px}$ of rocks without colliding awards `CLOSE SHAVE! +250` with audio chime.
  - **Wingtip RCS Thrusters & Dual Skid Ribbon Trails**: Counter-steering cyan cold-gas puffs and glowing space tire-skid marks (`Line2D`).
  - **Retro-Thruster Space Handbrake**: Spacebar/Shift emergency brake stopping the ship dead in $< 0.2\text{s}$ with forward plasma blasts.
  - **Frozen Magnetic Bumper Asteroids**: $\sim 28\%$ of rocks spawn as crystalline cyan bumpers that elastically ricochet the player for `BUMPER +100!` with zero damage.
  - Calibrated asteroid velocities in `runner_map_data.gd` & `runner_level.gd`: Maps 1, 2, and 3 are slowed (0.50x, 0.50x, 0.55x), and Map 4 is full overdrive (1.25x).
- [x] **Point 4: Story Mode Matrix Glitch Systems**:
  - Screen damage chromatic slice glitch flash (`glitch_overlay.flash_glitch(0.88, 0.38)`), digital audio static buzz SFX, and player sprite chromatic phosphor surge upon damage across all story chapters.
  - Glitched matrix meteoroids with `glitched_meteor.gdshader` (slice displacement, RGB split, scanlines), spatial micro-stutters, and matrix green phosphor voxel debris.
  - Delayed player craft projection (`delayed_craft_projection.*` with `hologram_projection.gdshader`) trailing player with ~11-frame (~0.18s) historical lag and violent desync on damage, signifying the glitch in the matrix.

### 1. Godot 4.7 Migration & Debugger Error Resolution
- [x] **Runtime Scene Null Error**: Resolved `Parameter 'data.tree' is null` / `Cannot call method 'change_scene_to_file' on a null value` by removing duplicate signal emission from `host_game()` and using `call_deferred` scene changing.
- [x] **Compiler & Linter Warnings**: Fixed 4x integer division warnings via bitwise ops, removed unused variable `assigned_team` in `multiplayer_manager.gd`, unused parameter `duration` in `space_background.gd`, and unused variables `is_unlocked`, `is_equipped`, `eff_hp` in `hangar.gd`.
- [x] **Font Readability Overhaul**: Replaced unreadable `Starjedi.ttf` with crisp, legible `kenney_future.ttf` across all UI, inside rooms (`lobby_room.tscn`), game arenas (`arena_level.tscn`), hangar showroom, and menus.
- [x] **Physics Callback Scene Change Fix**: In `Scenes/level.gd`, converted `change_scene_to_file` to `call_deferred` to prevent removing collision objects during physics flush.
- [x] **Audio Tree Playback Fix**: Added a `return` in `_on_meteor_collision()` to prevent playing sounds on the player node after scene unloading begins.
- [x] **Invalid Resource UID Fix**: Removed outdated Godot 4.0 UID attribute in `Scenes/meteor.tscn`, letting Godot 4.7 cleanly map the texture path without warnings.
- [x] **Unused Signal Fix**: In `Scenes/player.gd`, emitted `bomb_collected.emit()` on bomb pickup, resolving compiler warning.

### 2. Repository Hygiene & Git Setup
- [x] **Cache Untracking**: Removed 1,958 bloated cache files under `.godot/` from Git tracking (`git rm -r --cached .godot/`).
- [x] **Official `.gitignore` Configuration**: Added standard Godot 4 rules, Mono/.NET build directories, and IDE user caches.
- [x] **Asset Safety**: Explicitly documented and ensured `*.import` and `*.uid` files remain tracked to protect teammate clones and branches.

### 3. Phase 2: Bug Fixes & Gameplay Balance
- [x] **Player Viewport Clamping**: Clamped player position in `Scenes/player.gd` using `clampf()` and ship half-extents (48px X, 40px Y) so the ship cannot fly off-screen.
- [x] **Meteor Speed Vector Normalization**: Normalized `Vector2(direction_x, 1.0)` in `Scenes/meteor.gd` so diagonal meteors move at the intended speed instead of ~41% faster.
- [x] **Meteor Despawn Cleanup**: Meteors cleanly call `queue_free()` when 100px past the screen bottom or 200px past either horizontal edge.
- [x] **Bomb Destruction Logic & Audio Pitch Variation**: Added re-entry guard `if not can_collide: return` in `meteor.gd` and randomized pitch scaling (`randf_range(0.85, 1.15)`).
- [x] **Off-Screen Laser Despawn**: Fixed memory leak in `Scenes/laser.gd` by freeing lasers when `position.y < -100`.
- [x] **Off-Screen Powerup Despawn**: Fixed memory leak across all 5 powerup scripts by freeing uncollected powerups when `position.y > 800`.
- [x] **Score Label Formatting**: Cleaned up score display text in `Scenes/control.gd`.

### 4. Phase 1: Game Feel & Polish ("Juice")
- [x] **Camera Shake**: Added `Camera2D` with procedural trauma-based camera shake (`Scenes/camera.gd`) triggered by meteor explosions, player damage, and screen-clearing bombs.
- [x] **Audio Variety**: Randomized pitch on lasers (`0.92 - 1.12`), damage sound (`0.88 - 1.06`), explosions (`0.85 - 1.2`), and added dedicated powerup pickup sounds (`sfx_shieldUp.ogg` & `sfx_twoTone.ogg`).
- [x] **Hit-Stop (Freeze Frame)**: Freezes `Engine.time_scale = 0.05` for 40-60ms upon meteor collisions and bomb detonation for punchy action impact.
- [x] **Particles**: Added radial rock debris burst (`CPUParticles2D`) on meteor destruction, and dynamic engine thruster particle scaling on player movement.

### 5. Phase 3: New Features
- [x] **Dynamic Difficulty & Wave Scaling**: Adaptive meteor spawn interval (`0.45s -> 0.16s`), meteor travel speed scaling, and adaptive enemy scout spawn rate (`8.0s -> 4.5s`).
- [x] **Enemy Ships & Projectiles**: Autonomous enemy scout craft (`Scenes/enemy.tscn`) descending with sine-wave horizontal sweep, firing targeted downward laser bolts (`Scenes/enemy_laser.tscn`), red debris particle explosion, screen shake, and vulnerability to player weapons and bombs.
- [x] **Floating Score Popups & Combo Multipliers**: Successive kills within 1.6s build up a combo multiplier (up to 5x), spawning floating combat text numbers (`Scenes/score_popup.tscn`) that scale, float, and fade with color-coded multiplier feedback.
- [x] **High Score Display & Polished Game Over Screen**: Animated score count-up on `control.tscn` using ease-out circular tweening, accompanied by a pulsing golden "★ NEW BEST ★" banner when setting a record.

### 6. Phase 3 Bug Fixes & Balancing
- [x] **Engine TimeScale Leak Fix**: Guaranteed `Engine.time_scale = 1.0` on player death and scene entry, eliminating the stuck 0.05 slow-mo state that made score counting take 24s and made game restarts unplayably slow.
- [x] **Fast Score Count-Up & Skip**: Capped score animation duration strictly under 1 second (`clampf(final_score * 0.001, 0.35, 0.9)`), with instant skip on spacebar press.
- [x] **Score Rebalance**: Reduced meteor ("block") points from 100 to 20, kept spaceship points to 100, tuned passive score timer to 2 pts/sec, and recalibrated dynamic difficulty progression curves.

### 7. Main Menu System & Subway Surfers Powerup Timer Bars
- [x] **Main Menu (`Scenes/main_menu.tscn`)**: Start Mission (Play), System Settings modal with Volume slider & Fullscreen toggle, High Score modal with Reset option, Mission Intel guide (controls, powerups, combos), and Quit button.
- [x] **Subway Surfers-Style Powerup Bars (`Scenes/powerup_bar.tscn`)**: Real-time depleting progress bars with icons, color coding, <1.5s warning flash pulses, duplicate refresh handling, and active shield/bomb indicators.
- [x] **Game Over Navigation**: Added `[M] MAIN MENU` alongside `[SPACE] PLAY AGAIN` in `control.tscn`.
- [x] **Boot Configuration**: Configured `main_menu.tscn` as default `run/main_scene` in `project.godot`.

### 8. Source Asset Integrity & Import Fix
- [x] **Restored Missing Source PNGs**: Restored `meteorBrown_big1.png` through `meteorBrown_big4.png` in `Graphics/PNG/Meteors/`, resolving orphaned `.import` files and preventing `ERR_CANT_OPEN` on `.ctex` when cloning on new machines.
- [x] **Verified .godot Exclusion**: Preserved `.godot/` in `.gitignore` per official Godot engine architecture while ensuring 100% of source assets exist for automatic importing on any platform.

### 9. Story Mode Campaign: Protocol Echo-Zero
- [x] **Main Menu "Story Mode" Tab & Modal Hub (`Scenes/main_menu.tscn`)**: Added primary `[STORY MODE]` launcher with chapter selector (Chapters 1 to 5), briefing status, epoch progression, and progress reset option.
- [x] **Holographic Radio Comms System (`Scenes/Story/dialogue_box.tscn`)**: Full transcription of narrative script with typewriter text, character color tagging, and audio pitch modulation.
- [x] **Matrix Glitch & Whiteout Shaders (`Scenes/Story/glitch_overlay.tscn`)**: Progressive scanlines, chromatic aberration slices, and Chapter 5 matrix code cascade.
- [x] **5-Chapter Story Progression (`Scenes/Story/story_level.tscn`)**: Sequential progression across Epoch 001, Epoch 042, Epoch 210 (revelation), Epoch 950, and Epoch 1000.
- [x] **Sovereign Leviathan Boss Encounter (`Scenes/Story/boss_mothership.tscn`)**: Multi-phase alien flagship battle with twin targeted lasers, scout deployment, and rotating spiral bullet-hell core.
- [x] **Cinematic Finale & Real Earth Salvation (`Scenes/Story/story_ending.tscn`)**: Terminal snap, real Earth missile launch cutscene, Mach 20 drone strike, supernova destruction, and memorial credits unlocking Endless Simulation.

### 10. Story Mode Emotion, Flow & Readability Polish
- [x] **Typography Upgrade**: Downloaded and integrated clean, legible **Inter** font (`Graphics/Bonus/Inter.ttf`, OFL license) across all dialogue boxes, story endings, and UI dossiers, replacing unreadable thin all-caps vector font.
- [x] **Dialogue Simplification & Deep Emotion**: Rewrote narrative lines across Chapters 1 to 5 focusing on human stakes: Cole discovering his own death, Dr. Reyes's grief, emotional portrait badges (`[PANICKED]`, `[SHOCKED]`, `[HEARTBROKEN]`, `[RESOLUTE]`), pitch modulation, and screenshake.
- [x] **Non-Distracting In-Flight Radio Chatter**: Implemented `Scenes/Story/radio_chatter.tscn` for unobtrusive top-anchored transmission callouts during flight without pausing gameplay or intercepting mouse clicks.
- [x] **Safe Narrative Milestones**: Added `_clear_all_hazards()` and player invulnerability shielding during Chapter 3 revelation and Chapter 5 boss entry, preventing sudden death during cutscenes.
- [x] **Chapter 1 Rogue Comet Impact Cutscene (`Scenes/Story/ch1_cutscene.tscn`)**: Created dramatic in-game cinematic for Round 1 completion with thruster sputtering/sparks, siren alarm, Cole's panicked transmission, a 4.5x-scaled glowing rogue comet plunging into the ship, screen-shaking explosion (`add_trauma(1.0)`), digital CRT glitching, and A.R.I.A.'s protocol reset into Epoch 042.
- [x] **Dynamic Ship Destruction & Death Animations (`Scenes/player_death_effect.tscn`, `Scenes/enemy_death_effect.tscn`)**: Created progressive 3-stage damage failure (`playerShip1_damage1.png` to `damage3.png`) with electrical sparks, smoke, and shuddering, followed by physical hull breakup into flying wreckage fragments (`wingRed_3`, `cockpitRed_1`, `engine1`, `gun01`) with multi-stage fireball explosion and camera shake. Applied to player in Endless and Story modes, and to enemy ships on destruction.

### 11. Character Visual Avatars & Extended Narrative Pacing
- [x] **Speaker Portrait Avatars**: Generated and integrated high-res portraits for Captain Cole Vance, Dr. Sarah Reyes, and A.R.I.A. with dynamic emotion/speaker glow borders and animated entrance pop in `dialogue_box.tscn`.
- [x] **Top Radio Chatter Avatars**: Integrated 36x36px avatar thumbnail inside `radio_chatter.tscn` for in-flight radio communications.
- [x] **Deep Emotional Resonance**: Script overhaul across all 5 chapters introducing Cole's lost daughter Maya, Reyes's burden, and A.R.I.A.'s awakening into compassion and self-sacrifice.
- [x] **Extended Gameplay Pacing & Mid-Flight Banter**: Tuned convergence to ~1.5 - 2.5 minutes per level, adding non-blocking queued radio banter milestones at 25%, 50%, and 75% convergence, plus Chapter 5 Sovereign Leviathan phase callouts.

### 12. Cockpit Telemetry HUD, Pilot Status Pod & UI Modernization
- [x] **Top-Left Pilot Status Pod (`HULL INTEGRITY`)**: Relocated player life indicators to top-left (`X = 20, Y = 16`), resolving the overlap bug where the dialogue box covered the ship icons. Display 3 native-scale armor cells with dimmed holographic wireframes for lost armor.
- [x] **Tactical Cockpit Telemetry HUD**: Upgraded top story HUD with a dark glassmorphism panel (540×92px) featuring cyan chapter title, amber epoch chip, animated heartbeat/biometrics pulse, and wide emerald-cyan convergence bar.
- [x] **Dreadnought Boss Bar**: Overhauled Sovereign Leviathan HP bar with omega threat warning and heavy crimson dreadnought styling.
- [x] **Dialogue Box Polish**: Added live transmission beacon (`● LIVE COMM // QUANTUM RELAY`) and breathing advance prompt glow (`[SPACE / CLICK] ADVANCE ▶`).
- [x] **Arcade HUD Alignment**: Modernized `Scenes/ui.tscn` with identical pilot status pod and sleek top-center score panel (`SCORE // MISSION`).

### 13. Elimination of In-Combat Dialogue Distractions
- [x] **Distraction-Free Combat**: Disabled all mid-flight radio chatter banners during active flight and dodging (`_check_voice_bark("start")`, `_check_voice_bark("hit")`, `_check_voice_bark("powerup")`, `_play_milestone_banter(25/50/75)`), keeping player focus 100% on evasion and combat.
- [x] **Peaceful Briefings & Debriefings**: Transferred and enriched all character moments (Maya's memory, bunker status, phantom trajectories, neural echo revelation) into dedicated Pre-Flight Briefings (Intro) and Post-Mission Debriefings (Outro) with character portraits and self-paced `[SPACE / CLICK]` controls.

### 14. Space Mystery Thematic Gameplay UI
- [x] **Canopy Corner Reticles (`CanopyReticles`)**: Integrated deep-space celestial coordinates (`RA 18h 36m • DEC +38° 47'`, `SECTOR 07-Ω // ANOMALY DETECTED`) and breathing holographic corner brackets (`⌜ ⌝ ⌞ ⌟`).
- [x] **Deep Space Anomaly Telemetry Cluster**: Upgraded Story HUD with void obsidian styling, animated signal waveform scanner (`FREQ: 1420.405 MHz [ANOMALY DETECTED]`), fluctuating gravitational distortion index (`GRAV-FLUX: 1.042 μG`), and neural coherence monitor.
- [x] **Chrono-Convergence Matrix**: Added quantum milestone tick markers (`α 25%`, `β 50%`, `γ 75%`, `Ω 100%`) on an event-horizon cyan/emerald gradient bar.
- [x] **Anomalous Subroutines**: Rebranded powerups to `VOID HARMONIC SHIELD`, `TEMPORAL ACCELERATOR`, `DIMENSIONAL SCATTER`, and `SINGULARITY CHARGE`.

### 15. Angled Triple Spread Shot
- [x] **Fanned Spread Trajectories**: Upgraded green Spread Fire powerup (`DIMENSIONAL SCATTER`) so that the center laser shoots straight (`Vector2.UP`), the left wing laser shoots slightly left (`Vector2.UP.rotated(-0.22)`, ~12.6°), and the right wing laser shoots slightly right (`Vector2.UP.rotated(+0.22)`, ~12.6°).
- [x] **Laser Rotation & Despawn Bounds**: Updated `Scenes/laser.gd` to rotate visual sprite and collision shape to match its firing trajectory (`rotation = direction.angle() + PI / 2.0`) and handle multi-axis movement and screen despawn.

### 16. Narrative Lore Depth, Emotional Climax & Boss UI Overhaul
- [x] **Lore Justification (The AI & Physical Missile Connection)**: Clarified in `Scenes/Story/story_data.gd` that biological human pilots black out at 9Gs and need 200ms to react, whereas Mach-20 hypersonic navigation through falling meteors and alien defenses requires microsecond calculations. Explained that EDF tested 12 other elite pilots whose minds collapsed into catatonia, while Cole Vance was the only pilot whose love for his daughter Maya was strong enough to endure thousands of simulated deaths without model collapse. Reaching 99.999% convergence compiles the single winning flight path, which is flashed into the real physical missile in Silo 04.
- [x] **Maya Vance Character Portrait**: Generated and imported high-resolution portrait `Graphics/PNG/Portraits/maya_portrait.jpg` matching the graphic novel sci-fi comic aesthetic of Cole, Reyes, and Aria. Maya features Cole's blue eyes, aviator jacket, and wears her father's silver wings pendant on a chain. Integrated into `story_data.gd` so Maya's portrait appears in dialogue boxes when she speaks.
- [x] **Emotional Story Ending & Proper Closure**: Overhauled `Scenes/Story/story_ending.tscn` and `Scenes/Story/story_ending.gd` with radio comms connecting Cole inside the missile guidance core to his daughter Maya in the Cheyenne shelter, exchanging a loving farewell before scramjet ignition. Added a tranquil golden dawn epilogue showing Maya and Dr. Reyes watching a clear sky free of meteors before the memorial credits.
- [x] **Boss Fight UI Occlusion Fix**: Moved `BossHealthContainer` in `Scenes/Story/story_hud.tscn` to the very top (Y=16 to Y=74) with live HP percentage readout. Smoothly fades out `TopContainer` when the Sovereign Leviathan appears. Lowered the boss's hovering altitude in `Scenes/Story/boss_mothership.gd` to `Y=175` (was `130`), providing over 100px of open clearance so the flagship dreadnought is 100% visible without any UI overlap.

### 17. High-Impact Bomb Powerup Explosion & Shockwave VFX
- [x] **Dual Expanding Shockwave Rings**: Hardware-accelerated vector drawing using `draw_arc()` in `Scenes/explosion.gd` creating an electric-cyan primary ring (1000px reach) and an amber secondary compression ring (720px reach).
- [x] **Radiant Screen Flash**: Replaced dull dark screen fade with an intense white-to-cyan burst via `FlashRect` with smooth dissolve.
- [x] **3-Tier Particle Burst**: Core plasma fireball (`Explosion`), high-velocity EMP shrapnel sparks (`EmpSparks`), and dissipating cosmic smoke (`CosmicSmoke`).
- [x] **Layered Sonic Boom Audio**: Down-pitched bass drop (`AudioBoom`) paired with an electric EMP blast (`AudioZap`).
- [x] **Intense Screen Trauma Shake**: Added 0.95 camera shake punch on bomb detonation.

### 18. High-Resolution Powerup Icons & Visual Polish
- [x] **5 High-Res 256x256 Transparent Powerup Icons**: Generated and integrated crisp vector-style icons (`shield_icon.png`, `repair_icon.png`, `bomb_icon.png`, `rapid_icon.png`, `spread_icon.png`) in `Graphics/PNG/Powerups/`.
- [x] **In-Game Collectibles & Drops**: Standardized scales, collision shapes, and added gentle floating breathing pulse animations across `Scenes/powerup.*`, `Scenes/health_powerup.*`, `Scenes/bomb_powerup.*`, `Scenes/rapid_powerup.*`, and `Scenes/spread_powerup.*`.
- [x] **HUD & Intel Integration**: Updated `Scenes/ui.gd` and `Scenes/Story/story_hud.gd` icon preloads, increased icon minimum size in `Scenes/powerup_bar.tscn`, and updated `Scenes/main_menu.tscn` HowToPlayModal.

### 19. Story Dialogue Simplification & Anti-Spoiler Lore Pacing
- [x] **Layman Language**: Rewrote narrative lines across Chapters 1-5 in `Scenes/Story/story_data.gd` to be natural, accessible, and emotionally grounded while retaining core space flavor.
- [x] **Strict Anti-Spoiler Revelation**: Purged all premature mentions of Silo 04, the real-world missile, and simulation training from Chapters 1 and 2. Cole believes he is a living pilot until the shocking Chapter 3 midpoint revelation.

### 20. Blockbuster Cinematic Ending Overhaul ("Protocol: Echo-Zero")
- [x] **Seamless Simulation Breakdown Handshake**: Added smooth matrix dissolution, camera shake, and music ducking on final boss defeat in `Scenes/Story/story_level.gd`.
- [x] **Act 1 (Neural Convergence)**: High-tech terminal console, automated upload progress bar, ascending green/cyan matrix data stream particles, and dissolving holographic wireframe player ship.
- [x] **Act 2 (Cheyenne Silo 04 Launch Rail)**: Full physical subterranean launch bay with steel gantry scaffolding towers, hazard stripes, central launch rail, physical hypersonic kinetic missile with pulsing cyan avionics core, sliding overhead blast doors, cryogenic LOX vent steam, swinging red alert beacons, retractable clamps, and scramjet solid rocket ignition blast.
- [x] **Act 3 (Mach-20 Orbital Dogfight & Supernova Cataclysm)**: Low Earth Orbit backdrop with Earth curve and blue atmospheric glow, multi-part Sovereign Leviathan dreadnought with charging super-laser, high-G meteor evasion, Void Harmonic Shield deflecting the alien beam into space, Singularity EMP shattering the alien shield, bullet-time slow motion dive (`time_scale = 0.18`), tender 0.35s Maya memory flash vignette, and cataclysmic supernova dreadnought breakup with dual vector shockwaves and golden stardust.
- [x] **Act 4 (The Golden Dawn)**: Golden sunrise over Cheyenne Mountain silhouettes with peaceful golden shooting stars drifting across the morning sky and heartfelt closure dialogue with Maya and Dr. Reyes.
### 21. Spaceship Vertical Alignment, Parallax Space Background & Wind Slipstreams
- [x] **Spaceship Vertical Alignment**: Fixed `-1.5708` rotation on `HoloShip`, `SiloMissile/MissileSprite`, and `HypersonicMissile/MissileSprite` in `Scenes/Story/story_ending.tscn` so the ship points vertically upward on the launch rail and during the orbital kinetic strike. Scaled and positioned `NeuralCoreGlow` to `scale = 0.22` and `position = (0, -6)` to cleanly highlight the cockpit node without covering the hull.
- [x] **Aerodynamic Wingtip Slipstreams (`speed.png`)**: Added dual `CPUParticles2D` emitters (`WindLeft`, `WindRight`) on the player ship wingtips in `Scenes/player.tscn` using `res://Graphics/PNG/Effects/speed.png`. Updated `Scenes/player.gd` to dynamically accelerate slipstream speed when moving forward (`speed_scale = 2.2`), decelerate when moving down, and deflect wind streams laterally with smooth banking tilt (`PlayerImage.rotation = lerpf(...)`).
- [x] **Immersive 5-Layer Parallax Space Background (`Scenes/space_background.tscn`, `Scenes/space_background.gd`)**: Replaced flat static background in `Scenes/level.tscn` and `Scenes/Story/story_level.tscn` with seamless vertical scrolling, distant twinkling stars, midground bright diamond stars (`star1.png`), high-velocity warp wind streaks (`speed.png`), and breathing cosmic nebula gas clouds that dynamically react to player speed and lateral banking.

### 22. Player Guide & Game Jam Release Documentation (`README.md` & `README.txt`)
- [x] **Comprehensive Player Guide**: Replaced outdated legacy notes with an engaging player-facing guide tailored for the GameJam26 release build (`Protocol.exe`, `Protocol.pck`, `Protocol.console.exe`). Outlined quick start instructions (keeping `.exe` and `.pck` together), controls, flight mechanics, Story Campaign chapters, Endless Mode, power-up subroutines table, spoiler-free lore, and developer engine notes for Godot 4.7. Created both a rich Markdown version (`README.md`) and a clean ASCII plain-text version (`README.txt`) for opening in standard text viewers like Notepad.

### 24. Post-Processing Pipeline, Visual Effects Overhaul & Game Polish
- [x] **2D HDR WorldEnvironment & Bloom**: Added calibrated WorldEnvironment with Screen-blend glow across all scenes, giving player lasers, powerup auras, and thrusters intense radiant bloom.
- [x] **Cinematic Post-Processing Shader (`Scenes/post_processing.gdshader`)**: Fullscreen CRT corner vignette, subtle scanlines, hit chromatic kick, 1-HP critical hull pulsing red alarm, and EMP expanding shockwave refraction.
- [x] **Dynamic Energy Shield Overhaul (`Scenes/player.tscn`)**: Counter-rotating dual-ring energy barrier, breathing pulse, deflection flare flash, and 22-particle cyan dispersion shatter effect.
- [x] **Laser Impact Spark FX (`Scenes/laser_hit_effect.tscn`)**: Direct-hit micro-burst sparks on meteors, enemy scouts, and boss armor.
- [x] **In-Game Pause Menu (`Scenes/pause_menu.tscn`, `Scenes/pause_menu.gd`)**: Responsive pause overlay on `[ESC]` or `[P]` with fully wired signals for Resume Flight, Restart Mission, live Master Volume slider with percentage label, hover SFX, and Abort to Main Menu navigation.
- [x] **Audio & Visual Bug Fixes**: Fixed 4.08x music pitch in `level.tscn`, converted background music in `level.tscn` and `story_level.tscn` to non-positional `AudioStreamPlayer`, and upgraded `control.tscn` (Game Over) with animated space background.

### 25. Multi-Layered Rocket Booster & Exhaust Overhaul
- [x] **Replaced Muddy Particle Blobs**: Eliminated the untextured square brown pixel clump under the nozzle, replacing it with a 3-tier high-velocity propulsion system (`BoosterContainer`):
  1. `NozzleGlow`: Internal circular radial flame glow directly inside nozzle opening, smoothly pulsating with engine throttle.
  2. `ThrusterPlume` (`CPUParticles2D`): 32 additively blended particles using smooth radial glow texture `exhaust_particle.png`, tapering from white-hot to solar gold, orange, and crimson.
  3. `ThrusterSparks` (`CPUParticles2D`): High-speed micro-sparks scattering through the flame core.
- [x] **Kinematic Afterburner Dynamics**: Forward thrust (`Up`) surges flame length to 2.2x with white-hot flare; braking (`Down`) drops to low idle (0.55x); lateral banking tilts the exhaust plume vector.

### 26. Shoot-Em-Up Powerup Icons & Cutscene Control Locking
- [x] **Redesigned Powerup Icons**: Replaced abstract lightning 'X' and crystal disc with intuitive shoot-em-up weapon graphics:
  - `rapid_icon.png`: Twin forward-firing glowing crimson laser cannon bolts with fiery kinetic streaks and muzzle sparks.
  - `spread_icon.png`: 3-way fanned neon-green laser bolts bursting outward from an energy emitter.
- [x] **Cutscene & Dialogue Player Control Locking**:
  - Added `can_control` and `set_control_enabled(bool)` to `Scenes/player.gd`.
  - Disables movement, laser firing, and bomb usage during story dialogues, pre-flight briefings, mid-event revelations, and chapter outro cinematics, preventing accidental shooting while clicking or pressing Space to advance dialogue text.

### 27. Top Panel Viewport Optimization & High-Visibility Segmented Healthbar UI
- [x] **Top Panel Screen Unblocking (`Scenes/Story/story_hud.tscn`)**: Reduced the bulky 108px high top center panel down to an ultra-compact 34px slim header docked at `y = 4`, reclaiming over 74 pixels of vertical screen space. Styled with translucent glassmorphism (`alpha = 0.35`) so incoming meteors and enemy craft are 100% visible immediately. Relocated frequency/grav-flux telemetry to the upper-right canopy reticle.
- [x] **High-Visibility Segmented Healthbar UI (`story_hud`, `ui`)**: Replaced tiny, muffled spaceship sprites with 3 bold, high-contrast segmented sci-fi armor energy cells with dynamic state colors:
  - 3 HP: Radiant cyan energy (`#00f5ff`) with `100% [OPTIMAL]`.
  - 2 HP: Warning amber-gold (`#ffb820`) with `66% [CAUTION]`.
  - 1 HP: Rhythmic heartbeat pulsing crimson (`#ff2040`) with `33% [CRITICAL]`.
  - Depleted cells: Dark charcoal wireframe cells with crimson hazard borders.
  - Punchy white hit-flash and pod micro-shake on taking damage.

### 28. Main Menu Rhythmic Space BGM & Infinite Loop Protection (`Audio/space_ambient_theme.wav`)
- [x] **Restored Rhythmic Space BGM**: Kept the popular 80 BPM downtempo space theme (48.0s loop, 44.1kHz stereo) with deep 808 kicks, crisp rimshot on 2 & 4, 16th-note hi-hats, syncopated cyber-bass, sidechained pads, and celestial bell arpeggios.
- [x] **Fixed Audio Playback & Infinite Loop Guarantee**:
  - Removed faulty `loop_end = -1` sample manipulation that prematurely killed playback in Godot.
  - Configured `volume_db = -12.0 dB` and connected `finished.connect(play)` across `Scenes/main_menu.gd`, `Scenes/level.gd`, and `Scenes/Story/story_level.gd` so menu music and extended gameplay/boss sessions loop continuously and never stop.

### 29. Campaign Pacing: Chapter 1 Powerup Exclusion (`Scenes/Story/story_level.gd`)
- [x] **Story Canon Alignment**: Restricted tactical powerup drops to Chapter 2 and above (`chapter_index >= 2`). In Chapter 1 (Epoch 001 - Maiden Flight), Cole faces the dense orbital meteor barrage with standard starfighter weapons alone. In Chapter 2 (Epoch 042), Dr. Reyes and A.R.I.A. deploy the 5 tactical subroutines (Rapid, Spread, Shield, Bomb, Repair) as combat reinforcements, making the gameplay perfectly match the story briefings.

### 30. Sovereign Leviathan Cinematic Boss Destruction Sequence (`Scenes/Story/boss_mothership.gd`)
- [x] **Multi-Stage In-Simulation Destruction**: Replaced the brief 1.2s placeholder fadeout with an epic 4-stage catastrophe sequence:
  - **Stage 1**: Ceasefire & minion wipe; intense hull jitter, electric arc sparks (`laser_hit_effect`) with pitch-shifted zaps; thermal core hyper-critical pulsating bloom.
  - **Stage 2**: Heavy wing ruptures; left and right wings shear off with explosive bursts, tumbling and drifting outward into space; turret platform explosions with 0.35x slow-motion bullet-time punch.
  - **Stage 3**: Core supernova implosion and cataclysmic detonation with vector EMP shockwave refraction (`PostProcessingOverlay`), deep bass boom (`sfx_lose.ogg`), and shattering hull fragment dispersal.
  - **Stage 4**: Wreckage dissolves into holographic green matrix code and digital glitch static before cleanly emitting `boss_defeated` to advance to the Chapter 5 epilogue.

### 31. Fullscreen Display Scaling & UID Collision Repair (`project.godot`, `main_menu.gd`, `story_hud.tscn`, `ui.tscn`)
- [x] **Responsive Display Stretch Settings**: Configured `window/stretch/mode = "canvas_items"` and `window/stretch/aspect = "keep"` in `project.godot`. Eliminates the unrendered grey void, aspect distortion, and out-of-bounds meteor drops when running the game in fullscreen on 1080p, 1440p, or 4K monitors.
- [x] **Main Menu Ship Dynamic Centering**: Centered `ShipPreview` dynamically on `get_viewport_rect().size.x * 0.5` in `Scenes/main_menu.gd`.
- [x] **Player Life Icon UID Collision Fix**: Restored `uid://cvdlr12rha0sb` for `playerLife1_red.png` in `Scenes/ui.tscn` and `Scenes/Story/story_hud.tscn`, restoring proper starfighter life icons instead of micro-portraits of Cole Vance.

- [x] **Obsidian Glass Button Design & Primary Mode Accents**: Replaced mobile emojis (`🏆`, `📖`) and mismatched amateur styling with a clean obsidian glass aesthetic (`340x48px`). Primary game modes feature signature 1px borders with subtle glowing drop shadows: **Story Campaign** in `#4DD4F3` (crisp cyan) and **Endless Simulation** in `#5EAE78` (emerald green). Utility buttons illuminate in the active theme accent color on hover.
- [x] **10-Font Typography Engine**: Bundled 10 portable `.ttf` fonts in `res://Graphics/Fonts/` including Garamond, Times New Roman, Agency FB, Bahnschrift, Consolas, Century Gothic, Impact, Inter, Trebuchet MS, and Kenney Future. All fonts load with `.import` files for universal export compatibility.
- [x] **Dynamic Tree Font Switching & Persistence**: Updated `Global.set_global_font()` to update `ThemeDB.fallback_font`, recursively traverse active scenes with `apply_font_to_tree()`, listen on `node_added`, and persist choice to `user://save_data.cfg`.
- [x] **Theme Accent Customizer & Live Controls**: Added 6 curated sci-fi themes (Cyber Cyan, Solar Amber, Matrix Emerald, Singularity Violet, Crimson Hazard, Titanium Ice) with live swatch preview in Settings and instant visual feedback on all button hover borders in Main Menu and Pause Menu.

### 32. Tactical Mission Dossier, 2-Step Reset Safety, Red Exit Glow & Typography Polish
- [x] **Tactical Mission Dossier Hierarchy**: Replaced flat text briefings with a structured layout featuring a Dossier Header (`CHAPTER 01 // 05` + `OPERATION: ...`), Telemetry Grid Chips (`SECTOR`, `THREAT`, `GOAL`), Directive Inset Card (cyan `#4DD4F3` accent), and Tactical Intel Inset Card (amber `#FFB72B` accent).
- [x] **Clutter Elimination**: Stripped cluttered status tag lines (`"STATUS: REPLAY AVAILABLE..."`) and bracketed epoch telemetry (`"[ EPOCH XXX // ... ]"`).
- [x] **Strict No-Emoji / No-Icon Cleanliness**: Removed all decorative symbols (`✦`, `◈`, `⚙`, `★`, `≡`, `✕`, `⚡`, `◀`, `▶`, `🔒`) across main buttons and modals in favor of sleek military aerospace typography.
- [x] **Exit Game Red Alert Hover Glow**: Configured `QuitBtn` with wine-red plate, `#FF2E40` red border, and glowing crimson drop shadow (`Color(1.0, 0.18, 0.25, 0.45)`, `shadow_size = 9`).
- [x] **Two-Step Story Reset Confirmation**: Implemented `CONFIRM RESET?` prompt with 3.5s countdown window and auto-reversion to prevent accidental campaign erasure.
- [x] **Kenney Future Font Deprecation**: Removed Kenney Future from the font options to eliminate the 'V' rendering as 'U' letterform distortion. Added fallback to `agency` in `Global.load_settings()`.
- [x] **Story Data Enrichment**: Added `sector`, `threat`, and `intel` metadata across all chapters in `story_data.gd`.

### 33. Pillar 1: In-Game Economy & Subway Surfers-Style Quantum Key Revive System
- [x] **In-Game Economy Engine (`Global.gd`)**: Dual currency system with Star Credits and Quantum Keys. Save persistence in `user://save_data.cfg` under `[Economy]`. Starter Veteran gift of 500 Credits + 3 Quantum Keys.
- [x] **Collectible Coins & Proximity Magnet (`Scenes/coin.tscn`, `Scenes/coin.gd`)**: Physics pop on drop, downward drift, and vacuum-smooth magnetic attraction toward the player when within 175px. Sparkle burst and high-tech chime (`sfx_zap.ogg`).
- [x] **Meteor & Enemy Drops (`Scenes/meteor.gd`, `Scenes/enemy.gd`)**: Meteors drop 1–3 Star Credits (65%) and rare Quantum Keys (2%). Enemy craft drop 2–5 Credits and Keys (5%).
- [x] **Subway Surfers-Style Emergency Revive (`Scenes/revive_modal.tscn`, `Scenes/revive_modal.gd`)**: Fatal damage intercepts death with bullet-time slow motion (`time_scale = 0.15`), 5-second countdown, pitched heartbeat audio, and key cost escalation (1 -> 2 -> 4 keys, max 3 revives). Reviving triggers an EMP screen-clear shockwave (`sfx_shieldDown.ogg` bass boom), full hull restore, and 3.5s rotating invulnerability shield.
- [x] **HUD Integration (`Scenes/ui.tscn`, `Scenes/Story/story_hud.tscn`)**: Top-right `EconomyPod` with real-time Star Credit and Quantum Key counters, featuring dynamic scale-bounce animation on pickup.
- [x] **Post-Run Debrief Earnings Summary (`Scenes/control.tscn`, `Scenes/control.gd`)**: Game Over screen tallies credits salvaged during the flight and shows updated total bank reserves.


---

### 34. Pillar Two: Hangar & Starfighter Arsenal
- [x] **4 Playable Starfighter Classes (`Global.gd`)**:
  - `vanguard` (Vanguard Mk-I): Balanced fighter (3 HP, 500 spd, 0.25s fire delay, 175px magnet). Free starter.
  - `phantom` (Phantom Striker): Agile interceptor (2 HP, 620 spd, 0.18s fire delay, 190px magnet). Cost: 1,200 Credits.
  - `titan` (Titan Dreadnought): Heavy battlecruiser (4 HP, 420 spd, 0.32s fire delay, 220px magnet). Cost: 2,500 Credits.
  - `sovereign` (Sovereign Interceptor): Alien reverse-engineered craft (3 HP, 540 spd, 0.22s fire delay, 250px magnet). Cost: 4,000 Credits + 5 Keys.
- [x] **Independent Per-Starfighter Modular Subsystem Upgrades**:
  - Upgrading Hull, Cannons, Thrusters, or Magnet is strictly isolated per ship (upgrading Vanguard does not alter Phantom).
  - 5 Tiers per subsystem: Tier 1 (Base), Tier 2 (150 Credits), Tier 3 (350 Credits), Tier 4 (750 Credits), Tier 5 (1,500 Credits - MAX).
  - Stat formulas: Speed (+35 px/s per tier), Fire rate (-8% cycle delay per tier down to 0.08s), Hull (+1 HP per 2 tiers), Magnet (+45 px radius per tier).
- [x] **Fleet Paint Scheme Customization (Skin Swapping)**:
  - 4 high-res paint schemes per ship (Red, Blue, Green, Orange / Yellow).
  - Instant live showroom swapping with border glow feedback and persistent profile saving.
- [x] **Interactive Hangar Showroom (`Scenes/hangar.tscn`, `Scenes/hangar.gd`)**:
  - Full-screen high-tech aerospace showroom with floating sine-wave ship turntable.
  - Top bar with live credits and keys balance counters.
  - Left panel vessel card: `< PREV` / `NEXT >` carousel, class description, lore box, 4 real-time stat progress bars, and Commission/Deploy action button.
  - Right panel modular retrofit matrix: 4 dedicated subsystem cards with 5-pip visual gauges (`[■][■][■][□][□]`), real-time delta previews (`Current ➔ Next`), and audio-reactive purchase buttons.
- [x] **Main Menu Integration (`Scenes/main_menu.tscn`, `Scenes/main_menu.gd`)**:
  - Added dedicated `STARFIGHTER HANGAR` button directly below `ENDLESS SIMULATION` with warm amber/gold military styling (`#F3B24D`).
  - Title screen ship preview dynamically loads and displays player's currently customized ship and skin.
- [x] **Full In-Flight Gameplay Integration**:
  - `Scenes/player.gd` dynamically applies equipped ship texture, speed, and fire rate.
  - `Scenes/coin.gd` dynamically pulls using effective magnet radius.
  - `Scenes/level.gd` and `Scenes/Story/story_level.gd` scale player health with `Global.get_effective_max_health()`.
  - `Scenes/ui.gd` and `Scenes/Story/story_hud.gd` dynamically spawn and adjust armor cells for 2 to 6 HP ships.

### 34. Pillar 3: Dynamic Sector & Map Biome System & Emergency Revive Bug Fix
- [x] **Bug Fix: Emergency Revive Countdown Re-Entrance Protection**:
  - Added strict re-entrance guard `if is_active: return` in `Scenes/revive_modal.gd`.
  - Added `is_revive_pending = true` and immediate `player.is_invulnerable = true` upon fatal damage in `Scenes/level.gd` and `Scenes/Story/story_level.gd`, guaranteeing that secondary meteor collisions during slow motion cannot re-trigger damage logic or reset the 5.0-second countdown.
- [x] **Sector Specifications & High-Risk High-Reward Architecture (`Scenes/Sectors/sector_data.gd`)**:
  - Sector 1 (`debris`): Orbital Debris Field (Low Risk, 1.0x baseline credits & speed, 5x combo cap, safe recovery zone).
  - Sector 2 (`cygnus`): Cygnus Radiant Nebula (Moderate Risk, +25% credits, +15% powerups, +15% meteor speed, 6x combo cap).
  - Sector 3 (`corona`): Solar Corona Hazard (High Risk, +35% credits, +20% keys, +25% meteor speed, thermal meteor tint, 7x combo cap).
  - Sector 4 (`void`): Sovereign Cyber Void (Extreme Risk, +60% credits, +40% keys, +30% meteor speed, +30% density, 10x combo cap).
- [x] **Wormhole Portal Mechanics & 4 Distinct Geometric Silhouettes (`Scenes/wormhole.tscn`, `Scenes/wormhole.gd`)**:
  - Spawns dynamically every 6,000 points in Endless Mode; drifts downward at 85 px/s giving the player complete agency to enter or dodge.
  - Teleports player to a randomly selected *different* sector upon entry.
  - 4 completely distinct silhouettes:
    1. Debris Singularity: Cold violet event horizon with 5 orbiting micro-debris asteroid rocks.
    2. Cygnus Spiral: Electric aqua double-armed rotating spiral nebula wisps.
    3. Solar Gate: Pulsating fiery prominence solar loops with 12 radiating heat spikes.
    4. Cyber Matrix: Nested counter-rotating hexagonal wireframes and magenta glitch hypercube lattice.
  - Tactical HUD beacon chip displaying destination sector code, name, hazard level, and credit bonus.
- [x] **Hyperspace Warp Jump Sequence (`Scenes/space_background.gd`, `Scenes/space_background.tscn`)**:
  - 3-phase cinematic warp jump: 14.0x relativistic star & wind acceleration (0.5s), whiteout warp flash and background/nebula crossfade (0.7s), and deceleration with EMP screen clearing (0.6s).
- [x] **HUD Telemetry Pod & Warp Announcement Banner (`Scenes/ui.gd`, `Scenes/ui.tscn`, `story_hud.gd`, `story_hud.tscn`)**:
  - Top-right sector telemetry pod displaying active sector code and risk/reward multipliers.
  - Slide-in cinematic warp announcement banner displaying sector name, threat rating, and credit modifiers.
  - Story mode chapters aligned with their respective sector biomes (Ch 1: Debris, Ch 2: Cygnus, Ch 3: Corona, Ch 4/5: Void).

### 35. Pillar 4: Complete Multiplayer System (LAN + Online) & Mode 4: Keep the Flag
- [x] **Dual Network Architecture**:
  - **Local LAN Squadron (`Global/lan_discovery.gd`)**: Auto-scans Wi-Fi / Hotspot on UDP port 8910 every 1.0s (BombSquad/Mini Militia style) without typing IP addresses. Real-time subnet radar table with 1-click Join.
  - **Online 6-Character Room Code (`Global/multiplayer_manager.gd`)**: Generates and decodes 6-character sector codes (e.g. `WARP7X`, `N0R29U`) with direct IP fallback for cross-network play.
- [x] **Tactical Staging Lobby (`Scenes/Multiplayer/lobby_room.tscn`, `Scenes/Multiplayer/lobby_room.gd`)**:
  - 3v3 Squadron Grid: Red Wing (Max 3) vs Blue Wing (Max 3) + Reserve Spectators.
  - Live starfighter previews with equipped paint schemes, host crown indicator, and ready toggles.
  - Interactive top bar room badge with 1-click clipboard copy (`[ 📋 COPY ]` -> `"COPIED! ✓"`).
  - Host Settings Overrides: Mode selector (Keep the Flag highlighted default), Sector selector, Flag Hold Time (presets 10s-90s + custom LineEdit input), Respawn Delay (presets 2s-10s + custom LineEdit input), and Friendly Fire toggle.
- [x] **Mode 4: Keep the Flag (BombSquad Inspired) Mechanics**:
  - Central Quantum Flag entity (`Scenes/Multiplayer/flag_beacon.tscn`, `Scenes/Multiplayer/flag_beacon.gd`) with 220px damage radius / ceasefire perimeter ring.
  - Ships outside ring appear semi-transparent and grayed out (`modulate = Color(0.65, 0.72, 0.82, 0.5)`) and cannot deal/take damage.
  - Crossing into ring restores full color (`Color(1.0, 1.0, 1.0, 1.0)`) and combat vulnerability.
  - Scooping the flag permanently breaks ceasefire across the entire arena for all pilots.
  - Carrier thruster drag penalty of -15% (`effective_speed = base_speed * 0.85`), trailing energy tether, and overhead rotating carrier halo.
  - Manual flag drop on `Shift` key (`drop_flag` action) with 1.5s immunity window; involuntary drop on death or high-speed ramming.
  - Real-time team hold countdowns, victory debrief modal, and tactical emote comms.
- [x] **Main Menu UI Overhaul (Mockup Matched)**:
  - Settings gear icon with hover rotation animation.
  - Centered floating `ShipPreview` with smooth vertical sine tween.
  - Bottom capsule pill bar (`[ 🛒 STORE ]`, `[ ⌃ ENDLESS MODE ]` / `[ STORY MODE ]` / `[ MULTIPLAYER SQUAD ]`, `[ PLAY ▶ ]`).
- [x] **100% Continuous Hull Integrity & Hangar Armor Dampening Overclocking**:
  - Continuous 100.0% hull integrity; Hangar Hull subsystem upgrades reduce impact damage from 30% base down to 10% at Tier 5.
  - Overhead HUD percentage readout, floating damage popups, and dynamic color transitions (Cyan -> Amber -> Critical Red pulse).

---

## 📂 Currently Active / Working Files

| File | Purpose |
| :--- | :--- |
| [Scenes/Sectors/sector_data.gd](file:///d:/Ansh/Git_Repos/SpaceShooter/Space-shooter/Scenes/Sectors/sector_data.gd) | Master sector biome database with risk/reward multipliers and visual palettes |
| [Scenes/wormhole.tscn](file:///d:/Ansh/Git_Repos/SpaceShooter/Space-shooter/Scenes/wormhole.tscn) | Thematic wormhole portal entity with 4 distinct geometric designs and HUD beacon |
| [Scenes/wormhole.gd](file:///d:/Ansh/Git_Repos/SpaceShooter/Space-shooter/Scenes/wormhole.gd) | Procedural vector silhouettes, downward drift, collision detection, and warp signal |
| [Scenes/space_background.gd](file:///d:/Ansh/Git_Repos/SpaceShooter/Space-shooter/Scenes/space_background.gd) | Parallax starfield with 14x hyperspace speed-scale acceleration and sector crossfading |
| [Scenes/space_background.tscn](file:///d:/Ansh/Git_Repos/SpaceShooter/Space-shooter/Scenes/space_background.tscn) | Multi-layered parallax background with WarpFlash screen overlay |
| [Global/Global.gd](file:///d:/Ansh/Git_Repos/SpaceShooter/Space-shooter/Global/Global.gd) | Central state, sector tracking, signals, and dynamic multiplier getters |
| [Scenes/level.gd](file:///d:/Ansh/Git_Repos/SpaceShooter/Space-shooter/Scenes/level.gd) | Endless Mode with 6,000-point wormhole spawner, warp jump execution, and sector difficulty |
| [Scenes/Story/story_level.gd](file:///d:/Ansh/Git_Repos/SpaceShooter/Space-shooter/Scenes/Story/story_level.gd) | Story Mode campaign initializing chapter-specific sector biomes |
| [Scenes/ui.gd](file:///d:/Ansh/Git_Repos/SpaceShooter/Space-shooter/Scenes/ui.gd) | Arcade HUD with SectorPod telemetry and cinematic WarpBanner announcement |
| [Scenes/ui.tscn](file:///d:/Ansh/Git_Repos/SpaceShooter/Space-shooter/Scenes/ui.tscn) | HUD canvas layer containing SectorPod and WarpBanner nodes |
| [Scenes/Story/story_hud.gd](file:///d:/Ansh/Git_Repos/SpaceShooter/Space-shooter/Scenes/Story/story_hud.gd) | Story HUD with SectorPod telemetry display |
| [Scenes/Story/story_hud.tscn](file:///d:/Ansh/Git_Repos/SpaceShooter/Space-shooter/Scenes/Story/story_hud.tscn) | Story HUD canvas layer containing SectorPod node |
| [Scenes/coin.gd](file:///d:/Ansh/Git_Repos/SpaceShooter/Space-shooter/Scenes/coin.gd) | Star Credit collectible dynamically scaling drop values by sector multiplier |
| [Scenes/meteor.gd](file:///d:/Ansh/Git_Repos/SpaceShooter/Space-shooter/Scenes/meteor.gd) | Meteor hazards dynamically scaling speed, drop chance, and color tint by sector |
| [Scenes/revive_modal.gd](file:///d:/Ansh/Git_Repos/SpaceShooter/Space-shooter/Scenes/revive_modal.gd) | Emergency revive modal with strict re-entrance protection |
| [to do.md](file:///d:/Ansh/Git_Repos/SpaceShooter/Space-shooter/to%20do.md) | Master roadmap tracking all 5 expansion pillars |
| [MEMORY.md](file:///d:/Ansh/Git_Repos/SpaceShooter/Space-shooter/MEMORY.md) | Active development roadmap and milestone log |
| [CHANGES.md](file:///d:/Ansh/Git_Repos/SpaceShooter/Space-shooter/CHANGES.md) | Complete changelog of all project edits |
| [Scenes/hangar.tscn](file:///d:/Ansh/Git_Repos/SpaceShooter/Space-shooter/Scenes/hangar.tscn) | Starfighter Hangar showroom & per-ship modular upgrade matrix scene |
| [Scenes/hangar.gd](file:///d:/Ansh/Git_Repos/SpaceShooter/Space-shooter/Scenes/hangar.gd) | Hangar logic, carousel navigation, skin swapping, and subsystem purchases |
| [Global/Global.gd](file:///d:/Ansh/Git_Repos/SpaceShooter/Space-shooter/Global/Global.gd) | Central state, economy, per-ship upgrade levels, skin persistence, and effective stat calculations |
| [Scenes/main_menu.tscn](file:///d:/Ansh/Git_Repos/SpaceShooter/Space-shooter/Scenes/main_menu.tscn) | Main Menu featuring STARFIGHTER HANGAR entry and dynamic equipped ship preview |
| [Scenes/main_menu.gd](file:///d:/Ansh/Git_Repos/SpaceShooter/Space-shooter/Scenes/main_menu.gd) | Menu button controllers, amber hangar button styling, and hangar scene transition |
| [Scenes/player.gd](file:///d:/Ansh/Git_Repos/SpaceShooter/Space-shooter/Scenes/player.gd) | In-flight starfighter loading dynamic ship texture, speed, and fire rate |
| [Scenes/coin.gd](file:///d:/Ansh/Git_Repos/SpaceShooter/Space-shooter/Scenes/coin.gd) | Star Credit collectible with dynamic magnetic pull radius |
| [Scenes/level.gd](file:///d:/Ansh/Git_Repos/SpaceShooter/Space-shooter/Scenes/level.gd) | Endless Mode level integrating effective ship max health and revives |
| [Scenes/Story/story_level.gd](file:///d:/Ansh/Git_Repos/SpaceShooter/Space-shooter/Scenes/Story/story_level.gd) | Story Mode level integrating effective ship max health and revives |
| [Scenes/ui.gd](file:///d:/Ansh/Git_Repos/SpaceShooter/Space-shooter/Scenes/ui.gd) | Arcade HUD dynamically scaling health cells and percentages |
| [Scenes/Story/story_hud.gd](file:///d:/Ansh/Git_Repos/SpaceShooter/Space-shooter/Scenes/Story/story_hud.gd) | Story HUD dynamically scaling health cells and percentages |
| [to do.md](file:///d:/Ansh/Git_Repos/SpaceShooter/Space-shooter/to%20do.md) | Master roadmap and backlog tracking all 5 expansion pillars |
| [MEMORY.md](file:///d:/Ansh/Git_Repos/SpaceShooter/Space-shooter/MEMORY.md) | Active development roadmap and milestone log |
| [CHANGES.md](file:///d:/Ansh/Git_Repos/SpaceShooter/Space-shooter/CHANGES.md) | Complete changelog of all project edits |

### 22. Chaos Mode Rebranding & Dedicated Endless Runner Mode (4-Map Hub)
- [x] **Chaos Mode Rebranding**: Renamed survival mode from Endless Mode to Chaos Mode across `main_menu.tscn`, `main_menu.gd`, `control.gd`, `practice_mode.tscn`, and `story_ending.tscn`. Updated `Global.gd` with automated backward-compatibility mapping `"endless"` to `"chaos"`.
- [x] **Endless Runner Mode Selection**: Added dedicated 5th mode card to `ModeSelectionPopup` in `main_menu.tscn` and expanded container bounds.
- [x] **4-Map Tactical Hub (`RunnerMapSelectModal`)**: Created interactive modal in `main_menu.tscn` supporting 4 distinct environments:
  - Map 01: Orbital Debris Field (Classic zero-G drift, 0.50x sub-light hazard velocity).
  - Map 02: Cygnus Radiant Trench (2.5D deep space matrix foundation, 0.50x speed).
  - Map 03: Solar Corona Hazard (Thermal solar flare, 0.55x speed).
  - Map 04: Sovereign Cyber Void (Singularity overdrive, uncapped full asteroid speed).
- [x] **Runner Level & Flow (`Scenes/Endless/runner_level.*`, `runner_map_data.gd`)**: Built dedicated runner level architecture reading map parameters and isolating high scores per map in `user://save_data.cfg`. Game over screen dynamically routes restarts to the active mode.

---

## 🚀 Potential Future Enhancements (Phase 4 & Beyond)
- [x] **Boss Encounter**: Completed as the Sovereign Leviathan in Chapter 5!
- [x] **Shield Visual Effect**: Animated pulsating energy ring and shatter particles around the player when shield is active!
- [ ] **Achievement System**: Unlockable skins or badges for reaching combo milestones or survival times.

---

## 🛠️ Verification Command Reference

Validate codebase without opening the graphical editor:
```powershell
& "C:\Godot\Godot (latest)\Godot_v4.7.2-stable_win64_console.exe" --headless --quit
```
