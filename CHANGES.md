# Project Change Log & History

> [!IMPORTANT]
> ## AI ASSISTANT INSTRUCTION (MANDATORY DIRECTIVE)
> Whenever ANY AI assistant makes changes to this codebase (scripts, scenes, settings, assets, or configs):
> 1. You **MUST** immediately append a new dated section to this file documenting the changes.
> 2. Specify the exact files modified/created/deleted, the reason for the change, and the technical implementation details.
> 3. Also update `MEMORY.md` if the state of completed/pending tasks or active files has changed.
> 4. **Never** omit updating this file after completing a code change.

## [2026-09-24] - Comprehensive Project Audit & Bugfix Pass
- **Files**:
  - `Scenes/Endless/runner_level.gd`
  - `Scenes/Story/dialogue_box.gd`
  - `Scenes/ghost_ship.gd`
  - `Scenes/ghost_ship.tscn`
  - `Scenes/level.gd`
  - `Scenes/ui.gd`
  - `Scenes/Story/story_hud.gd`
  - `Scenes/Story/ch1_cutscene.gd`
- **Details**:
  - **Duplicate `add_child` Spawn Bug in `runner_level.gd`**:
    - Identified error: `Can't add child 'Meteor' to 'Meteors', already has a parent 'Meteors'` logged on every single meteor spawn in Endless Runner mode.
    - Cause: `_on_meteor_timer_timeout` called `$Meteors.add_child(meteor)` twice on lines 193 and 199.
    - Solution: Removed duplicate `add_child` call and streamlined meteor speed calculation.
  - **Input Leak & Skip Button Bug in `dialogue_box.gd`**:
    - Identified bug: Clicking the "Skip All" button was intercepted by `_input(event)` before the button pressed event fired, causing text fast-forwarding or line advancing instead of skipping.
    - In addition, dialogue advancement inputs were not calling `get_viewport().set_input_as_handled()`, leaking Spacebar / mouse clicks to ship actions.
    - Solution: Added check in `_input(event)` to ignore clicks located on `skip_all_btn`, and called `set_input_as_handled()` on handled advancement events.
  - **Undefined Input Actions in `ghost_ship.gd`**:
    - Identified error: `Input.is_action_pressed` was called with undefined action strings (`move_up`, `move_down`, `move_left`, `move_right`) that did not exist in `project.godot` `InputMap`.
    - Solution: Cleaned up input checking to use standard Godot mapped actions (`Up`, `Down`, `Left`, `Right`, `ui_*`).
  - **Divide-by-Zero Safeguards & Signal Hardening in `level.gd`**:
    - Added defensive minimum bounds to `Global.get_sector_spawn_multiplier()` when setting `$MeteorTimer.wait_time`.
    - Added duplicate connection check before connecting meteor `collision` signal.
  - **Upgraded Ship Hull Percentage Calculation in `ui.gd` and `story_hud.gd`**:
    - Identified bug: `hull_pct_label` and `style_health_fill` color thresholds were comparing raw health values or assuming 100.0 max health, causing upgraded ships (e.g. 130 or 150 HP) to display `150%` or incorrect warning colors.
    - Solution: Refactored to calculate true `hp_pct = (current_health / max_hp) * 100.0` where `max_hp` is queried dynamically from `Global.get_effective_max_health()`.
    - Added `maxf(1.0, float(max_hp))` zero-division protection to `story_hud.gd` boss bar percentage calculation.
  - **Dialogue Reset in `ch1_cutscene.gd`**:
    - Properly called `finish_dialogue()` on `dialogue_box` when the rogue comet impacts the player ship, cleanly resetting typewriter typing timers, audio players, and queue states.
  - **Ghost Ship UID Cleanup**:
    - Cleaned up broken/stale UID reference in `Scenes/ghost_ship.tscn`.
  - **Runtime Validation**:
    - Executed live headless simulation on all 53 production scenes across 10-20 frames each with 0 crashes.
    - Ran full static AST cross-checker and regression test suite with 100% pass rate.

## [2026-09-24] - Bugfix: Nonexistent Function 'trigger_massive_bomb' on Explosion CanvasLayer
- **Files**:
  - `Scenes/Endless/runner_level.gd`
  - `Scenes/explosion.gd`
  - `Explosion.gd`
  - `scratch/test_points_3_and_4.gd`
- **Details**:
  - **'trigger_massive_bomb' Resolution**:
    - Identified error: `Invalid call. Nonexistent function 'trigger_massive_bomb' in base 'CanvasLayer (explosion.gd)'` when triggering bombs in runner mode.
    - Cause: `_on_player_bomb_used` called `explosion.trigger_massive_bomb()`, but `explosion.tscn` detonate automatically inside `_ready()` without this method.
    - Fix: Updated `runner_level.gd` `_on_player_bomb_used` to follow standard bomb sequence (spawning at player screen position, triggering post-processing EMP shockwave, and clearing screen).
    - Added fallback implementation `func trigger_massive_bomb() -> void` to both `Scenes/explosion.gd` and `Explosion.gd` to safeguard any other potential callers.
    - Added direct call assertion in `scratch/test_points_3_and_4.gd` testing `_on_player_bomb_used()` and `trigger_massive_bomb()`.

## [2026-09-24] - Bugfix: 'revive_accepted' Signal Mismatch on ReviveModal
- **Files**:
  - `Scenes/revive_modal.gd`
  - `Scenes/Endless/runner_level.gd`
  - `scratch/test_points_3_and_4.gd`
- **Details**:
  - **'revive_accepted' Signal Fix**:
    - Identified error: `SCRIPT ERROR: Invalid access to property or key 'revive_accepted' on a base object of type 'CanvasLayer (revive_modal.gd)'` occurring in `_prompt_revive` during fatal collision.
    - Cause: `revive_modal.gd` defined `signal revive_confirmed`, whereas `runner_level.gd` attempted to connect to `active_revive_modal.revive_accepted`.
    - Fix: Added `signal revive_accepted` alias to `Scenes/revive_modal.gd` and emitted it alongside `revive_confirmed.emit()`.
    - Updated `runner_level.gd` `_prompt_revive()` to safely check `has_signal` for both `revive_confirmed` and `revive_accepted`.
    - Added direct call assertion in `scratch/test_points_3_and_4.gd` testing `_prompt_revive()`, verified 100% pass in headless Godot 4.7.2.

## [2026-09-24] - Bugfix: 'can_prompt_revive' Global Method & Explosion 'global_position' CanvasLayer Compatibility
- **Files**:
  - `Global/Global.gd`
  - `Scenes/Endless/runner_level.gd`
  - `Scenes/explosion.gd`
  - `Explosion.gd`
  - `scratch/test_points_3_and_4.gd`
- **Details**:
  - **'can_prompt_revive' Method**:
    - Resolved `Nonexistent function 'can_prompt_revive' in base 'Node (Global.gd)'` when taking fatal damage in runner mode.
    - Added `can_prompt_revive() -> bool` helper in `Global.gd` forwarding to `can_revive()`, and updated `runner_level.gd` to use `Global.can_revive()`.
  - **CanvasLayer Explosion 'global_position' Assignment**:
    - Resolved `Invalid assignment of property or key 'global_position' with value of type 'Vector2' on a base object of type 'CanvasLayer (explosion.gd)'` when using bombs in runner mode.
    - Changed `runner_level.gd` bomb usage to set `explosion.explosion_position = Vector2(640, 360)`.
    - Added a getter/setter property for `global_position` directly in `Scenes/explosion.gd` and `Explosion.gd` so any script assigning or reading `global_position` on CanvasLayer explosions works without crashing.

## [2026-09-24] - Bugfix: Laser Hit Effect 'is_grazed' Error & Removed Blue Frost Overlay
- **Files**:
  - `Scenes/Endless/runner_level.gd`
  - `Scenes/Endless/frost_vignette.gdshader` [DELETED]
  - `scratch/test_points_3_and_4.gd`
- **Details**:
  - **'is_grazed' Crash Fix**:
    - In `runner_level.gd`, `_process` iterated through `$Meteors.get_children()` for near-miss grazing. When laser hit spark effects (`laser_hit_effect.gd`) were spawned inside `$Meteors`, attempting to read `m.is_grazed` crashed the engine.
    - Updated the grazing loop to check `if not ("is_grazed" in m) or m.is_grazed or not ("can_collide" in m) or not m.can_collide: continue`, safely skipping non-meteor child nodes.
    - Added automated regression test in `scratch/test_points_3_and_4.gd` to guarantee non-meteor entities in `$Meteors` never cause crashes.
  - **Removed Blue Background Frost Overlay**:
    - Completely removed `frost_vignette.gdshader` and `FrostVignetteLayer`, restoring the natural space background without any unwanted blue haze or border fog.

## [2026-09-24] - Full Drift Enhancement Suite for Map 1 (Orbital Debris Field)
- **Files**:
  - `Scenes/Endless/frost_vignette.gdshader` [NEW]
  - `Scenes/Endless/drift_hud.tscn` [NEW] & `Scenes/Endless/drift_hud.gd` [NEW]
  - `Scenes/player.gd`
  - `Scenes/meteor.gd`
  - `Scenes/Endless/runner_level.gd`
  - `scratch/test_points_3_and_4.gd`
- **Details**:
  - **Drift Score Combo & Multiplier**:
    - Dynamically detects sideways sliding ($|\text{angle}(\vec{v}, \text{heading})| \ge 28^\circ$ at speeds $> 160\text{px/s}$).
    - Drives dynamic score multiplier from $\times 1.0$ up to $\times 5.0$, continuously awarding drift style score.
  - **Close-Shave Asteroid Grazing**:
    - Detecting proximity within $55\text{px} - 125\text{px}$ without collision tags the meteor as grazed and awards `CLOSE SHAVE! +250` (scaled by drift multiplier) with camera shake and audio chime.
  - **Wingtip RCS Thrusters & Dual Skid Ribbon Trails**:
    - Port and starboard cold-gas RCS jets fire pressurized cyan gas puffs when counter-steering against drift.
    - Dual `Line2D` ribbon trails emit from wingtips, generating luminous tire marks in space during powerslides.
  - **Orbital Frost Vignette**:
    - Fullscreen canvas shader (`frost_vignette.gdshader`) renders procedural crystalline dendrite frost along screen borders with subtle shimmer.
  - **Retro-Thruster Space Handbrake**:
    - Pressing/holding `Space` or `Shift` fires twin forward reverse-thruster bursts from ship nose/shoulders, braking velocity to a dead stop in $< 0.2\text{s}$ with thruster hiss SFX.
  - **Frozen Magnetic Bumper Asteroids**:
    - $\sim 28\%$ of Map 1 asteroids spawn as crystalline electric cyan Bumper Asteroids with a rotating magnetic pulse aura.
    - Collisions trigger elastic pinball ricochet (`apply_bumper_impulse`) launching the player away with $1.65\times$ speed, zero damage, screen trauma, and `BUMPER +100!`.

## [2026-09-24] - Slippery Movement Exclusively Restricted to Map 1 (Endless Runner)
- **Files**:
  - `Scenes/player.gd`
  - `Scenes/Endless/runner_level.gd`
  - `scratch/test_points_3_and_4.gd`
- **Details**:
  - **Map 1 Exclusive Inertial Drift**:
    - Updated `Scenes/player.gd` `_ready()` and `runner_level.gd` so `is_slippery` physics strictly activates **only** when `Global.is_runner_mode and Global.selected_runner_map == 1`.
    - Maps 2 (Cygnus), 3 (Corona), and 4 (Cyber Void) as well as Chaos Mode and Story Mode remain on crisp, instant-response arcade controls (`velocity = speed * direction`).
  - **Momentum Reset on Control Swap**:
    - Updated `set_slippery(enabled)` to zero out residual velocity when disabling slippery drift, preventing any residual zero-G inertia from carrying over.
  - **Removed Foreground Bottom Rocks from 2.5D Mode**:
    - Cleaned up `runner_level.gd` to remove foreground bottom rocks (`foreground_debris`) to maintain an unobstructed view of the deep black void.
  - **Verification**:
    - Expanded `scratch/test_points_3_and_4.gd` test suite to assert that Map 1 enables `is_slippery == true` while Maps 2, 3, and 4 maintain `is_slippery == false`. Verified 100% pass in headless Godot 4.7.2.

## [2026-09-24] - Enhanced Ultra-Slippery Spacecraft Drift Physics
- **Files**:
  - `Scenes/player.gd`
- **Details**:
  - **Force-Additive Thruster Propulsion**:
    - Replaced the stiff `velocity.lerp(target_vel)` model with true vector force-additive thruster mechanics (`velocity += direction * (speed * thrust_accel_mult) * delta`).
    - Thruster force builds momentum along the input heading without instantaneously killing perpendicular drift, enabling sweeping, graceful drift arcs.
  - **Ultra-Low Zero-G Friction Coasting**:
    - Reduced coasting friction from `1.6` down to `0.55`.
    - Letting go of controls now produces an extensive, graceful glide sliding ~400+ pixels across the screen on silky space ice.
  - **Soft Boundary Deflection / Bounce**:
    - Replaced dead stops against screen borders with an elastic ricochet deflection (`-velocity * 0.35`), eliminating sticky wall drag and preserving kinetic momentum.
  - **Deep Lateral Drift Banking**:
    - Increased banking tilt to `0.32` radians (~18 degrees) tracking the full velocity drift vector, keeping the starfighter deeply banked into turns throughout long slides.

## [2026-09-23] - Map 2 2.5D Unified Overhaul (No Borders, Solo Flight) & Engine Crash Fixes
- **Files**:
  - `Scenes/Endless/asteroid_25d.gdshader` [NEW]
  - `Scenes/Endless/volumetric_light_rays.gdshader` [NEW]
  - `Scenes/Endless/space_depth_25d.gd` [NEW] & `Scenes/Endless/space_depth_25d.tscn` [NEW]
  - `Scenes/Endless/runner_level.gd`
  - `Global/Global.gd`
  - `Scenes/post_processing_overlay.gd`
- **Details**:
  - **Crash Fixes**:
    - Resolved `Nonexistent function 'get_equipped_ship_data' in base 'Node (Global.gd)'` by switching `runner_level.gd` damage calculation to standard `Global.get_effective_meteor_damage()`, and adding a robust `get_equipped_ship_data()` helper to `Global.gd`.
    - Added `trigger_damage_flash` compatibility alias in `post_processing_overlay.gd` forwarding to `trigger_hit_flash`.
  - **Map 2 Solo Flight (Removed 2nd Ship)**:
    - Removed companion drone entirely. The player flies solo across the full arena.
  - **Unified 2.5D Space Environment (No Borders or Divided Realms)**:
    - Completely removed the diagonal highway ribbon polygon and corridor clamping that split the screen into two halves.
    - Added `space_depth_25d.*` providing full-screen volumetric light rays (`volumetric_light_rays.gdshader`), parallax stardust streams at 3 velocities, and responsive movement parallax.
  - **Faux-3D Directional Lighting & Z-Emergence for Asteroids**:
    - Created `asteroid_25d.gdshader` with spherical/faceted 3D normal mapping, Blinn-Phong specular glints, Cygnus pulsar directional light, and cyan rim glow.
    - Asteroids emerge from deep space ($Z$-depth): spawn at $0.30\times$ scale with atmospheric haze and smoothly scale to $1.0\times$ as they hurtle into the player's combat plane.
  - **Pseudo-3D Player Rolling & Foreshortening**:
    - The player ship rolls with smooth horizontal foreshortening (`scale.x = 1.0 - abs(bank) * 0.16`) and dynamic pitch scaling, casting an altitude shadow onto the deep space plane.

