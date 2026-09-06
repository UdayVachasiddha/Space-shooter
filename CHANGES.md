# Project Change Log & History

> [!IMPORTANT]
> ## AI ASSISTANT INSTRUCTION (MANDATORY DIRECTIVE)
> Whenever ANY AI assistant makes changes to this codebase (scripts, scenes, settings, assets, or configs):
> 1. You **MUST** immediately append a new dated section to this file documenting the changes.
> 2. Specify the exact files modified/created/deleted, the reason for the change, and the technical implementation details.
> 3. Also update `MEMORY.md` if the state of completed/pending tasks or active files has changed.
> 4. **Never** omit updating this file after completing a code change.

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