## [2026-09-23] - Points 2, 3, & 4: 2.5D Cosmic Highway Runner, Slippery Drift Physics & Story Matrix Glitches
- **Files**:
  - `Scenes/Endless/blur_dof.gdshader` [NEW]
  - `Scenes/Endless/highway_ribbon.gd` [NEW] & `Scenes/Endless/highway_ribbon.tscn` [NEW]
  - `Scenes/Endless/foreground_debris.gd` [NEW] & `Scenes/Endless/foreground_debris.tscn` [NEW]
  - `Scenes/Endless/companion_drone.gd` [NEW] & `Scenes/Endless/companion_drone.tscn` [NEW]
  - `Scenes/Endless/energy_anomaly.gd` [NEW] & `Scenes/Endless/energy_anomaly.tscn` [NEW]
  - `Scenes/Story/glitched_meteor.gdshader` [NEW]
  - `Scenes/Story/hologram_projection.gdshader` [NEW]
  - `Scenes/Story/delayed_craft_projection.gd` [NEW] & `Scenes/Story/delayed_craft_projection.tscn` [NEW]
  - `Scenes/player.gd`
  - `Scenes/meteor.gd`
  - `Scenes/Endless/runner_level.gd`
  - `Scenes/Story/story_level.gd`
- **Details**:
  - **Point 2 (2.5D Cosmic Highway Runner - Map 2 Alignment with User Reference Image)**:
    - Implemented tilted cosmic highway corridor (`highway_ribbon.*`) spanning diagonally at ~-8 degrees across the screen with glowing borders and highway dust particles.
    - Integrated orange companion escort drone (`companion_drone.*`) in formation beside the player, firing synchronized plasma bolts and tilting with flight maneuvers.
    - Added directional drop shadows (`Vector2(-16, 26)`) on player ship, escort drone, asteroids, and anomalies cast onto the highway ribbon.
    - Created out-of-focus bokeh foreground debris (`foreground_debris.*` and `blur_dof.gdshader`) with camera sway.
    - Added rotating cyan energy anomaly cores (`energy_anomaly.*`) drifting along the highway corridor awarding +150 score on collection.
    - Clamped player movement inside the tilted corridor and oriented laser bolts along the highway heading.
  - **Point 3 (Slippery Spacecraft Movement & Slowed Asteroids in 3 of 4 Maps)**:
    - Added realistic zero-G thruster momentum and inertia drift to `player.gd`: smooth acceleration when holding controls and low-friction sliding when coasting.
    - Added dynamic banking rotation tracking velocity drift vector (`velocity.x / speed`).
    - Handled screen edge clamping by zeroing out colliding velocity components to eliminate sticky wall drag.
    - Calibrated asteroid speeds in `runner_map_data.gd` & `runner_level.gd` so 3 of 4 maps have slowed asteroids:
      - Map 1 (Orbital Debris Field): 0.50x sub-light speed (Slowed).
      - Map 2 (Cygnus Radiant Trench): 0.50x speed (Slowed).
      - Map 3 (Solar Corona Hazard): 0.55x speed (Slowed).
      - Map 4 (Sovereign Cyber Void): 1.25x speed (Singularity Overdrive).
  - **Point 4 (Story Mode Matrix Glitch Systems)**:
    - **Damage Glitch Burst & Audio**: Enhanced `_on_meteor_collision` in `story_level.gd` to trigger heavy screen chromatic slice glitching (`glitch_overlay.flash_glitch(0.88, 0.38)`), digital audio static buzz SFX, and player sprite chromatic phosphor surge.
    - **Glitched Meteoroids**: Created `glitched_meteor.gdshader` with horizontal slice displacement, RGB chromatic aberration, and matrix scanlines. In Story Mode, meteoroids jitter periodically and explode into phosphor green data voxel fragments.
    - **Delayed Player Craft Projection ("Glitch in the Matrix")**: Created `delayed_craft_projection.*` with `hologram_projection.gdshader`. Buffers player transform states with an ~11-frame (~0.18s) historical lag, trailing the player with holographic scanlines and ghost thrusters. Visually desyncs and jitters violently whenever the player takes damage.

## [2026-09-23] - Point 1: Chaos Mode Rebranding & Dedicated Endless Runner with 4-Map Hub
- **Files**:
  - `Global/Global.gd`
  - `Scenes/main_menu.tscn`
  - `Scenes/main_menu.gd`
  - `Scenes/control.gd`
  - `Scenes/practice_mode.tscn`
  - `Scenes/Story/story_ending.tscn`
  - `Scenes/Endless/runner_map_data.gd` [NEW]
  - `Scenes/Endless/runner_level.gd` [NEW]
  - `Scenes/Endless/runner_level.tscn` [NEW]
- **Details**:
  - **Chaos Mode Rebranding**:
    - Renamed survival mode from Endless Mode to **Chaos Mode** across main menu bottom pill bar, mode cards, graduation modal in Practice mode, and Story Mode unlock celebration.
    - Updated `Global.gd` to store and load `"chaos"` mode with automated migration mapping legacy `"endless"` save data to `"chaos"`.
  - **Dedicated Endless Runner Mode**:
    - Implemented a 5th card in `ModeSelectionPopup` for **ENDLESS RUNNER** and expanded popup bounds to cleanly accommodate 5 mode options.
    - Created **`RunnerMapSelectModal`** in `main_menu.tscn` featuring 4 distinct environmental deployment maps:
      - **Map 01: Orbital Debris Field** (Classic zero-G drift, 0.50x sub-light hazard velocity).
      - **Map 02: Cygnus Radiant Trench** (2.5D deep space matrix foundation, 0.50x speed).
      - **Map 03: Solar Corona Hazard** (Thermal solar flare, 0.55x speed).
      - **Map 04: Sovereign Cyber Void** (Singularity overdrive, uncapped full asteroid speed).
    - Built interactive map card selection with dynamic environmental badges, telemetry indicators, personal best scores per map, and a `LAUNCH RUNNER ▶` action button.
  - **Runner Game Scene & Loop (`Scenes/Endless/runner_level.*`)**:
    - Built dedicated `runner_level.tscn` scene and `runner_level.gd` controller that reads `Global.selected_runner_map` and configures the environment, asteroid speed, and spawn intervals.
  - **Game Over & High Score Isolation (`control.gd`)**:
    - Added independent high-score tracking per runner map in `user://save_data.cfg` (`[RunnerScoreData]`).
    - Game Over screen dynamically displays whether the run was in Chaos Mode or an Endless Runner map and automatically restarts the appropriate mode on spacebar press.

## [2026-09-22] - Local LAN Squadron Discovery & Direct Connect Fix + Complete UI Overhaul (Mockup Alignment)
- **Files**:
  - `.gitignore`
  - `Global/lan_discovery.gd`
  - `Global/multiplayer_manager.gd`
  - `Scenes/Multiplayer/multiplayer_menu.tscn`
  - `Scenes/Multiplayer/multiplayer_menu.gd`
  - `Scenes/Multiplayer/lobby_room.tscn`
  - `Scenes/Multiplayer/lobby_room.gd`
  - `Graphics/UI/mode_keep_the_flag.png` [NEW]
  - `Graphics/UI/mode_team_battle.png` [NEW]
  - `Graphics/UI/mode_deathmatch.png` [NEW]
  - `Graphics/UI/mode_coop_swarm.png` [NEW]
- **Details**:
  - **Local LAN Discovery & Direct IP Connection Fixes**:
    - Identified that Godot's `IP.get_local_addresses()` picked internal WSL/vEthernet adapter `172.29.224.1` on Windows rather than the physical Wi-Fi adapter `172.16.252.94`, causing host beacons and manual IP connections to time out.
    - Implemented smart interface ranking in `MultiplayerManager.get_local_lan_ip()` prioritizing Wi-Fi (100) and Hotspot (85) over virtual adapters.
    - Upgraded `LANDiscovery` to multi-subnet directed broadcasting (subnets + `255.255.255.255` + loopback) ensuring packets reach the physical Wi-Fi network.
    - Adopted BombSquad / Mini-Militia discovery standard: clients use `udp_peer.get_packet_ip()` as the true host address and can trigger manual member refresh (`LANDiscovery.refresh()`).
    - Added input sanitization to `join_game()` (trimming whitespace, stripping URI schemes, auto-appending port 8911).
  - **Multiplayer Menu UI Overhaul (`multiplayer_menu.tscn`)**:
    - Realigned strictly with attached design Image 1:
      - Left Card: `LOCAL LAN SQUADRON` with `HOST` pill button, `CONNECT` section with member Refresh button `⟳`, dark room list box with empty state `"NO HOST TO SHOW, REFRESH TO FIND"`, and embedded manual connect input + `CONNECT` button.
      - Right Card: `ONLINE MULTIPLAYER` with lock icon, upcoming feature label, disabled fields, and coming soon badge.
  - **Tactical Staging Dock (Lobby) UI Overhaul (`lobby_room.tscn`)**:
    - Realigned strictly with attached design Image 2 and Image 3:
      - Top bar with `< LEAVE SQUADRON`, center yellow badge `LOCAL LAN SQUADRON`, and right cyan `PILOT: [CALLSIGN] [SHIP]`.
      - Left column with Red Wing (3 slots with glowing red occupied berth), Blue Wing (3 slots), Reserve Spectators, and clickable `ADDRESS: [HOST_IP]:8911` badge.
      - Right column with `TACTICAL ENGAGEMENT SETTINGS`: mode carousel (`<` / `>`) with 4 graphical mode preview cards, sector selector (`<` `SECTOR 4` `>`), collapsible `ADVANCE SETTING ⌵` dropdown (gameplay time, respawn delay, friendly fire checkbox).
      - Mode detail modal overlay matching Image 2 with large preview image, close button `✖`, flag hold target time presets (10S-90S), and warp respawn presets (2S-10S).
  - Added `scratch/` to `.gitignore`.

## [2026-09-17] - Fix Debugger Errors & Warnings + Full UI Font Readability Overhaul
- **Files**:
  - `Global/Global.gd`
  - `Global/multiplayer_manager.gd`
  - `Scenes/space_background.gd`
  - `Scenes/hangar.gd`
  - `Scenes/main_menu.gd`
  - `Scenes/main_menu.tscn`
  - `Scenes/pause_menu.gd`
  - `Scenes/Story/story_ending.gd`
  - `Scenes/Multiplayer/multiplayer_menu.gd`
  - `Scenes/Multiplayer/lobby_room.gd`
  - `Scenes/Multiplayer/arena_level.gd`
  - `scratch/test_font_readability.gd` [NEW]
  - `scratch/test_font_readability.tscn` [NEW]
- **Details**:
  - **Fixed Runtime Scene Null Error**: Resolved `Parameter 'data.tree' is null` and `Cannot call method 'change_scene_to_file' on a null value` in `multiplayer_menu.gd:200` by removing duplicate `connection_succeeded.emit()` in `host_game()` and guarding scene changes via deferred call `get_tree().call_deferred("change_scene_to_file", path)`.
  - **Fixed Integer Division Warnings**: Replaced integer division with bitwise shifts and floor floats in room code IP translation.
  - **Fixed Unused Parameter & Variable Warnings**: Prefixed/removed unused `duration`, `assigned_team`, `is_unlocked`, `is_equipped`, and `eff_hp`.
  - **Font Readability Overhaul**:
    - Replaced unreadable `Starjedi.ttf` with crisp, legible `kenney_future.ttf` across all UI, inside rooms (`lobby_room.tscn`), game arenas (`arena_level.tscn`), hangar showroom, and menus.
    - Updated `Global.gd` default and fallback font from `starwars` to `kenney`.
    - Added comprehensive automated test `scratch/test_font_readability.tscn` verifying 100% clean typography with 0 errors and 0 warnings.

## [2026-09-17] - Pillar 4: Complete Multiplayer System (LAN + Online) & Mode 4 (Keep the Flag), UI Overhaul & 100% Hull Overclocking
- **Files**:
  - `Global/Global.gd`
  - `Global/lan_discovery.gd` [NEW]
  - `Global/multiplayer_manager.gd` [NEW]
  - `Graphics/UI/quantum_flag.svg` [NEW]
  - `Scenes/main_menu.tscn`
  - `Scenes/main_menu.gd`
  - `Scenes/hangar.tscn`
  - `Scenes/hangar.gd`
  - `Scenes/level.gd`
  - `Scenes/ui.tscn`
  - `Scenes/ui.gd`
  - `Scenes/Story/story_level.gd`
  - `Scenes/Story/story_hud.gd`
  - `Scenes/Multiplayer/multiplayer_menu.tscn` [NEW]
  - `Scenes/Multiplayer/multiplayer_menu.gd` [NEW]
  - `Scenes/Multiplayer/lobby_room.tscn` [NEW]
  - `Scenes/Multiplayer/lobby_room.gd` [NEW]
  - `Scenes/Multiplayer/multiplayer_player.tscn` [NEW]
  - `Scenes/Multiplayer/multiplayer_player.gd` [NEW]
  - `Scenes/Multiplayer/flag_beacon.tscn` [NEW]
  - `Scenes/Multiplayer/flag_beacon.gd` [NEW]
  - `Scenes/Multiplayer/multiplayer_laser.tscn` [NEW]
  - `Scenes/Multiplayer/multiplayer_laser.gd` [NEW]
  - `Scenes/Multiplayer/arena_level.tscn` [NEW]
  - `Scenes/Multiplayer/arena_level.gd` [NEW]
  - `project.godot`
  - `scratch/test_ui_and_damage_overclock.gd` [NEW]
  - `scratch/test_multiplayer_core.gd` [NEW]
  - `scratch/test_full_multiplayer_suite.gd` [NEW]
- **Features & Enhancements**:
  - **Pillar 4: Complete Multiplayer System**:
    - **Dual Network Selection**: Local LAN Squadron (UDP 8910 auto-discovery subnet radar without typing IP addresses, BombSquad/Mini Militia style) OR Online 6-character room codes (e.g. `WARP7X`).
    - **Tactical Staging Lobby (3v3 Grid)**: Up to 6 active players (Red Wing vs Blue Wing) + spectators; live starfighter preview with equipped skins; host overrides for mode, sector, friendly fire; custom integer LineEdit inputs and fast preset template buttons for Flag Hold Time (10s-90s) and Respawn Delay (2s-10s).
    - **Mode 4: Keep the Flag (BombSquad Inspired)**:
      - Central Quantum Flag with 220px damage radius / ceasefire perimeter ring.
      - Ships outside radius appear semi-transparent / grayed out (`modulate = Color(0.65, 0.72, 0.82, 0.5)`) and cannot deal/receive damage.
      - Crossing into the ring restores full color (`Color(1, 1, 1, 1)`) and vulnerability.
      - Scooping the flag permanently terminates ceasefire across the arena for all ships.
      - Carrier thruster drag penalty of -15% (`effective_speed = base_speed * 0.85`).
      - Manual flag drop mapped to `Shift` key (`drop_flag` action) with 1.5s immunity window; involuntary drop on ship death/ram.
      - Real-time team hold countdowns, victory debrief modal, and tactical emote comms.
  - **Main Menu UI Overhaul (Mockup Matched)**:
    - Settings gear icon with hover rotation animation.
    - Centered `ShipPreview` with floating sine tween.
    - Bottom pill action bar (`[ 🛒 STORE ]`, `[ ⌃ ENDLESS MODE ]` / `[ STORY MODE ]` / `[ MULTIPLAYER SQUAD ]`, `[ PLAY ▶ ]`).
  - **100% Continuous Hull & Hangar Armor Dampening Overclocking**:
    - Converted integer hits to continuous 100.0% hull integrity.
    - Hangar Hull subsystem upgrades actively reduce damage taken from 30% base down to 10% at Tier 5.
    - HUD shows live percentage readout and dynamic color transitions (Cyan -> Amber -> Critical Red pulse).

## [2026-09-17] - Pillar 3: Dynamic Sector & Map Biome System & Emergency Revive Bug Fix
- **Files**:
  - `Scenes/revive_modal.gd`
  - `Scenes/Sectors/sector_data.gd` [NEW]
  - `Scenes/wormhole.tscn` [NEW]
  - `Scenes/wormhole.gd` [NEW]
  - `Scenes/space_background.tscn`
  - `Scenes/space_background.gd`
  - `Global/Global.gd`
  - `Scenes/level.gd`
  - `Scenes/Story/story_level.gd`
  - `Scenes/ui.tscn`
  - `Scenes/ui.gd`
  - `Scenes/Story/story_hud.tscn`
  - `Scenes/Story/story_hud.gd`
  - `Scenes/coin.gd`
  - `Scenes/meteor.gd`
  - `to do.md`
  - `MEMORY.md`
  - `CHANGES.md`
- **Features & Enhancements**:
  - **Bug Fix: Emergency Revive Countdown Re-Entrance Protection**:
    - Resolved the critical bug where a secondary meteor collision during the 5.0s emergency revive slow-motion window restarted the countdown timer.
    - Added `if is_active: return` guard to `Scenes/revive_modal.gd`.
    - Added `is_revive_pending = true` and immediate `player.is_invulnerable = true` upon fatal damage in both `level.gd` and `story_level.gd`, preventing subsequent collisions during bullet-time from triggering damage logic.
  - **Sector Specifications & High-Risk High-Reward Architecture (`Scenes/Sectors/sector_data.gd`)**:
    - **Sector 1 (Orbital Debris Field / `debris`)**: Baseline 1.0x credits, 1.0x meteor speed, 5x combo cap — safe recovery haven.
    - **Sector 2 (Cygnus Radiant Nebula / `cygnus`)**: Moderate risk, +25% credits, +15% powerups, +15% meteor speed, 6x combo cap.
    - **Sector 3 (Solar Corona Hazard / `corona`)**: High risk, +35% credits, +20% keys, +25% meteor speed, thermal meteor color tint, 7x combo cap.
    - **Sector 4 (Sovereign Cyber Void / `void`)**: Extreme risk, +60% credits, +40% keys, +30% meteor speed, +30% spawn density, double combo cap (up to 10x!).
  - **Wormhole Portal Mechanics & 4 Distinct Geometric Silhouettes (`Scenes/wormhole.tscn`, `Scenes/wormhole.gd`)**:
    - Periodically spawns every **6,000 points** in Endless Mode, drifting downward at 85 px/s to give players complete agency to enter or navigate around it.
    - Randomly transfers player to a different sector.
    - **Meteor Collision Immunity**: Configured `collision_layer = 16` and added explicit exclusion guards in `meteor.gd` so descending meteors and laser projectiles cannot destroy wormholes off-screen.
    - **Wormhole Spawn Alert & Audio Cue**: Added high-pitch spatial warp audio pulse (`sfx_shieldUp.ogg`) and a prominent HUD warning banner (`show_wormhole_detected_alert`) when a portal materializes, guiding the player to the vortex.
    - 4 distinct geometric designs:
      1. Debris Singularity: Cold violet event horizon with 5 orbiting micro-debris asteroid rocks.
      2. Cygnus Spiral: Electric aqua double-armed rotating spiral nebula wisps.
      3. Solar Gate: Pulsating fiery prominence solar loops with 12 radiating heat spikes.
      4. Cyber Matrix: Nested counter-rotating hexagonal wireframes and magenta hypercube lattice.
    - Tactical HUD beacon displaying sector code, name, and risk/reward breakdown.
  - **Hyperspace Warp Jump Sequence (`Scenes/space_background.gd`, `Scenes/space_background.tscn`)**:
    - 3-phase cinematic jump: 14.0x relativistic star & wind acceleration (0.5s), whiteout warp flash and background/nebula crossfade (0.7s), and deceleration with EMP screen clearing (0.6s).
  - **HUD Telemetry Pod & Warp Announcement Banner (`Scenes/ui.gd`, `Scenes/ui.tscn`, `story_hud.gd`, `story_hud.tscn`)**:
    - Top-right glassmorphic sector telemetry badge displaying active sector name and risk/reward breakdown.
    - Slide-in cinematic warp announcement banner displaying sector name, threat rating, and credit modifiers upon entering wormholes.
    - Story mode chapters aligned with their respective sector biomes (Ch 1: Debris, Ch 2: Cygnus, Ch 3: Corona, Ch 4/5: Void).

## [2026-09-16] - Pillar 2: Starfighter Hangar Showroom, Per-Ship Hardware Upgrades & Skin Swapping
- **Files**:
  - `Global/Global.gd`
  - `Scenes/hangar.tscn` [NEW]
  - `Scenes/hangar.gd` [NEW]
  - `Scenes/main_menu.tscn`
  - `Scenes/main_menu.gd`
  - `Scenes/player.gd`
  - `Scenes/coin.gd`
  - `Scenes/level.gd`
  - `Scenes/Story/story_level.gd`
  - `Scenes/ui.gd`
  - `Scenes/Story/story_hud.gd`
  - `to do.md`
  - `MEMORY.md`
  - `CHANGES.md`
- **Features & Enhancements**:
  - **4 Unique Playable Starfighter Specifications (`Global.gd`)**:
    - `vanguard` (Vanguard Mk-I): Balanced fighter (3 HP, 500 spd, 0.25s fire delay, 175px magnet). Free starter.
    - `phantom` (Phantom Striker): Agile interceptor (2 HP, 620 spd, 0.18s fire delay, 190px magnet). Cost: 1,200 Credits.
    - `titan` (Titan Dreadnought): Heavy battlecruiser (4 HP, 420 spd, 0.32s fire delay, 220px magnet). Cost: 2,500 Credits.
    - `sovereign` (Sovereign Interceptor): Alien matrix craft (3 HP, 540 spd, 0.22s fire delay, 250px magnet). Cost: 4,000 Credits + 5 Keys.
  - **Independent Per-Ship Subsystem Hardware Progression**:
    - Each starfighter maintains its own isolated upgrade levels across 4 subsystems: `hull`, `cannons`, `thrusters`, and `magnet`.
    - Upgrading Hull or Cannons on Vanguard does not alter stats on Phantom or Titan.
    - 5 Tiers per subsystem: Tier 1 (Default), Tier 2 (150 Credits), Tier 3 (350 Credits), Tier 4 (750 Credits), Tier 5 (1,500 Credits - MAX).
    - Calculated effective stat formulas: Speed (+35 px/s per tier), Fire rate (-8% cycle delay per tier down to 0.08s), Hull (+1 HP per 2 tiers), Magnet (+45 px radius per tier).
  - **Fleet Paint Scheme Customization (Skin Swapping)**:
    - 4 distinct paint schemes per vessel (Red, Blue, Green, Orange / Yellow).
    - Instant live showroom swapping with border glow feedback and persistent profile saving in `user://save_data.cfg`.
  - **Tactical Aerospace Hangar Showroom (`Scenes/hangar.tscn`, `Scenes/hangar.gd`)**:
    - High-tech showroom featuring 2D floating turntable ship preview with smooth sine-wave hover animation.
    - Top bar displaying live credits and keys balances with scale-bounce feedback.
    - Left panel vessel card: `< PREV` / `NEXT >` carousel, ship class badge, lore description, interactive skin swatches, 4 real-time stat progress bars, and Commission/Deploy action button.
    - Right panel modular retrofit matrix: 4 dedicated subsystem cards with 5-pip visual gauges (`[■][■][■][□][□]`), real-time delta previews (`Current ➔ Next`), and audio-reactive purchase buttons.
  - **Main Menu Integration (`Scenes/main_menu.tscn`, `Scenes/main_menu.gd`)**:
    - Added dedicated `STARFIGHTER HANGAR` button directly below `ENDLESS SIMULATION` with warm amber/gold military styling (`#F3B24D`).
    - Main menu title screen preview dynamically loads and displays player's currently customized ship and skin.
  - **In-Flight Gameplay Synchronization**:
    - `Scenes/player.gd` dynamically applies equipped ship texture, speed, and fire rate in `_ready()`.
    - `Scenes/coin.gd` dynamically initializes `magnet_radius` from `Global.get_effective_magnet_radius()`.
    - `Scenes/level.gd` and `Scenes/Story/story_level.gd` scale player health with `Global.get_effective_max_health()`.
    - `Scenes/ui.gd` and `Scenes/Story/story_hud.gd` dynamically spawn and adjust armor cells for 2 to 6 HP ships.

## [2026-09-16] - Pillar 1: In-Game Economy (Star Credits) & Subway Surfers-Style Quantum Key Revive System
- **Files**:
  - `Global/Global.gd`
  - `Scenes/coin.tscn` [NEW]
  - `Scenes/coin.gd` [NEW]
  - `Scenes/revive_modal.tscn` [NEW]
  - `Scenes/revive_modal.gd` [NEW]
  - `Scenes/meteor.gd`
  - `Scenes/enemy.gd`
  - `Scenes/player.gd`
  - `Scenes/level.gd`
  - `Scenes/Story/story_level.gd`
  - `Scenes/ui.tscn`
  - `Scenes/ui.gd`
  - `Scenes/Story/story_hud.tscn`
  - `Scenes/Story/story_hud.gd`
  - `Scenes/control.tscn`
  - `Scenes/control.gd`
  - `CHANGES.md`
  - `MEMORY.md`
- **Features & Enhancements**:
  - **In-Game Economy Engine & Persistence (`Global.gd`)**:
    - Introduced dual-currency economy: **Star Credits** (droppable gold energy cores) and **Quantum Keys** (revive cores).
    - Initialized new player profiles with a Starter Veteran Gift of **500 Star Credits + 3 Quantum Keys**.
    - Added helper methods `add_credits()`, `spend_credits()`, `add_keys()`, `spend_keys()`, and `reset_run_economy()`.
    - Saves and loads economy balances cleanly to `user://save_data.cfg` under the `[Economy]` section.
  - **Collectible Coin Entity & Proximity Magnetic Pull (`Scenes/coin.tscn`, `Scenes/coin.gd`)**:
    - Created Area2D pickup with gold star texture (`star_gold.png`) and quantum bolt texture (`powerupYellow_bolt.png`).
    - Implemented physics pop velocity upon spawn followed by gentle downward drift.
    - **Proximity Magnetic Attraction**: When within 175px of the player ship, coins smoothly accelerate towards the starfighter (`move_toward` up to 520px/s) for ultra-satisfying vacuum collection.
    - Added high-tech audio chime on collection (`sfx_zap.ogg` pitched high) and smooth scale burst fade-out.
  - **Meteor & Enemy Drop Logic (`Scenes/meteor.gd`, `Scenes/enemy.gd`)**:
    - Meteors roll 65% drop chance for 1–3 Star Credits and a 2% rare roll for Quantum Keys.
    - Enemy scout starfighters drop 2–5 Star Credits and 5% chance for Quantum Keys.
  - **Subway Surfers-Style Emergency Revive Flow (`Scenes/revive_modal.tscn`, `Scenes/revive_modal.gd`)**:
    - Taking fatal damage intercepts immediate death, entering bullet-time time dilation (`Engine.time_scale = 0.15`).
    - Displays emergency HUD modal with a real-time 5-second countdown timer, warning vignette, and pitched heartbeat audio pulse (`sfx_twoTone.ogg`).
    - **Cost Escalation**: 1st revive = 1 Key, 2nd revive = 2 Keys, 3rd revive = 4 Keys (capped at 3 revives per run).
    - Reviving spends keys, triggers an EMP screen-clearing shockwave (`sfx_shieldDown.ogg` bass boom), restores hull to 100%, and grants the starfighter a 3.5-second invulnerability shield with pulsating energy ring.
    - Pressing `SPACE` revives; pressing `ESC` or timing out aborts safely to the standard Game Over debrief.
  - **HUD Top-Bar Economy Chips (`Scenes/ui.tscn`, `Scenes/Story/story_hud.tscn`)**:
    - Added a sleek obsidian `EconomyPod` in the top-right corner of both Endless Simulation and Story Campaign HUDs.
    - Displays real-time counts for Star Credits and Quantum Keys with animated scale-bounce feedback whenever items are collected.
  - **Post-Run Debrief Earnings Tally (`Scenes/control.gd`, `Scenes/control.tscn`)**:
    - Game Over screen now tallies `SALVAGED CREDITS: +XX` earned during the flight and displays updated total bank reserves.

## [2026-09-11] - Tactical Mission Dossier, 2-Step Story Reset Confirmation, Red Exit Glow & Typography Polish
- **Files**:
  - `Global/Global.gd`
  - `Scenes/Story/story_data.gd`
  - `Scenes/main_menu.tscn`
  - `Scenes/main_menu.gd`
  - `CHANGES.md`
  - `MEMORY.md`
- **Features & Enhancements**:
  - **Tactical Mission Dossier Visual Hierarchy Overhaul**:
    - Replaced the previous flat text block in `StoryModal` with a high-tech modular combat briefing dossier:
      - **Dossier Header**: Displays clean uppercase chapter tag (`CHAPTER 01 // 05`) above prominent mission title (`OPERATION: GROUNDHOG ORBIT`).
      - **Telemetry Grid Chips**: Three glass-morphic data chips displaying `SECTOR` (e.g. `GRID 01-A // LOW EARTH ORBIT`), `THREAT` (e.g. `CLASS-1 KINETIC METEOR BARRAGE`), and `GOAL` (e.g. `600 PTS`).
      - **Directive Card**: Inset card with a cyan `#4DD4F3` left accent bar presenting the Primary Mission Directive.
      - **Tactical Intel & Arsenal Card**: Inset card with an amber `#FFB72B` left accent bar presenting combat intelligence, recommended weapon subroutines, and hazard advisories.
    - Removed cluttered and redundant status tag lines (`"STATUS: REPLAY AVAILABLE..."` / `"STATUS: ACTIVE COMBAT VECTOR..."`) and bracketed epoch telemetry (`"[ EPOCH XXX // ... ]"`) per user direction.
  - **Emoji & Symbol Strip Down**:
    - Stripped all decorative symbols and emojis (`✦`, `◈`, `⚙`, `★`, `≡`, `✕`, `⚡`, `◀`, `▶`, `🔒`) from main menu buttons and modals.
    - Button labels now use crisp, minimalist military aerospace typography: `STORY CAMPAIGN`, `ENDLESS SIMULATION`, `SYSTEM SETTINGS`, `RECORD ARCHIVES`, `MISSION INTEL`, `EXIT GAME`, `LAUNCH MISSION`, `RESET STORY`, `BACK`.
  - **Exit Game Button Red Hover Glow**:
    - Implemented a dedicated high-visibility red alert hover state for `QuitBtn`:
      - Border: `#FF2E40` red.
      - Glow: Crimson shadow (`Color(1.0, 0.18, 0.25, 0.45)`, `shadow_size = 9`).
      - Inset background: Deep wine obsidian `Color(0.16, 0.04, 0.07, 0.96)`.
      - Text hover color: Bright White with `#FF2E40` pressed feedback.
  - **Two-Step Story Reset Safety Confirmation**:
    - Solved the instant accidental campaign progress wipe risk when clicking `RESET STORY`.
    - Clicking `RESET STORY` now prompts `CONFIRM RESET?` in warning red, illuminates a helper label, and starts a 3.5-second countdown timer.
    - Clicking a second time within 3.5 seconds safely erases campaign progress and resets to Chapter 01.
    - If the user moves away, switches chapters, closes the modal, or lets 3.5 seconds elapse without confirming, the prompt automatically cancels safely.
  - **Kenney Future Font Removal (Glyph Distortion Fix)**:
    - Removed `Kenney Future` from the selectable font dictionary in `Global.gd` and `main_menu.gd` because its rounded font geometry rendered the letter 'V' identically to 'U' (e.g. `COLE UANCE`, `ADUANCE`, `SOUEREIGN`).
    - Added automatic fallback in `Global.load_settings()` to seamlessly migrate existing user configurations away from `kenney` to `agency`.
  - **Story Data Enrichment**:
    - Added structured metadata (`sector`, `threat`, and `intel`) across all 5 chapters in `story_data.gd` providing tactical advice regarding powerups, enemy classes, and mothership weakpoints.

## [2026-09-11] - 10-Font Typography Engine, Dynamic Theme Color Selector & Obsidian Glass Button Redesign
- **Files**:
  - `Graphics/Fonts/` [NEW]:
    - `agency_fb.ttf` + `.import` (Agency FB - Aerospace Tactical Starfighter HUD)
    - `bahnschrift.ttf` + `.import` (Bahnschrift - Modern DIN Aerospace Geometric)
    - `consolas.ttf` + `.import` (Consolas - Cybernetic A.R.I.A. Terminal Code)
    - `century_gothic.ttf` + `.import` (Century Gothic - Deep-Space Minimalist)
    - `impact.ttf` + `.import` (Impact - Heavy Combat Shmup Arcade)
    - `inter.ttf` + `.import` (Inter - Clean Contemporary UI)
    - `trebuchet_ms.ttf` + `.import` (Trebuchet MS - Humanist Military Comms)
    - `kenney_future.ttf` + `.import` (Kenney Future - Retro 80s Polygon Vector)
    - `garamond.ttf` + `.import` (Garamond - Literary & Existential Space Drama)
    - `times_new_roman.ttf` + `.import` (Times New Roman - Classified Military Dossier)
  - `Global/Global.gd`
  - `Scenes/main_menu.tscn`
  - `Scenes/main_menu.gd`
  - `Scenes/pause_menu.gd`
- **Features & Enhancements**:
  - **Obsidian Glass Button Design & Primary Mode Accents**:
    - Primary Game Modes feature distinct, refined signature borders with subtle glowing drop shadows:
      - **Story Campaign (`StoryBtn`)**: Signature border `#4DD4F3` (crisp cyan) with a soft outer glow (`shadow_color = Color(0.302, 0.831, 0.953, 0.28)`, `shadow_size = 5`), expanding to an intense cyan highlight on hover.
      - **Endless Simulation (`PlayBtn`)**: Signature border `#5EAE78` (refined emerald) with a soft outer glow (`shadow_color = Color(0.369, 0.682, 0.471, 0.28)`, `shadow_size = 5`), expanding on hover.
    - Utility & Navigation buttons (`⚙ SYSTEM SETTINGS`, `★ RECORD ARCHIVES`, `≡ MISSION INTEL`, `✕ EXIT GAME`) share a clean, unified obsidian glass base (`Color(0.04, 0.07, 0.13, 0.88)` with subtle `Color(0.18, 0.26, 0.4, 0.45)` border), dynamically illuminating with the user's chosen Theme Accent color on hover.
    - Standardized button dimensions (`340x48px`) across all menu items.
    - Removed mobile emojis (`🏆`, `📖`) and replaced with tactical aerospace symbols: `✦ STORY CAMPAIGN`, `◈ ENDLESS SIMULATION`, `⚙ SYSTEM SETTINGS`, `★ RECORD ARCHIVES`, `≡ MISSION INTEL`, `✕ EXIT GAME`.
  - **Global 10-Font Typography Engine**:
    - Added bundled portable font assets inside `res://Graphics/Fonts/` with generated `.import` configurations, ensuring cross-platform export compatibility without requiring local OS font installations.
    - Explicitly includes **Garamond** and **Times New Roman** alongside 8 aerospace and sci-fi typefaces.
    - Extended `Global.gd` with `FONTS` dictionary containing IDs, display names, and theme vibes.
    - Implemented `Global.set_global_font(font_id)` which updates `ThemeDB.fallback_font`, traverses active scene nodes via `apply_font_to_tree()`, and emits `font_changed(font, id)`.
    - Hooked `get_tree().node_added` to dynamically inject the active font into newly spawned nodes, dialogue boxes, and HUD overlays.
    - Added live font selector in `SettingsModal` complete with descriptive vibe subtitles and live preview sentence.
    - Persistent font preference saved to `user://save_data.cfg` under `[Settings] font_id`.
  - **Dynamic Theme Accent Color Customizer**:
    - Extended `Global.gd` with 6 curated sci-fi accent themes:
      - `Cyber Cyan` (`#00E5FF`) - Default Aerospace HUD
      - `Solar Amber` (`#FFB300`) - Hazard & Stellar Flare
      - `Matrix Emerald` (`#00E676`) - Bio-Scanner & Subsystems
      - `Singularity Violet` (`#D500F9`) - Warp Anomaly Matrix
      - `Crimson Hazard` (`#FF1744`) - Red Alert Combat Protocol
      - `Titanium Ice` (`#E0F7FA`) - Monochrome Minimalist Terminal
    - Added live Theme Selector OptionButton and color swatch in `SettingsModal`.
    - Implemented `Global.set_theme_color(color_id)` and `theme_color_changed(color, id)` signal.
    - Saved persistently to `user://save_data.cfg` under `[Settings] theme_color_id`.
    - Main Menu and Pause Menu buttons and panel borders automatically re-tint their hover outlines and pressed states when the accent theme changes.

## [2026-09-11] - Fullscreen Display Stretch Mode Resolution & HUD UID Collision Fix
- **Files**:
  - `project.godot`
  - `Scenes/main_menu.gd`
  - `Scenes/ui.tscn`
  - `Scenes/Story/story_hud.tscn`
- **Fixes & Enhancements**:
  - **Fullscreen Display Stretch Mode (`project.godot`)**:
    - Added `window/stretch/mode="canvas_items"` and `window/stretch/aspect="keep"` under the `[display]` configuration.
    - **Resolution Issue Resolved**: When fullscreening or resizing to 1080p, 1440p, or 4K, the game no longer leaves 2D backgrounds in a small 1280x720 box with an empty grey void on the right and bottom.
    - Preserves the 16:9 aspect ratio across any monitor, eliminating out-of-bounds meteor spawning and stretched HUD elements.
  - **Main Menu Ship Alignment (`Scenes/main_menu.gd`)**:
    - Dynamically centered `ShipPreview` on `get_viewport_rect().size.x * 0.5` on ready, ensuring the floating starfighter stays locked directly beneath the title regardless of aspect ratio or window resizing.
  - **Player Life Icon UID Collision Fix (`Scenes/ui.tscn`, `Scenes/Story/story_hud.tscn`)**:
    - Corrected the `playerLife1_red.png` UID attribute from `uid://bliwfy3cec50w` (which collided with `cole_portrait.jpg`) to `uid://cvdlr12rha0sb`.
    - Fixes the bug where three squished micro-portraits of Cole Vance appeared in the health pod instead of spaceship life icons.

## [2026-09-10] - Main Menu Space Ambient BGM, HUD Viewport Optimization & Healthbar UI Overhaul
- **Files**:
  - `Audio/space_ambient_theme.wav` [NEW]
  - `Audio/space_ambient_theme.wav.import` [NEW]
  - `Scenes/main_menu.tscn`, `Scenes/main_menu.gd`
  - `Scenes/pause_menu.tscn`, `Scenes/pause_menu.gd`
  - `Scenes/Story/story_hud.tscn`, `Scenes/Story/story_hud.gd`
  - `Scenes/ui.tscn`, `Scenes/ui.gd`
  - `Graphics/PNG/Powerups/rapid_icon.png`, `Graphics/PNG/Powerups/spread_icon.png`
  - `Scenes/player.gd`, `Scenes/Story/story_level.gd`, `Scenes/Story/ch1_cutscene.gd`
- **Features & Enhancements**:
  - **In-Game Pause Menu Button & Slider Signal Wiring (`Scenes/pause_menu.tscn`, `Scenes/pause_menu.gd`)**:
    - Fixed an issue where clicking Pause Menu buttons had no effect because the signal connections were missing in both the scene and code.
    - Wired `ResumeBtn.pressed` to `resume_game()`, `RestartBtn.pressed` to `restart_mission()`, and `MenuBtn.pressed` to `quit_to_menu()`.
    - Wired `VolumeSlider.value_changed` to `_on_volume_slider_value_changed()` and updated live volume percentage display.
    - Added hover SFX connections on all buttons and slider.
    - Added `mouse_filter = 2` (`MOUSE_FILTER_IGNORE`) on `Backdrop` (`ColorRect`) so mouse clicks pass unobstructed to all menu controls.
  - **Cinematic Sovereign Leviathan Boss Destruction Sequence (`Scenes/Story/boss_mothership.tscn`, `Scenes/Story/boss_mothership.gd`)**:
    - Replaced the brief 1.2s placeholder fadeout with an epic, multi-stage in-simulation destruction sequence:
      - **Stage 1 (Core Meltdown & Hull Jitter, 0.0s - 1.2s)**: Immediate ceasefire, collision disabled, and enemy minions/bullets wiped; dreadnought shudders with high-frequency micro-jitter while electric arc sparks pop across the armor with pitch-shifted zaps; thermal core swells with blinding HDR pulse (`Color(5.0, 0.8, 3.0)`).
      - **Stage 2 (Cascading Wing Detonations & Ruptures, 1.2s - 2.6s)**: Heavy explosive charges detonate along the wings; left and right wings shear off sequentially, tumbling and drifting away into deep space with rotation and burning trails; turret batteries explode with 0.35x slow-motion bullet-time punch.
      - **Stage 3 (Core Supernova & Full EMP Shockwave, 2.6s - 3.8s)**: Thermal core implodes and detonates in a blinding supernova whiteout; triggers expanding vector EMP shockwave refraction via `PostProcessingOverlay.trigger_emp_shockwave()`, sub-bass detonation boom (`BoomSound`), and 80-particle debris dispersion as the central hull shatters.
      - **Stage 4 (Digital Simulation Breakdown, 3.8s - 4.6s)**: Dreadnought wreckage dissolves into holographic green matrix code and digital glitch static before cleanly emitting `boss_defeated` to advance to the Chapter 5 epilogue.
  - **Main Menu Rhythmic Space BGM & Continuous Loop Protection (`Audio/space_ambient_theme.wav`, `main_menu.gd`, `level.gd`, `story_level.gd`)**:
    - Restored the 80 BPM rhythmic space downtempo theme (48.0s seamless loop, 44.1kHz stereo) featuring punchy 808-style kicks, crisp atmospheric rimshot on beats 2 & 4, 16th-note hi-hats, syncopated cyber-bassline, sidechained space pads, and celestial bell arpeggios.
    - **Fixed Main Menu Audio Playback**:
      - Removed the problematic `loop_end = -1` sample offset modification which was causing the engine to prematurely kill the audio stream upon entering the menu.
      - Fixed `Scenes/main_menu.gd` to cleanly set `volume_db = -12.0 dB`, connect `menu_music.finished` to `menu_music.play()`, and guarantee immediate playback on launch and scene return.
      - Added `finished.connect(music.play)` loop handlers to `Scenes/level.gd` and `Scenes/Story/story_level.gd` so gameplay and boss fight music never cuts out during extended sessions.
  - **Top Panel Streamlining & Screen Unblocking (`story_hud.tscn`, `story_hud.gd`)**:
    - Reduced the bulky 108px high top center panel down to an ultra-compact 34px slim header docked at `y = 4`, reclaiming over 74 pixels of vertical combat visibility.
    - Switched panel styling to glassmorphic translucent dark tint (`bg_color.a = 0.35`), ensuring meteors and enemy starfighters entering the top of the viewport are 100% visible immediately.
    - Relocated secondary telemetry (frequency / grav-flux) into the upper-right canopy reticle.
  - **High-Visibility Segmented Healthbar UI (`story_hud`, `ui`)**:
    - Replaced the 3 tiny, low-contrast spaceship sprites with 3 bold, high-visibility segmented sci-fi armor energy cells.
    - Full Health (3 HP): Radiant cyan-teal energy fill (`#00f5ff`) with `100% [OPTIMAL]`.
    - Damaged (2 HP): Warning amber-gold fill (`#ffb820`) with `66% [CAUTION]`.
    - Critical (1 HP): Rhythmic heartbeat pulsing crimson fill (`#ff2040`) with `33% [CRITICAL]`.
    - Depleted Cells: Dark charcoal wireframe cells with crimson hazard borders, making missing health instantly obvious.
    - Punchy white hit-flash and status pod micro-shake on taking damage.
  - **Unmistakable Shoot-Em-Up Powerup Icons (`rapid_icon.png`, `spread_icon.png`)**:
    - Replaced the abstract lightning "X" and crystal disc icons with dedicated arcade weapon graphics.
    - Rapid Fire: Twin forward-blasting crimson laser cannon bolts with fiery kinetic streaks and muzzle sparks.
    - Spread Fire: 3-way fanned neon-green laser bolts bursting outward from a central emitter.
  - **Player Cutscene & Dialogue Input Locking**:
    - Added `can_control` and `set_control_enabled(bool)` to `Scenes/player.gd`.
    - Completely locks player movement, laser fire, and bombs during pre-flight briefings, cutscenes, mid-event revelations, and outro dialogues, preventing unintended attacks while pressing Space or clicking to advance text.
  - **Narrative Progression: Powerup Spawning Restricted to Chapter 2+ (`Scenes/Story/story_level.gd`)**:
    - In accordance with the campaign narrative where Dr. Reyes and A.R.I.A. formally deploy and introduce the 5 experimental combat subroutines in Chapter 2 (Epoch 042), powerup drops are now disabled during Chapter 1.
    - Chapter 1 emphasizes the raw maiden flight surviving the dense falling meteor shower with standard starfighter weapons, making the tactical upgrade deployment in Chapter 2 impactful and story-accurate.

---

## [2026-09-10] - Visual Effects: Multi-Layered Rocket Booster & Exhaust Overhaul
- **Files**: `Graphics/PNG/Effects/exhaust_particle.png` [NEW], `Scenes/player.tscn`, `Scenes/player.gd`
- **Features**:
  - **Replaced Blocky Particles & Arrow Sprite**: Removed the old untextured `GPUParticles2D` clump and removed the rigid triangular `fire14.png` sprite (which produced an unnatural yellow/green arrow pointing separately under diagonal flight).
  - **Generated Radial Glow Particle Texture (`exhaust_particle.png`)**: Created a 64x64 smooth quadratic alpha radial glow sprite for silky-smooth particle blending.
  - **Multi-Layered Dynamic Rocket Booster Assembly (`BoosterContainer`)**:
    - **`NozzleGlow`**: Soft circular radial flame glow anchored directly inside the engine exhaust port, pulsing with engine power.
    - **`ThrusterPlume` (`CPUParticles2D`)**: 32 additively blended particles streaming downward at 280-540 px/s with a white-hot -> solar gold -> fiery orange -> dark crimson color ramp and tapering scale curve, naturally bending with velocity vector.
    - **`ThrusterSparks` (`CPUParticles2D`)**: 14 high-velocity micro-sparks (380-720 px/s) scattering through the flame plume.
  - **Kinematic Afterburner Dynamics (`player.gd`)**:
    - **Forward Thrust (`Up` / `W`)**: Afterburners surge into action, nozzle flares white-hot (`Color(3.0, 2.4, 1.4)`), particle speed scales to `2.2x`.
    - **Braking / Deceleration (`Down` / `S`)**: Low idle throttle, dimmed plume.
    - **Cruising**: Organic nozzle glow breathing pulse.
    - **Vector Banking**: Plume and sparks deflect dynamically opposite to lateral banking tilt.

---

## [2026-09-10] - Post-Processing Pipeline, Visual Effects Overhaul & Game Polish
- **Files**:
  - `Scenes/world_environment.tscn` [NEW]
  - `Scenes/post_processing.gdshader` [NEW]
  - `Scenes/post_processing_overlay.gd` [NEW]
  - `Scenes/post_processing_overlay.tscn` [NEW]
  - `Scenes/laser_hit_effect.gd` [NEW]
  - `Scenes/laser_hit_effect.tscn` [NEW]
  - `Scenes/pause_menu.gd` [NEW]
  - `Scenes/pause_menu.tscn` [NEW]
  - `Scenes/player.tscn`, `Scenes/player.gd`
  - `Scenes/level.tscn`, `Scenes/level.gd`
  - `Scenes/Story/story_level.tscn`, `Scenes/Story/story_level.gd`
  - `Scenes/Story/boss_mothership.gd`
  - `Scenes/meteor.gd`
  - `Scenes/enemy.gd`
  - `Scenes/control.tscn`
  - `Scenes/main_menu.tscn`
- **Features**:
  - **2D HDR WorldEnvironment Pipeline (`world_environment.tscn`)**:
    - Configured calibrated Godot 4 2D environment with Screen-blend HDR Glow/Bloom (`glow_enabled = true`, `glow_bloom = 0.2`, `glow_intensity = 0.85`, `glow_hdr_threshold = 1.0`).
    - Integrated across `level.tscn`, `story_level.tscn`, `main_menu.tscn`, and `control.tscn`.
    - Upgraded player lasers to radiant HDR colors (`Color(0.4, 1.8, 3.2)` blue, `Color(3.2, 0.45, 0.45)` rapid red, `Color(0.45, 3.2, 0.7)` spread green), causing energy projectiles to bloom intensely against deep space.
  - **Cinematic Fullscreen Post-Processing Shader (`post_processing.gdshader`, `post_processing_overlay.tscn`)**:
    - **Arcade Vignette & CRT Scanlines**: Soft darkening towards screen corners with subtle, non-intrusive scanlines for authentic CRT monitor aesthetics.
    - **Critical Hull Alarm (1 HP)**: Rhythmic crimson pulsing perimeter vignette when hull integrity drops to 1 HP, providing unmistakable emergency feedback.
    - **EMP Shockwave Refraction**: An expanding spherical lens distortion wave rippling across the screen upon Singularity EMP detonation.
    - **Damage Chromatic Kick**: Dynamic RGB channel displacement flash on taking damage.
  - **Dynamic Pulsating Energy Shield Overhaul (`player.tscn`, `player.gd`)**:
    - Replaced static shield sprite with a dual-ring rotating energy barrier (`shield3.png` outer + `shield1.png` inner counter-rotating).
    - Added breathing scale pulse and cyan HDR energy modulation (`Color(0.8, 1.8, 3.0, 0.8)`).
    - Implemented `deflect_shield()` for impact flare flashes.
    - Added `ShieldBreakParticles` (`CPUParticles2D`) emitting 22 cyan energy shards on shield destruction alongside audio pop.
  - **Laser Impact Spark FX (`laser_hit_effect.tscn`, `meteor.gd`, `enemy.gd`, `boss_mothership.gd`)**:
    - High-velocity directional micro-spark bursts spawning at the exact point of impact when player lasers hit meteors, enemy scouts, or the boss.
  - **Boss Thermal Core Visuals (`boss_mothership.gd`)**:
    - Scaled thermal core modulation in Phase 3 to radiant HDR red/orange heat (`Color(3.5, 0.4 + pulse * 1.8, 0.2)`).
  - **In-Game Pause Menu (`pause_menu.tscn`, `pause_menu.gd`)**:
    - Responsive pause overlay on `[ESC]` or `[P]` (`process_mode = PROCESS_MODE_ALWAYS`).
    - Provides Resume Flight, Restart Mission, Master Audio Volume Slider, and Abort to Main Menu with audio hover/click feedback.
  - **Audio Pitch & Spatial Stream Bug Fixes**:
    - Fixed 4.08x chipmunk pitch bug on `Music` in `level.tscn` (reset to normal 1.0 pitch).
    - Converted `Music` in `level.tscn` and `story_level.tscn` from `AudioStreamPlayer2D` to non-positional `AudioStreamPlayer`.
    - Converted `GameOver` audio in `control.tscn` to `AudioStreamPlayer` with balanced volume.
  - **Game Over Screen Visual Upgrade (`control.tscn`)**:
    - Replaced flat purple box with living animated `SpaceBackground`, `WorldEnvironment`, and `PostProcessingOverlay`.

---

## [2026-09-10] - Documentation: Publication-Grade PDF Pilot Manual (`README.pdf`)
- **Files**: `README.pdf`
- **Features**:
  - Compiled a high-fidelity, magazine-grade 4-page PDF pilot manual and mission dossier (`README.pdf`) tailored for Game Jam players, testers, and judges.
  - Formatted with a dark sci-fi aesthetic matching the game's CRT and cybernetic holographic UI themes:
    - **Page 1 (Cover Dossier)**: Classified orbital defense banner, high-resolution Echo-Zero interceptor starfighter render, telemetry specs, and official Game Jam submission badge.
    - **Page 2 (Deployment & Flight Controls)**: Step-by-step launch instructions for `Protocol.exe` and `Protocol.pck`, full keybindings and flight controls matrix, aerodynamic slipstreams documentation, and dynamic banking explanation.
    - **Page 3 (Subroutines & Cockpit HUD)**: High-resolution power-up subroutine grid (Void Shield, Nanotech Repair, Singularity EMP, Temporal Accelerator, Dimensional Scatter) with exact tactical effects and durations, alongside a full cockpit HUD breakdown (shield rings, biometrics, EMP stockpiles, Subway-Surfers style timers).
    - **Page 4 (Personnel Dossier & Flight Operations)**: High-resolution photographic personnel portraits (Cole, Reyes, ARIA, Maya), 5-chapter campaign overview with convergence mechanics, Endless Simulation survival guide, and Godot 4.7 engine credits.
  - Built with self-contained Base64-embedded assets and precise CSS print rules (`@page { size: A4 portrait }`, fixed 275mm page enclosures, strict page breaks) ensuring exact 4-page alignment with zero unwanted overflow.

---

## [2026-09-10] - Documentation: Player Guide & Export Release README.md / README.txt
- **Files**: `README.md`, `README.txt`
- **Features**:
  - Rewrote the project `README.md` into a comprehensive, player-focused guide tailored for the Game Jam build (`Protocol.exe`, `Protocol.pck`, `Protocol.console.exe`).
  - Created a clean, beautifully formatted plain text version (`README.txt`) using ASCII layout for players to read in standard text editors like Notepad alongside their exported build.
  - Added clear instructions on keeping `.exe` and `.pck` files in the same folder.
  - Documented full controls including aerodynamic banking tilt, wind slipstream acceleration, and dialogue skipping.
  - Detailed the 5-chapter Story Mode campaign ("Protocol: Echo-Zero"), the Endless Simulation mode, power-ups/subroutines table, and spoiler-free lore.
  - Provided instructions for judges/developers running the project from source in Godot 4.7.

- **Files**: `Scenes/Story/story_ending.tscn`, `Scenes/space_background.tscn`, `Scenes/space_background.gd`, `Scenes/player.tscn`, `Scenes/player.gd`, `Scenes/level.tscn`, `Scenes/Story/story_level.tscn`
- **Features**:
  - **Spaceship Vertical Alignment Fix (`Scenes/Story/story_ending.tscn`)**:
    - Removed the horizontal `-1.5708` (-90°) rotation offset from `HoloShip`, `SiloMissile/MissileSprite`, and `HypersonicMissile/MissileSprite` so the ship points vertically upward along the launch rail and trajectory.
    - Scaled and centered `NeuralCoreGlow` on the missile cockpit area (`scale = Vector2(0.22, 0.22)`, `position = Vector2(0, -6)`), cleanly highlighting the avionics node without engulfing the hull.
  - **Aerodynamic Wind Slipstreams Using `speed.png` (`Scenes/player.tscn`, `Scenes/player.gd`)**:
    - Attached dual wingtip slipstream particle systems (`WindLeft` and `WindRight`) using the wind streak texture `res://Graphics/PNG/Effects/speed.png` with a cyan-white to translucent blue gradient ramp.
    - Implemented dynamic movement feedback in `player.gd`:
      - **Forward Thrust (`Up`)**: Wind trails accelerate (`speed_scale = 2.2`), conveying high-velocity flight.
      - **Braking / Downward Movement (`Down`)**: Wind trails shorten and decelerate (`speed_scale = 0.6`).
      - **Lateral Banking (`Left` / `Right`)**: The ship banks smoothly up to ±0.2 rad (`PlayerImage.rotation`), and wind slipstreams dynamically deflect opposite to the movement vector.
  - **Immersive Parallax Space Background (`Scenes/space_background.tscn`, `Scenes/space_background.gd`)**:
    - Replaced the flat, static single-image background in `level.tscn` and `story_level.tscn` with a rich 5-tier living space environment:
      1. Seamless infinite vertically scrolling deep space backdrop (`darkPurple.png`).
      2. Distant micro-starfield with subtle twinkle.
      3. Midground bright starfield with diamond stars (`star1.png`).
      4. High-velocity cosmic wind streaks streaming down through deep space using `speed.png`.
      5. Soft, breathing cosmic nebula gas glow (`NebulaGlow`).
    - Dynamically accelerates scrolling and streak density when the player flies forward, and applies horizontal parallax drift when the player banks left or right.

---

## [2026-09-09] - Blockbuster Cinematic Overhaul: End Cutscene ("Protocol: Echo-Zero")

- **Files**: `Scenes/Story/story_ending.tscn`, `Scenes/Story/story_ending.gd`, `Scenes/Story/story_level.gd`, `Scenes/Story/glitch_overlay.gd`
- **Features**:
  - **Seamless Simulation Breakdown Handshake (`Scenes/Story/story_level.gd`)**:
    - Replaced the abrupt cut on final boss defeat with an intense 0.5s digital dissolution sequence: music volume/pitch drops, screen shakes with camera trauma, and matrix scanline glitches dissolve the player ship before scene transition.
    - Updated `Scenes/Story/glitch_overlay.gd` with a safe `trigger_heavy_glitch()` alias.
  - **Act 1: Neural Convergence & Digital Ascension**:
    - Added a high-tech terminal console with an automated upload progress bar, ascending green/cyan matrix data particles (`CPUParticles2D`), and a holographic wireframe player ship that pulses and dissolves as consciousness migrates.
  - **Act 2: Cheyenne Mountain Silo 04 Launch Rail**:
    - Created a complete physical launch silo environment: subterranean concrete blast walls, structural steel gantry towers with yellow/black hazard stripes, central launch rail, and the physical hypersonic kinetic missile on the rail.
    - Animated overhead silo blast doors sliding open to reveal the dark stormy night sky.
    - Added cryogenic LOX vent steam pipes billowing dense white vapor (`CPUParticles2D`), swinging red alert beacons, and pulsing cyan avionics node on the missile cockpit.
    - Retractable hydraulic clamps swing backward with mechanical clank sound on launch command.
    - Blinding solid rocket ignition blast with high-velocity launch flame plume, screen trauma shake, and missile roaring upward through the open blast doors.
  - **Act 3: Mach-20 Orbital Dogfight & Supernova Dreadnought Cataclysm**:
    - Rendered Earth's curved blue horizon with atmospheric haze at the bottom of the screen.
    - Multi-part Sovereign Leviathan dreadnought looming in low Earth orbit with pulsing red armor, dark-matter thrusters, charging central super-laser array, and hexagonal barrier dome.
    - High-G evasive maneuvers: Cole rolls and banks at Mach 20 to dodge burning orbital meteors.
    - Void Harmonic Shield: Cyan hexagonal barrier deflects the dreadnought's heavy laser beam into deep space with fractured spark arcs.
    - Singularity EMP burst: Overloads and shatters the dreadnought's protective energy dome into crystalline shards.
    - Bullet-time slow motion dive (`Engine.time_scale = 0.18`) with camera zoom into the exposed thermal core.
    - Tender 0.35s Maya memory flash vignette before final impact.
    - Supernova chain reaction: Staggered dreadnought wing shears, 140+ burning debris particles, dual expanding vector shockwaves (cyan ion ring + golden plasma compression ring), and sparkling golden stardust raining over Earth.
  - **Act 4: The Golden Dawn (Earth Surface)**:
    - Warm sunrise over Cheyenne Mountain silhouettes with peaceful golden shooting stars (the remnants of the alien fleet burning up harmlessly) falling across the morning sky.
    - Emotional dialogue closure between Dr. Sarah Reyes and Maya.
  - **Act 5: Memorial Credits & Dynamic Audio Scoring**:
    - Moving memorial tribute to Captain Cole Vance and Neural Model Echo-Zero, with buttons to launch Endless Simulation Mode or Main Menu.
    - Integrated background musical score using `chiphead64 - endgame.mp3` with dynamic volume ducking and cinematic swells.

---

## [2026-09-09] - Story Dialogue Simplification & Anti-Spoiler Lore Fix
- **Files**: `Scenes/Story/story_data.gd`
- **Features**:
  - **Accessible Layman Language**:
    - Simplified all narrative dialogues across Chapters 1 through 5 into punchy, natural, and emotionally gripping language while preserving core space terms (Mach 20, scramjet, kinetic strike, telemetry).
  - **Strict Anti-Spoiler Revelation Pacing**:
    - Completely removed any premature mentions of Silo 04, the real-world kinetic missile, and simulation training from Chapters 1 and 2.
    - In Chapters 1 and 2, Cole Vance genuinely believes he is a living human pilot flying a real prototype fighter, with Reyes brushing off his glitching reflexes as "neuro-link suit assist".
    - The true nature of the simulation and Cole's physical death is preserved as a shocking emotional twist in Chapter 3 ("THE FLATLINE REVELATION").

---

## [2026-09-09] - High-Resolution Powerup Icons & In-Game Visual Overhaul
- **Files**: `Graphics/PNG/Powerups/shield_icon.png`, `Graphics/PNG/Powerups/repair_icon.png`, `Graphics/PNG/Powerups/bomb_icon.png`, `Graphics/PNG/Powerups/rapid_icon.png`, `Graphics/PNG/Powerups/spread_icon.png`, `Scenes/powerup.*`, `Scenes/health_powerup.*`, `Scenes/bomb_powerup.*`, `Scenes/rapid_powerup.*`, `Scenes/spread_powerup.*`, `Scenes/ui.gd`, `Scenes/Story/story_hud.gd`, `Scenes/powerup_bar.tscn`, `Scenes/main_menu.tscn`
- **Features**:
  - Replaced all pixelated, blurry powerup textures with 256x256 transparent PNG icons.
  - Standardized all 5 collectible drops with gentle floating breathing pulses.
  - Updated HUD powerup cards and main menu intel with high-res assets and official names.

- **Files**: `Scenes/explosion.tscn`, `Scenes/explosion.gd`
- **Features**:
  - **Dynamic Dual-Stage Expanding Shockwave Rings**:
    - Implemented hardware-accelerated dynamic vector arc rendering via `ShockwaveNode` and CanvasItem `draw_arc()` in `_on_shockwave_draw()`.
    - **Primary Shockwave**: Sweeps outward from the player ship's coordinates up to 1000px radius in 0.65s (`TRANS_QUART`, `EASE_OUT`), rendering a brilliant electric-cyan core (`#A6F2FF`) with a thick outer aura glow (`#2699FF`).
    - **Secondary Shockwave**: Fires a delayed hot golden/amber compression ring up to 720px in 0.55s (`TRANS_CUBIC`), providing multi-spectral kinetic depth.
  - **Radiant Screen Flash**:
    - Replaced the dark, muddy gray screen fade with an intense white flash (`FlashRect`, modulated alpha 0.85) that crossfades within 80ms into an electric cyan ambient hue and smoothly dissolves out.
  - **3-Layer Specialized Particle Architecture**:
    - Replaced the generic particle emitter with 3 distinct emitter systems inside `ExplosionContainer` positioned dynamically at `explosion_position`:
      1. `Explosion` (Plasma Core): 65 particles radiating outward at 120–380 px/s with a white-to-golden-to-crimson gradient ramp.
      2. `EmpSparks` (Electric EMP Shrapnel): 85 high-velocity particles tearing outward at 280–750 px/s with electric blue, cyan, and violet spark trails.
      3. `CosmicSmoke` (Dissipating Void Clouds): 45 deep-violet cosmic smoke clouds billowing outward at 40–180 px/s with a 1.6s lingering lifetime.
  - **Deep Sonic Boom Audio Layering**:
    - Replaced the single sound effect with dual synchronized audio streams:
      - `AudioBoom` (`sfx_lose.ogg` tuned down to pitch 0.68–0.76 with +4.0 dB boost) for an earthquake-grade bass rumble.
      - `AudioZap` (`sfx_zap.ogg` tuned down to pitch 0.72–0.85 with +2.0 dB boost) for an electric EMP crackle punch.
  - **Maximum Camera Trauma Shake**:
    - Calls `get_tree().call_group("camera", "add_trauma", 0.95)`, delivering a heavy, satisfying screen rumble upon detonation.

---

## [2026-09-09] - Narrative Lore Overhaul, Emotional Climax & Boss UI Fix
- **Files**: `Graphics/PNG/Portraits/maya_portrait.jpg`, `Scenes/Story/story_data.gd`, `Scenes/Story/story_ending.tscn`, `Scenes/Story/story_ending.gd`, `Scenes/Story/story_hud.tscn`, `Scenes/Story/story_hud.gd`, `Scenes/Story/boss_mothership.gd`, `Scenes/Story/story_level.gd`, `Scenes/Story/ch1_cutscene.gd`
- **Features**:
  - **Comprehensive Lore Justification**:
    - Detailed the mechanical and mathematical necessity of the AI simulation: biological human pilots black out at 9Gs and require 200ms to react, whereas Mach-20 hypersonic flight through falling meteor fields and alien swarms requires microsecond precision. Standard machine algorithms froze in predictive paralysis.
    - Explained why only Captain Cole Vance was chosen: EDF Command tested 12 other elite ace pilots whose minds collapsed into catatonic psychosis after fewer than 30 simulated deaths; Cole was the only one whose mind refused to break across thousands of deaths because his fierce, stubborn love for his daughter Maya was an unbreakable emotional anchor.
    - Explained the real-world connection: Reaching 99.999% model convergence compiles the master hypersonic flight vector, exporting the neural model directly into the guidance core of the physical missile in Silo 04 to strike the Mothership's thermal exhaust.
  - **Emotional Story Ending & Narrative Closure**:
    - Generated and integrated a character portrait for **Maya Vance** (`Graphics/PNG/Portraits/maya_portrait.jpg`) matching the sci-fi graphic novel art style of Cole, Reyes, and Aria. Maya features Cole's blue eyes, aviator jacket, and wears her father's silver wings pendant on a chain.
    - Added speaker profile `MAYA` in `story_data.gd` with civilian shelter tag and youthful voice pitch.
    - Expanded Act 2 (Launch Comms): Cole connects from the missile guidance computer to his daughter Maya waiting in the Cheyenne shelter, exchanging a tearful, loving farewell before scramjet ignition.
    - Added Act 4 (Dawn Epilogue): A tranquil golden sunrise over Cheyenne Mountain showing Maya and Dr. Reyes watching a clear sky free of meteors, providing definitive narrative closure before the memorial credits.
  - **Boss Fight UI Overlap Fix**:
    - Repositioned `BossHealthContainer` to the very top (Y=16 to Y=74) with a tactical HP percentage readout.
    - Smoothly fades out `TopContainer` when the Sovereign Leviathan appears so there is zero double-stacked UI clutter.
    - Lowered the Sovereign Leviathan's hover altitude in `boss_mothership.gd` from Y=130 to Y=175, ensuring over 100px of clearance and 100% unobstructed visibility of the dreadnought's hull, cannons, and core.

---

## [2026-09-09] - Feature Upgrade: Angled Triple Spread Shot
- **Files**: `Scenes/player.gd`, `Scenes/laser.gd`, `Scenes/level.gd`, `Scenes/Story/story_level.gd`
- **Features**:
  - **Angled Triple Spread Trajectories**:
    - Updated green Spread Fire powerup (`DIMENSIONAL SCATTER`) so the 3 fired lasers fan outward rather than flying in parallel:
      - **Center Laser**: Fires straight up (`Vector2.UP`, 0° tilt).
      - **Left Wing Laser**: Fires angled slightly to the left (`Vector2.UP.rotated(-0.22)`, ~12.6° left tilt).
      - **Right Wing Laser**: Fires angled slightly to the right (`Vector2.UP.rotated(+0.22)`, ~12.6° right tilt).
  - **Dynamic Laser Rotation & Multi-Axis Trajectory**:
    - Upgraded `Scenes/laser.gd` to move dynamically along its `direction` vector (`position += direction * speed * delta`) and rotate its visual sprite and collision shape to match its trajectory (`rotation = direction.angle() + PI / 2.0`).
    - Expanded despawn boundary checks in `laser.gd` so angled lasers cleanly free when leaving any screen boundary (`Y < -100`, `Y > 820`, `X < -100`, `X > 1380`).
    - Updated `_on_player_laser` handlers in `level.gd` and `story_level.gd` to receive and apply `dir: Vector2`.

---

## [2026-09-08] - Feature Overhaul: Space Mystery Thematic Gameplay UI
- **Files**: `Scenes/Story/story_hud.tscn`, `Scenes/Story/story_hud.gd`, `Scenes/ui.tscn`, `Scenes/ui.gd`
- **Features**:
  - **Holographic Canopy Corner Reticles (`CanopyReticles`)**:
    - Added atmospheric corner cockpit brackets (`⌜ ⌝ ⌞ ⌟`) across the viewport corners with live deep-space celestial coordinates (`RA 18h 36m • DEC +38° 47'`, `SECTOR 07-Ω // ANOMALY DETECTED`, `SUB-ETHER FREQ: LOCKED`, `TEMPORAL FLUX: ±0.003s`).
    - Animated breathing opacity pulse (`alpha: 0.40 ➔ 0.55`) in `_process(delta)` giving the sensation of gazing through the pressurized canopy of an exploratory science vessel into the cosmic abyss.
  - **Deep Space Anomaly Telemetry Cluster (Story HUD)**:
    - Restructured into a 580×108px void-obsidian cockpit console (`Color(0.015, 0.025, 0.06, 0.94)`).
    - Added live **Signal Frequency Scanner**: animated pulsing waveform indicator (`∿∿∿` ➔ `≋≋≋` ➔ `∿≋∿`) with `FREQ: 1420.405 MHz [ANOMALY DETECTED]`.
    - Added dynamic **Gravitational Distortion Flux**: real-time fluctuating micro-gravity index (`GRAV-FLUX: 1.042 μG`).
    - Added **Neural Synapse Coherence**: EKG heartbeat monitor (`NEURAL COHERENCE: 140 BPM [STRESSED]`), transitioning to flatline simulation echo (`NEURAL PARITY: 000 BPM [SIMULATION ECHO]`) in Chapter 3+.
    - Added **Chrono-Convergence Matrix**: Glowing emerald-cyan progress bar with quantum milestone markers: `α 25%`, `β 50%`, `γ 75%`, `Ω 100%`.
  - **Synaptic Hull Sync Status**:
    - Rebranded to `SYNAPTIC HULL // ECHO-ZERO` with bioluminescent armor cells and static holographic wireframe outlines on armor breach.
  - **Anomalous Subroutine Enhancements**:
    - Reskinned powerup subroutines to mysterious deep-space field augmentations:
      - Rapid Fire ➔ `TEMPORAL ACCELERATOR`
      - Spread Fire ➔ `DIMENSIONAL SCATTER`
      - Shield ➔ `VOID HARMONIC SHIELD`
      - EMP Bomb ➔ `SINGULARITY CHARGE`
  - **Arcade Mode Survey Recon Alignment**:
    - `Scenes/ui.tscn` upgraded with identical canopy reticles, Synaptic Hull Sync, and deep space anomaly survey score pod (`SURVEY RECON // ANOMALY SCORE`).

---

## [2026-09-08] - Gameplay Polish: Elimination of In-Combat Dialogue Distractions
- **Files**: `Scenes/Story/story_level.gd`, `Scenes/Story/story_data.gd`
- **Features**:
  - **Zero In-Combat Dialogue Interruptions**:
    - Completely disabled mid-flight radio chatter banners during active gameplay (`_check_voice_bark("start")`, `_check_voice_bark("hit")`, `_check_voice_bark("powerup")`, `_play_milestone_banter(25/50/75)`).
    - Resolved cognitive overload and spatial obstruction: players are no longer distracted by scrolling text banners at the top of the screen while maneuvering, shooting, and dodging incoming meteors and lasers.
  - **Narrative Depth Preserved in Peaceful Briefings & Debriefings**:
    - Relocated and consolidated all character dialogue, backstory (Cole's daughter Maya, Cheyenne Mountain bunker, neural echo revelation, London defense) into dedicated Pre-Flight Briefings (Intro) and Post-Mission Debriefings (Outro).
    - Players can now read all story dialogue at their own leisure with full character portraits and `[SPACE / CLICK] ADVANCE` controls in a zero-hazard state where spawners are paused and the screen is clear.
    - Preserved the cinematic Chapter 3 midpoint revelation and Chapter 1 rogue comet climax with active hazard wiping and invulnerability shielding.

---

## [2026-09-08] - Feature Overhaul: Cockpit Telemetry HUD, Pilot Status Pod & UI Modernization
- **Files**: `Scenes/Story/story_hud.tscn`, `Scenes/Story/story_hud.gd`, `Scenes/Story/dialogue_box.tscn`, `Scenes/Story/dialogue_box.gd`, `Scenes/ui.tscn`, `Scenes/ui.gd`
- **Features**:
  - **Dedicated Pilot Status Pod (`HULL INTEGRITY`)**:
    - Relocated player lives from the bottom-left corner to a dedicated top-left cockpit panel (`X = 20, Y = 16`), completely eliminating the visual bug where the dialogue box covered the player lives.
    - Replaced stretched texture scaling with 3 native-aspect armor cells (`playerLife1_red.png` at 30×24px).
    - Added holographic lost-armor state: depleted health cells display a dimmed wireframe silhouette (`modulate = Color(0.2, 0.25, 0.35, 0.3)`) rather than disappearing abruptly.
    - Stacked `PowerupContainer` cleanly below the status pod (`X = 20, Y = 84`).
  - **Tactical Cockpit Telemetry HUD (Story Mode)**:
    - Replaced floating text with a unified, dark glassmorphism cockpit telemetry panel (540×92px, centered at `X = 640, Y = 12`).
    - Chapter Title (`CHAPTER 1: THE MAIDEN FLIGHT`) with cyan sci-fi glow.
    - Epoch pill badge (`[ EPOCH 001 // TRAINING ]`) in amber gold.
    - Dynamic biometrics row featuring an animated pulsing heartbeat indicator (`♥ 140 BPM [STRESSED]`), transitioning to flatline (`○ 000 BPM [SIMULATOR OFFLINE]`) in Chapter 3+.
    - Tactical Convergence Bar (500×16px) with glowing emerald-cyan neon fill and centered monospace progress readout.
  - **Sovereign Leviathan Dreadnought Boss Bar**:
    - Styled with heavy warship threat frame (`⚠ OMEGA THREAT // SOVEREIGN LEVIATHAN`), deep crimson border, and prominent 660px armor health bar.
  - **Holographic Dialogue Box Polish**:
    - Added live transmission frequency banner: `● LIVE COMM // QUANTUM RELAY` with animated pulsing green telemetry dot.
    - Added breathing glow animation to `[ SPACE / CLICK ] ADVANCE ▶` prompt when awaiting player input.
    - Elevated panel margin to avoid any visual collision with player status or bottom screen edges.
  - **Arcade Mode HUD Alignment**:
    - Modernized `Scenes/ui.tscn` to use the exact same top-left Pilot Status Pod and powerup stack.
    - Upgraded raw score label into a sleek top-center cockpit panel (`SCORE // MISSION` + formatted neon score readout).

---

## [2026-09-08] - Feature Overhaul: Immersive Character Portraits, Emotionally Resonant Dialogue & Paced Gameplay
- **Files**: `Graphics/PNG/Portraits/*` (`cole_portrait.jpg`, `reyes_portrait.jpg`, `aria_portrait.jpg`), `Scenes/Story/dialogue_box.tscn`, `Scenes/Story/dialogue_box.gd`, `Scenes/Story/radio_chatter.tscn`, `Scenes/Story/radio_chatter.gd`, `Scenes/Story/story_data.gd`, `Scenes/Story/story_level.gd`
- **Features**:
  - **High-Fidelity Speaker Portraits**:
    - Generated and integrated 3 dedicated cyberpunk/sci-fi visual avatars:
      1. **Captain Cole Vance**: Weathered ace pilot in pressurized flight suit with glowing tactical HUD visor reflection (`Graphics/PNG/Portraits/cole_portrait.jpg`).
      2. **Dr. Sarah Reyes**: Senior neural cyberneticist with cybernetic optical lens and communications headset (`Graphics/PNG/Portraits/reyes_portrait.jpg`).
      3. **A.R.I.A.**: Holographic sentient quantum AI core pulsing with concentric waveform frequency rings (`Graphics/PNG/Portraits/aria_portrait.jpg`).
    - Configured automatic import metadata (`.import` and `.uid` files) within Godot 4.7 engine.
  - **Dialogue Box UI Upgrade (`Scenes/Story/dialogue_box.tscn` / `.gd`)**:
    - Restructured layout with a modern `HBoxContainer` featuring:
      - 116x116px portrait frame (`PortraitPanel`) with rounded corners, speaker-themed dynamic border glows (Cyan for Cole, Amber for Reyes, Violet for A.R.I.A., Red for Sovereign), and an animated bounce-scale entrance pop (`scale = 0.85 -> 1.05 -> 1.0`).
      - Full BBCode support (`RichTextLabel`) enabling highlighted narrative keywords, color-coded terms (e.g. `[color=#00e5ff]Chrono-Drive[/color]`, `[color=#ff4d6d]Maya[/color]`), and readable dynamic sizing.
  - **Radio Chatter Avatar Integration (`Scenes/Story/radio_chatter.tscn` / `.gd`)**:
    - Upgraded top-screen in-flight communications banner with a 36x36px speaker avatar thumbnail and color-coded transmission indicator border.
  - **Emotional Narrative Overhaul (`Scenes/Story/story_data.gd`)**:
    - Rewrote dialogue across all 5 chapters to deeply emphasize personal stakes, emotional conflict, and psychological depth:
      - Grounded Cole's motivation in his lost daughter Maya, making his fight profoundly human.
      - Developed Sarah Reyes' moral guilt and desperation to save Cole's consciousness before neural decay.
      - Crafted A.R.I.A.'s evolution from a cold probability calculator into a defiant, compassionate ally choosing sacrifice over cold logic.
  - **Mid-Flight Milestone Banter & Boss Phase Callouts (`Scenes/Story/story_level.gd`)**:
    - Extended chapter gameplay length to ~1.5 - 2.5 minutes by pacing passive convergence from 1.8%/s down to 0.65%/s and tuning kill bonuses (+1.8% for enemies, +0.7% for meteors).
    - Added queued sequential in-flight radio chatter at 25%, 50%, and 75% convergence milestones without interrupting combat controls.
    - Connected `phase_changed` signals on Chapter 5's Sovereign Leviathan boss to trigger dynamic battle callouts when drone bays launch (Phase 2) and thermal cooling cores become exposed (Phase 3).

---

## [2026-09-08] - Feature Addition: Dynamic Ship Destruction & Death Animations (Player & Enemies)
- **Files**: `Scenes/player_death_effect.tscn`, `Scenes/player_death_effect.gd`, `Scenes/enemy_death_effect.tscn`, `Scenes/enemy_death_effect.gd`, `Scenes/level.gd`, `Scenes/Story/story_level.gd`, `Scenes/enemy.gd`, `Scenes/Story/ch1_cutscene.gd`
- **Features**:
  - **Player Death Sequence (`Scenes/player_death_effect.tscn`)**:
    - Progressive multi-stage structural failure using Kenney damage overlay sprites:
      1. Stage 1: Minor cracks (`playerShip1_damage1.png`) with electrical short-circuit sparks and crackle audio (`sfx_shieldDown.ogg`).
      2. Stage 2: Heavy structural tears (`playerShip1_damage2.png`) with black smoke clouds and zap audio (`sfx_zap.ogg`).
      3. Stage 3: Catastrophic breach (`playerShip1_damage3.png`) with fiery overheat modulation and shuddering.
    - Catastrophic breakup into physically scattered debris chunks using actual ship part sprites:
      - Left Wing (`wingRed_3.png`): flies down-left spinning at -7.5 rad/s with fading opacity.
      - Right Wing (`wingRed_3.png` flipped): flies down-right spinning at +7.5 rad/s.
      - Cockpit canopy (`cockpitRed_1.png`): hurtles up-left spinning at -4.2 rad/s.
      - Engine (`engine1.png`): drops straight down spinning at +3.8 rad/s.
      - Dual gun pods (`gun01.png`): scatter outward.
    - Massive 120-particle radial fireball explosion with smoke and deep boom audio (`sfx_lose.ogg` + `sfx_zap.ogg`), triggering heavy camera shake (`add_trauma(0.85)`).
    - Integrated across Arcade/Endless mode (`level.gd`), Story Mode (`story_level.gd`), and Chapter 1 comet impact cutscene (`ch1_cutscene.gd`).
  - **Enemy Death Animation (`Scenes/enemy_death_effect.tscn`)**:
    - Enemy ships (`enemy.gd`) explode into scattered debris chunks when destroyed:
      - Left & right wings (`wingRed_0.png`) spin outward at high velocity.
      - Turret base (`turretBase_small.png`) and engine core (`engine2.png`) eject with random rotation.
      - 65-particle fiery burst with smoke and randomized pitch zap audio.
      - Camera trauma shake (`add_trauma(0.35)`).

---

## [2026-09-08] - Feature Addition: Chapter 1 Climax Rogue Comet Impact Cutscene
- **Files**: `Scenes/Story/ch1_cutscene.tscn`, `Scenes/Story/ch1_cutscene.gd`, `Scenes/Story/story_level.gd`
- **Features**:
  - Created dedicated cinematic cutscene bridging the completion of Chapter 1 (The Maiden Flight / Epoch 001) with Chapter 2's opening dialogue:
    1. **Thruster Failure & Alarm**: When convergence hits 100%, ambient hazards vanish, player steering locks, thrusters sputter with electrical sparks (`ThrusterSparks` particle emitter), and warning sirens sound (`sfx_shieldDown.ogg` + `sfx_twoTone.ogg`).
    2. **Pulsing Hazard HUD**: Red warning header displays `⚠ CRITICAL WARNING: ROGUE COMET INTERCEPT ⚠`.
    3. **Cole's Panicked Transmission**: Dialogue box presents Cole's line: *"Wait—a rogue comet! Thrusters aren't responding! SARAH, I CAN'T TURN—"*.
    4. **Hyper-Mass Kinetic Plunge**: A massive glowing rogue comet (scale 4.5x, diameter ~400px) with fiery particle tail barrels down from the top right in an accelerating trajectory straight at Cole's ship, accompanied by escalating camera rumble (`add_trauma`).
    5. **Catastrophic Impact**: Upon collision, triggers maximum screen shake (`add_trauma(1.0)`), dual explosion crash audio (`sfx_zap.ogg` + `sfx_lose.ogg`), massive 140-particle shrapnel/fireball explosion, ship vaporization, and digital CRT glitch tears (`glitch_overlay.flash_glitch(1.0, 0.8)`).
    6. **A.R.I.A. Protocol Reset**: Over the burning wreckage, A.R.I.A. initiates protocol reset: *"Fatal impact detected. Model parity zeroed. Rewinding simulation to Epoch 042."*
    7. **Whiteout Transition**: Flashes blinding simulation whiteout and smoothly advances into Chapter 2 (where Cole awakens disoriented, screaming about the comet and the fire in his cockpit).

---

## [2026-09-08] - Story Mode Polish: Emotion, Non-Distracting Radio Chatter & Modern Typography

### 1. Modern Typography & Readability (Inter Font Integration)
- **Files**: `Graphics/Bonus/Inter.ttf`, `Scenes/Story/dialogue_box.tscn`, `Scenes/Story/story_ending.tscn`, `Scenes/Story/story_hud.tscn`, `Scenes/main_menu.tscn`
- **Details**:
  - Replaced unreadable, razor-thin all-caps vector font (`kenvector_future_thin.ttf`) with **Inter** (`Inter.ttf`, OFL license).
  - Upgraded dialogue box content label to `RichTextLabel` with BBCode support, 18px size, crisp high-contrast off-white (`#F0F6FC`), and comfortable line spacing.
  - Retained `kenvector_future.ttf` strictly for military callsigns, titles, and headers (`CAPT. COLE VANCE`, `PROTOCOL: ECHO-ZERO`) for sci-fi flavor without compromising legibility.
  - Upgraded StoryModal briefing objective and epoch descriptions, story HUD biometrics, and ending subtitles to Inter for effortless reading.

### 2. Dialogue Script Emotion & Human Stakes Overhaul
- **Files**: `Scenes/Story/story_data.gd`, `Scenes/Story/dialogue_box.gd`, `Scenes/Story/story_ending.gd`
- **Details**:
  - Rewrote dialogue across all 5 chapters, replacing cold technobabble with high-stakes human emotion:
    - **Chapter 1**: Cole sweating at the stick, whispering a prayer for his daughter Maya back in Seattle.
    - **Chapter 2**: Panic and dread as Cole pre-fires at enemy formations from phantom memories of dying 40 times.
    - **Chapter 3**: The emotional centerpiece: biometrics drop to 000 BPM, Dr. Reyes breaks down in tears confessing Cole died six months ago in London, and Cole's heartbreaking realization that his memories are code in a machine.
    - **Chapter 4**: Cole transitions into fierce, heroic determination ("If I am only a digital ghost, then I am the deadliest ghost Earth has ever built").
    - **Chapter 5 & Ending**: Triumphant boss victory leading to Cole's poignant parting words before uploading to the real-world Mach 20 kinetic missile: *"Tell Maya... her dad saved the stars."*
  - Added emotion metadata (`PANICKED`, `DESPERATE`, `SHOCKED`, `HEARTBROKEN`, `RESOLUTE`, `ROAR`, `TENDER`) driving dynamic header badges, glowing panel borders, pitch-modulated speech chatter, and camera trauma shake.

### 3. Non-Distracting In-Flight Radio Chatter & Safe Narrative Milestones
- **Files**: `Scenes/Story/radio_chatter.tscn`, `Scenes/Story/radio_chatter.gd`, `Scenes/Story/story_level.gd`, `Scenes/Story/story_level.tscn`
- **Details**:
  - Built `RadioChatter`: A lightweight, non-blocking top-anchored HUD banner for combat callouts (powerups, near-misses, mission starts) that never halts gameplay or intercepts clicks.
  - Fixed mid-combat cutscene interruptions:
    - In Chapter 3's 50% revelation, all screen hazards (meteors, enemy lasers) are vaporized with `_clear_all_hazards()`, player receives an invulnerability shield, and dialogue unfolds safely. Once finished, player receives a 1.2s grace period before combat resumes.
    - In Chapter 5 boss fight, hazards are cleared and the boss enters with an alert broadcast on the radio banner rather than a blocking modal dialogue box.

---

## [2026-09-08] - Feature Addition: Complete Story Mode Campaign — Protocol: Echo-Zero

### 1. Dual-Mode Architecture & Main Menu "Story Mode" Tab
- **Files**: `Scenes/main_menu.tscn`, `Scenes/main_menu.gd`, `Global/Global.gd`
- **Features**:
  - Added primary **`[⚡ STORY MODE]`** button to the Main Menu with cybernetic styling, while relabeling arcade mode to **`[▶ ENDLESS SIMULATION]`**.
  - Built interactive **`StoryModal`** mission hub:
    - Displays chapter selector across all 5 epochs (Chapters 1 to 5).
    - Unlocked/restricted states synced directly with `Global.max_unlocked_chapter`.
    - Live briefing panel presenting Chapter Title, Epoch, and Mission Objective.
    - Launch button dynamically adapting to replay vs active mission, plus story progress reset option.
  - Persisted story progress (`max_unlocked_chapter`, `story_completed`) to `user://save_data.cfg`.

### 2. Holographic Radio Comms & Narrative Transmission System
- **Files**: `Scenes/Story/story_data.gd`, `Scenes/Story/dialogue_box.tscn`, `Scenes/Story/dialogue_box.gd`
- **Features**:
  - Full transcription of master story script across Cole Vance, Dr. Sarah Reyes, and A.R.I.A.
  - Holographic comms dialogue box with speaker identification badges, faction coloring, and typewriter text rendering.
  - Audio chatter synthesizer with pitch modulation per character.
  - Advance/skip support with Spacebar or Left Click; supports auto-dismissing in-game voice barks.

### 3. Progressive Matrix Glitch & Whiteout Shaders
- **Files**: `Scenes/Story/glitch.gdshader`, `Scenes/Story/glitch_overlay.tscn`, `Scenes/Story/glitch_overlay.gd`
- **Features**:
  - Screen-space CRT scanlines and chromatic aberration (RGB split).
  - Dynamic horizontal tear slices triggered on player impacts (escalating in Chapters 2–3).
  - Green matrix phosphor code cascade mode for Chapter 5 Terminal Snap.
  - Screen whiteout flash for Epoch resets.

### 4. 5-Chapter Story Progression & Chapter Controller
- **Files**: `Scenes/Story/story_level.tscn`, `Scenes/Story/story_level.gd`, `Scenes/Story/story_hud.tscn`, `Scenes/Story/story_hud.gd`
- **Features**:
  - **Chapter 1: The Maiden Flight (Epoch 001)**: Simulated void run with human pilot biometrics (140 BPM).
  - **Chapter 2: The Glitched Déjà Vu (Epoch 042)**: Time loop disorientation, weapon subroutine pickups, and impact glitches.
  - **Chapter 3: The Broken Mask (Epoch 210)**: Flatline biometrics (000 BPM), mid-mission simulation pause where Dr. Reyes reveals the truth about Model Echo-Zero and Cole Vance's death.
  - **Chapter 4: The Mothership Wall (Epoch 950)**: High-speed quantum calculation gauntlet with awakened AI voice lines.
  - **Chapter 5: The Final Convergence (Epoch 1000)**: Showdown with the Sovereign Leviathan leading into the real-world finale.

### 5. Final Boss: The Sovereign Leviathan Flagship
- **Files**: `Scenes/Story/boss_mothership.tscn`, `Scenes/Story/boss_mothership.gd`, `Scenes/Story/boss_bullet.tscn`, `Scenes/Story/boss_bullet.gd`
- **Features**:
  - Colossal alien dreadnought with 3 distinct combat phases:
    - Phase 1: Twin targeted turret cannons + 3-way spread.
    - Phase 2: 5-way spread fan + deployment of UFO scout drones.
    - Phase 3: Exposed pulsating Thermal Core firing 8-way rotating spiral bullet-hell bursts.
  - Boss health bar on Story HUD, phase-shift shockwaves, and multi-stage cataclysmic destruction sequence.

### 6. Cinematic Finale: Terminal Snap & Real Earth Missile Strike
- **Files**: `Scenes/Story/story_ending.tscn`, `Scenes/Story/story_ending.gd`
- **Features**:
  - **Terminal Snap**: Simulation freezes, green code cascades down, displaying 99.999% convergence and neural weight export.
  - **Real Earth Launch Base**: Sector 4 launch rail, Reyes' final comms, and Cole's parting transmission.
  - **Mach 20 Drone Strike**: Choreographed cinematic missile flight weaving past asteroids and detonating the real Mothership in a supernova explosion.
  - **Memorial & Endless Unlock**: "In Memory of Captain Cole Vance and Neural Model Echo-Zero", unlocking Endless Simulation Mode.

---

## [2026-09-06] - Merge Conflict Resolution: SwitchToGodot4.7 & Backup-main

### 1. Merge Conflict Resolution & Repository Hygiene
- **Branches Merged**: `Backup-main` merged into `SwitchToGodot4.7` (Commit `b5c8954`).
- **Conflict Summary & Resolutions**:
  - **`Global/Global.gd`**: Retained `SwitchToGodot4.7` implementation containing `save_settings()`, `load_settings()`, `apply_settings()`, and `reset_highscore()`.
  - **`Scenes/control.gd`**: Retained `SwitchToGodot4.7` implementation with fast score count-up (<1s), animated personal best indicator, spacebar instant skip, and `[M]` main menu transition.
  - **`Scenes/control.gd.uid` & `Scenes/level.gd.uid`**: Kept `SwitchToGodot4.7` UID values.
  - **`Scenes/laser.gd`**: Retained `SwitchToGodot4.7` implementation with off-screen despawn logic (`position.y < -100: queue_free()`) to prevent entity memory leaks.
  - **`project.godot`**: Retained `run/main_scene="res://Scenes/main_menu.tscn"` from `SwitchToGodot4.7`.
  - **`Scenes/level.gd`**: Cleanly integrated non-conflicting inline comments from `Backup-main`.
  - **`.godot/` directory**: Stripped all `.godot/` cache and editor files imported by `Backup-main` from Git tracking (`git rm -rf --cached .godot/`), maintaining repository hygiene per `.gitignore`.
- **Validation**: Headless run with Godot 4.7.2 console completed with 0 errors and 0 warnings.

---

## [2026-09-06] - Fix Missing Source Assets: Restored meteorBrown_big1-4 PNGs & Cleared Import Errors

### 1. Root Cause Resolution for .godot / meteorBrown_big1 Import Error
- **Files**: `Graphics/PNG/Meteors/meteorBrown_big1.png` to `meteorBrown_big4.png`, `Graphics/PNG/Meteors/meteorBrown_big1-4.png.import`, `Scenes/meteor.tscn`
- **Root Cause**:
  - The team member who created the repository originally renamed `meteorBrown_big1-4.png` to `1.png`, `2.png`, `3.png`, `4.png` so they could do `randi_range(1, 4) + ".png"` in GDScript.
  - However, they forgot to update `meteor.tscn` (which still required `meteorBrown_big1.png`), and left orphaned `meteorBrown_big1-4.png.import` files with no source PNGs.
  - The project only "worked" originally because the pre-compiled `.ctex` cache files were committed to `.godot/imported/`.
  - When `.godot/` was correctly untracked (per official Godot standards), any new clone or cache flush caused Godot to attempt re-importing `meteorBrown_big1.png`. Because the source PNG was missing on disk, Godot threw `ERR_CANT_OPEN` on the `.ctex` and failed to parse `meteor.tscn`.
- **Solution Applied**:
  - Restored `meteorBrown_big1.png`, `meteorBrown_big2.png`, `meteorBrown_big3.png`, `meteorBrown_big4.png` to `Graphics/PNG/Meteors/`.
  - Re-imported assets cleanly through Godot 4.7, generating valid `.ctex` caches automatically from source files.
  - Updated `Scenes/meteor.tscn` with the exact UID (`uid="uid://dg2s32qa8dbqc"`).
  - Maintained `.godot/` in `.gitignore` as required by official Godot standards.

---

## [2026-09-05] - Feature Addition: Complete Main Menu System & Subway Surfers-Style Powerup Timer Bars

### 1. Main Menu System
- **Files**: `Scenes/main_menu.tscn`, `Scenes/main_menu.gd`, `project.godot`, `Global/Global.gd`, `Scenes/control.tscn`, `Scenes/control.gd`
- **Features Implemented**:
  - **Main Title Screen**: Space purple starry backdrop with ambient drifting star particles (`CPUParticles2D`), floating player ship animation, and glowing title typography (`kenvector_future.ttf`).
  - **Start Mission (Play)**: Smoothly launches into the main game (`level.tscn`).
  - **System Settings Modal**: Interactive Master Volume slider (0% to 100%) dynamically connected to Godot's Master audio bus and persisted to `user://save_data.cfg`. Fullscreen / Windowed display mode toggle.
  - **Hall of Fame (High Score) Modal**: Displays personal best score with a working "Reset Record" button.
  - **Mission Intel (How to Play) Modal**: Full guide outlining flight controls (`WASD / Arrows`, `Left Click`, `Spacebar`), tactical power-up encyclopedia with icons and effects, and combo scoring rules.
  - **Quit Game**: Clean desktop quit button (`get_tree().quit()`).
  - **Game Boot Config**: Configured `run/main_scene="res://Scenes/main_menu.tscn"` in `project.godot`.
  - **Game Over Navigation**: Added `[M] MAIN MENU` option on `control.tscn` to allow returning to the title screen.

### 2. Subway Surfers-Style Powerup Duration Timer Bars
- **Files**: `Scenes/powerup_bar.tscn`, `Scenes/powerup_bar.gd`, `Scenes/ui.tscn`, `Scenes/ui.gd`, `Scenes/player.gd`
- **Features Implemented**:
  - **Dynamic HUD Cards**: Collecting a powerup spawns a sleek pill-shaped status card at top-left with powerup icon, colored title, and a smoothly depleting progress bar.
  - **Smooth Real-Time Depletion**: Shrinks continuously based on remaining duration (`RapidFireTimer.time_left` and `SpreadTimer.time_left`).
  - **Critical Warning Pulse (< 1.5s)**: When less than 1.5s remains, the bar and card pulse red/white to warn the player before expiration, matching Subway Surfers arcade juice.
  - **Duplicate Refresh**: Collecting the same powerup while active resets the duration back to 5.0s with an energetic scale bounce.
  - **Stacking Support**: Rapid Fire and Spread Fire can be active simultaneously, stacking cleanly in `PowerupContainer`.
  - **Shield & EMP Bomb Status Indicators**: Shows active shield indicator (cleared on impact) and EMP Bomb armed badge (cleared on detonation).

---

## [2026-09-04] - Bug Fixes: Hit-Stop Engine TimeScale Leak, Score Count-up Pacing, & Score Balance

### 1. Fix Engine TimeScale Leak on Player Death (Slow Speed / Unplayable Restart)
- **Files**: `Scenes/level.gd`, `Scenes/control.gd`
- **Bug Fixed**: When the player took lethal damage (`health <= 0`), `hit_stop(0.06)` was invoked, setting `Engine.time_scale = 0.05`. The scene then immediately changed to `control.tscn` via deferred call, destroying `level.gd` before its coroutine timer could restore `Engine.time_scale = 1.0`. Consequently, `control.tscn` ran at 5% speed (making a 1.2s count-up take 24 seconds!), and restarting the game with spacebar started the new game running in unplayable 20x slow motion.
- **Solution**:
  - In `level.gd`: When `health <= 0`, guaranteed `Engine.time_scale = 1.0` before scene transition and skipped calling `hit_stop()`. Also added `Engine.time_scale = 1.0` in `_ready()`.
  - In `control.gd`: Guaranteed `Engine.time_scale = 1.0` in `_ready()` and in `_process()` when restarting.

### 2. Score Count-Up Speed & Instant Skip (< 2 Seconds)
- **File**: `Scenes/control.gd`
- **Change**: Capped score count-up duration to `clampf(final_score * 0.001, 0.35, 0.9)` (always well under 2 seconds, typically < 1s).
- **Interactivity**: Added skip check in `_process()`: pressing spacebar while the counter is rolling instantly completes the count-up. Pressing spacebar once finished instantly restarts the level.

### 3. Score Rebalancing (20 pts Meteors, 100 pts Spaceships)
- **Files**: `Scenes/meteor.gd`, `Scenes/enemy.gd`, `Scenes/ui.gd`, `Scenes/level.gd`, `Scenes/score_popup.tscn`
- **Change**: Rebalanced target scores per user request:
  - **Meteors ("Blocks")**: Reduced from 100 to 20 base points (`level.register_kill(..., 20, "METEOR")`).
  - **Spaceships (Enemy Scouts)**: Set to 100 base points (`level.register_kill(..., 100, "ENEMY")`).
  - **Passive Survival Points**: Adjusted to 2 points/second in `ui.gd` so active meteor/enemy destruction remains the primary reward.
  - **Dynamic Scaling**: Recalibrated difficulty ramp factor in `level.gd` for 20-point meteors and 100-point ships.

---

## [2026-09-04] - Phase 3: New Features (Dynamic Spawner, Enemy Ships, Combo Popups, Animated Game Over)

### 1. Dynamic Difficulty & Wave Scaling
- **Files**: `Scenes/level.gd`, `Scenes/level.tscn`
- **Change**: Replaced static meteor spawn rate with adaptive scaling based on `Global.score`.
- **Details**:
  - `MeteorTimer.wait_time` dynamically scales from `0.45s` down to `0.16s` (`clampf(0.45 - (Global.score * 0.00007), 0.16, 0.45)`).
  - Meteor movement speed increases dynamically (`meteor.speed += mini(int(Global.score * 0.03), 160)`).
  - `EnemyTimer.wait_time` scales from `8.0s` down to `4.5s` as score climbs.

### 2. Enemy Scout Ships & Projectiles
- **Files**: `Scenes/enemy.tscn`, `Scenes/enemy.gd`, `Scenes/enemy_laser.tscn`, `Scenes/enemy_laser.gd`, `Scenes/level.gd`, `Scenes/level.tscn`
- **Change**: Added autonomous enemy scout ships that sweep horizontally and fire downward lasers.
- **Details**:
  - **Enemy Ship (`Scenes/enemy.tscn`)**: Moves using a sine-wave trajectory (`position.x = center_x + sin(time * frequency) * amplitude`) while descending at 110 px/s.
  - **Shooting**: Periodically fires downward red laser bolts from `LaserPos` with pitch-modulated laser SFX.
  - **Vulnerability**: Takes damage from player lasers (collision layer 8) or player body contact.
  - **Destruction**: Plays custom zap explosion audio, emits red debris particle burst (`CPUParticles2D`), triggers camera shake (`trauma = 0.3`), awards 500 base points (scaled by combo multiplier), and cleans up safely.
  - **Bomb Synergy**: Detonating a bomb destroys active enemies on screen as well as meteors.
  - **Enemy Laser (`Scenes/enemy_laser.tscn`)**: Travels downward at 450 px/s, colliding with player ship (collision layer 1). Triggers shield break or damage and hit-stop on impact. Despawns past `y > 800`.

### 3. Combo Multiplier & Floating Score Numbers
- **Files**: `Scenes/score_popup.tscn`, `Scenes/score_popup.gd`, `Scenes/level.gd`, `Scenes/meteor.gd`, `Scenes/ui.gd`
- **Change**: Added combo multiplier system with visual floating combat text popups.
- **Details**:
  - `level.gd` tracks `combo_count` (capped at 5x) and a 1.6s `combo_timer`. Quick successive kills increment the multiplier; idling resets it to 1x.
  - `register_kill(pos, base_points, kill_type)` calculates `awarded_points = base_points * combo_count`.
  - Instantiates `ScorePopup` at the kill location: smoothly floats upward by 55px, scales up (`1.3x`), and fades out over 0.75s via Godot 4 `Tween`.
  - Dynamic styling: Normal kills show yellow (`+100`), combo streaks show orange (`+200 (x2!)`), and max combos show vibrant neon magenta (`+500 (x5!)`).

### 4. Animated Game Over Screen
- **Files**: `Scenes/control.gd`
- **Change**: Enhanced `control.tscn` with a rolling score counter and new personal best indicator.
- **Details**:
  - Smooth 1.2-second count-up animation using `tween_method` with `Tween.TRANS_CIRC` and `Tween.EASE_OUT`.
  - When the player achieves a new high score, `flash_new_record()` triggers, transforming the label into a golden `"★ NEW BEST: [score] ★"` banner with a 4-cycle pulsing glow animation.

---

## [2026-09-04] - Phase 1: Game Feel & Polish ("Juice")

### 1. Procedural Trauma-Based Camera Shake
- **Files**: `Scenes/camera.gd`, `Scenes/level.tscn`
- **Change**: Added a `Camera2D` node with a custom polynomial trauma decay script centered at `(640, 360)`.
- **Details**: Uses `shake = trauma^2` with exponential decay (`decay = 2.2`). Camera is placed in group `"camera"`.
  - Subtle punch (`trauma = 0.18`) on every meteor explosion.
  - Medium shake (`trauma = 0.35 - 0.55`) on shield break and hull damage.
  - Heavy shake (`trauma = 0.85`) on screen-clearing bomb detonation.

### 2. Hit-Stop (Impact Freeze Frame)
- **File**: `Scenes/level.gd`
- **Change**: Added `hit_stop(duration: float)` mechanism.
- **Details**: Drops `Engine.time_scale = 0.05` for 40-60ms using an untimed scene timer (`ignore_time_scale = true`). Triggered on player damage, shield break, and bomb detonation to provide visceral impact crunch.

### 3. Audio Variety & Powerup Sound Effects
- **Files**: `Scenes/player.gd`, `Scenes/player.tscn`, `Scenes/meteor.gd`
- **Change**:
  - Player laser audio pitch randomized: `$LaserSound.pitch_scale = randf_range(0.92, 1.12)` per shot.
  - Player damage audio pitch randomized: `$DamagedSound.pitch_scale = randf_range(0.88, 1.06)`.
  - Added `PowerupSound` audio player to `Scenes/player.tscn`. Plays `sfx_shieldUp.ogg` when collecting shields, and `sfx_twoTone.ogg` when collecting other powerups with pitch modulation (`randf_range(0.94, 1.12)`).
  - Meteor explosion pitch variation enhanced: `randf_range(0.85, 1.2)`.

### 4. Particle Effects: Meteor Rock Debris & Dynamic Thrusters
- **Files**: `Scenes/meteor.tscn`, `Scenes/meteor.gd`, `Scenes/player.gd`
- **Change**:
  - Added `DebrisParticles` (`CPUParticles2D`) to `meteor.tscn`: 18 brown rock fragments burst radially (`explosiveness = 1.0`, `one_shot = true`) when a meteor is destroyed.
  - In `player.gd`, dynamically adjusted engine flame `amount_ratio` and `speed_scale` during acceleration / forward thrust.

---

## [2026-09-04] - Phase 2: Bug Fixes, Gameplay Balance & Memory Leak Prevention

### 1. Player Viewport Clamping
- **File**: `Scenes/player.gd`
- **Change**: Added boundary clamping logic inside `_process()` after `move_and_slide()`.
- **Details**: Uses `get_viewport_rect().size` and ship half-extents (48px X, 40px Y) with `clampf()` to prevent the player ship from flying beyond visible viewport bounds (1280x720).

### 2. Meteor Speed Vector Normalization
- **File**: `Scenes/meteor.gd`
- **Change**: Fixed unnormalized movement velocity vector in `_process()`.
- **Details**: Previously, `position += Vector2(direction_x, 1.0) * speed * delta` allowed diagonal meteors to travel at up to $\approx 1.414 \times speed$ (~41% faster than vertical ones). Replaced with:
  ```gdscript
  var move_dir = Vector2(direction_x, 1.0).normalized()
  position += move_dir * speed * delta
  ```

### 3. Off-Screen Despawn Cleanup (Preventing Infinite Leaks)
- **Files**:
  - `Scenes/meteor.gd`
  - `Scenes/laser.gd`
  - `Scenes/powerup.gd`
  - `Scenes/health_powerup.gd`
  - `Scenes/rapid_powerup.gd`
  - `bomb_powerup.gd`
  - `spread_powerup.gd`
- **Change**: Added `queue_free()` calls when entities leave the active play area.
- **Details**:
  - Meteors: Despawn when `position.y > view_size.y + 100` or `position.x < -200` or `position.x > view_size.x + 200`.
  - Lasers: Despawn when `position.y < -100`.
  - Powerups: Despawn when `position.y > 800`.
  - *Result*: Eliminates persistent memory and CPU leaks where hundreds of off-screen nodes accumulated over time.

### 4. Bomb Detonation Re-entry Guard & Audio Pitch Scaling
- **File**: `Scenes/meteor.gd`
- **Change**: Added re-entry guard in `explode()` and randomized pitch scale.
- **Details**:
  - Added `if not can_collide: return` to prevent double-destruction when multiple lasers or bombs trigger destruction in the same frame.
  - Added `$ExplosionSound.pitch_scale = randf_range(0.85, 1.15)` to give audio texture and prevent unpleasant frequency peaking when dozens of meteors detonate at once.

### 5. Game Over Screen Label Formatting
- **File**: `Scenes/control.gd`
- **Change**: Cleaned up label text initialization in `_ready()`.
- **Details**: Replaced string concatenation over hardcoded space padding with clean formatted strings: `"Score: " + str(Global.score)` and `"Personal Best: " + str(Global.best_score)`.

---

## [2026-09-04] - Godot 4.7 Engine Migration, Error Resolution & Repository Hygiene

### 1. Physics Callback Scene Change Fix
- **File**: `Scenes/level.gd`
- **Error Fixed**: `Removing a CollisionObject node during a physics callback is not allowed and will cause undesired behavior. Remove with call_deferred() instead.`
- **Change**: In `_on_meteor_collision()`, switched scene change to `get_tree().change_scene_to_file.call_deferred("res://Scenes/control.tscn")` and added a `return` statement.
- **Reason**: Godot 4 forbids removing physics collision objects during collision step resolution. Deferring the call executes the transition cleanly at the end of the frame.

### 2. Audio Node Tree Exit Playback Fix
- **File**: `Scenes/level.gd`
- **Error Fixed**: `player.gd:57 @ play_collision_sound(): Playback can only happen when a node is inside the scene tree`
- **Change**: Ensured `$Player.play_collision_sound()` is skipped when `health <= 0` because the player node unloads during scene transition.

### 3. Outdated Resource UID Warning
- **File**: `Scenes/meteor.tscn`
- **Warning Fixed**: `res://Scenes/meteor.tscn:4 - ext_resource, invalid UID: uid://dg2s32qa8dbqc - using text path instead`
- **Change**: Removed the legacy Godot 4.0 `uid="..."` attribute on the `ext_resource` line for `meteorBrown_big1.png`, allowing Godot 4.7 to resolve the texture path cleanly without mismatch warnings.

### 4. Unused Signal Compiler Warning
- **File**: `Scenes/player.gd`
- **Warning Fixed**: `GDScript::reload: The signal 'bomb_collected' is declared but never explicitly used in the class.`
- **Change**: Added `bomb_collected.emit()` inside `collect_powerup(2)` so the declared signal is utilized and ready for UI integration.
- **Cleanup**: In `Scenes/level.gd`, updated `_on_player_bomb_collected()` to call `meteor.explode()` instead of dangerous `meteor._on_area_entered(self)`.

### 5. Repository Cleanup & Official `.gitignore`
- **Files**: `.gitignore`, Git index
- **Change**:
  - Untracked 1,958 cache/shader files under `.godot/` using `git rm -r --cached .godot/`.
  - Added comprehensive Godot 4 rules to `.gitignore` (`.godot/`, `.nomedia`, `*.translation`, `export.cfg`, `export_credentials.cfg`, `*.tmp`, `.mono/`, `.vs/`, `bin/`, `obj/`).
  - Tracked all Godot 4.4+ script UID files (`*.uid`).
  - Added prominent warnings in `.gitignore` alerting team members **never** to ignore `*.import` or `*.uid` files.
