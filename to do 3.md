# 🚀 Phase 3: True 3D Illusion, Fixes & New Mechanics (`to do 3.md`)

## 1. 🌌 True "Star Fox" 3D Illusion & Shooting Mechanics
**Problem**: The current depth is layered (parallax side-view). Real 3D forward-scrolling requires objects (meteors, lasers) to move along the Z-axis, shrinking as they recede into the horizon vanishing point, creating a true perspective effect where objects come *at* the player. Also, standard 2D lasers moving straight up look flat and break the illusion.

**Detailed Implementation Plan**:

*   **Core 3D Projection Math**:
    *   We will define a virtual `z` coordinate.
    *   `focal_length` will determine the perspective strength (e.g., `250.0`).
    *   The vanishing point will be set near the top center of the screen (e.g., `Vector2(640, 200)` for a 1280x720 screen).
    *   **Scale**: `scale = focal_length / (focal_length + z)`
    *   **Position**: `x = vanishing_point.x + (base_x - vanishing_point.x) * scale`, `y = vanishing_point.y + (base_y - vanishing_point.y) * scale`

*   **Step 1: Update `meteor.gd` for 3D Movement**
    *   Add variables: `virtual_z` (starts at a large value, e.g., 1500, which is far away), `base_x`, and `base_y` (the spawn position on the virtual X/Y plane).
    *   In `_ready()`, for Sectors 7 & 8, set `virtual_z = randf_range(800.0, 1500.0)`. Determine a `base_x` spread across the horizon width, and a fixed `base_y` (representing the floor plane or a layer above it).
    *   In `_process()`, decrease `virtual_z` based on `speed * delta`.
    *   Apply the 3D projection math to update the meteor's `scale` and `global_position`.
    *   As `virtual_z` approaches 0 (camera plane), `scale` approaches 1.0, and the object moves outward from the vanishing point.

*   **Step 2: Update Laser Logic (Creative 3D Shooting)**
    *   Identify the laser scene (e.g., `laser.gd` or similar).
    *   When fired in Sectors 7 & 8, lasers need a `virtual_z` starting at `0` (player ship position).
    *   In the laser's `_process()`, instead of just moving `global_position.y -= speed * delta`, increase `virtual_z += speed * delta`.
    *   Apply the same 3D projection math. The laser's `scale` will shrink as `virtual_z` increases, and its 2D position will naturally converge toward the vanishing point at the top center of the screen.
    *   Because the `scale` property scales the attached `Area2D` collision shape, hitboxes will accurately reflect the visual size, fixing the flat shooting mechanics without altering core gameplay logic.

*   **Step 3: Refine Background and Shadows**
    *   Ensure `horizon_perspective.gdshader` has a horizon line matching the vanishing point chosen in Step 1.
    *   Update meteor drop shadows so their offset and blur amount also scale dynamically based on `virtual_z` instead of a static value.

## 2. ✅ Remove Global Shadows (Restrict to Sectors 7 & 8)
**Problem**: Player and meteor shadows are appearing in all maps.
**Solution**:
- In `meteor.gd`: Verify `depth_shadow_sprite` is only created if `is_illusion_depth_meteor` is true (Sectors 7 & 8). (Done)
- In `player.gd` / `multiplayer_player.gd`: Ensure `player_shadow` is only spawned/processed if `Global.current_sector_id` is `"illusion_depth"` or `"illusion_horizon"`. (Done)

## 3. ✅ Fix UI Overflow & Add Menu Photos (Endless Runner Menu)
**Problem**: The `Sector Recon` menu overflows horizontally, and maps lack preview photos.
**Solution**:
- Locate the UI scene for Sector Selection.
- Wrap MapCardsHBox inside a `ScrollContainer` in `main_menu.tscn`. (Done)
- Generate preview images in `Graphics/UI/preview_runner_map_*.png` and load them into the button icons dynamically in `main_menu.gd`. (Done - High-fidelity sector-specific artwork generated for all 8 maps reflecting their authentic background, perspective, and gameplay mechanics).

## 4. ✅ Map 4 (Cyber Void) Ship Detachment Mechanic
**Requirement**: Record player movement for 5 seconds. Every 10,000 points, if health < 20% and no powerups active, detach the ship body, replaying the last 5 seconds of movement while floating away.
**Solution**:
- In `player.gd`: Add an array `movement_history` pushing `global_position` and `rotation` (keeping a 5-second buffer). (Done)
- In `runner_level.gd` (or `level.gd`): Monitor `Global.score`. On every 10,000 point milestone in Sector 4, check `health < 20%` and `active_powerups == 0`. (Done)
- Trigger: Spawn a ghost/dummy ship sprite at the player's position, give it the `movement_history` array, and have it replay the actions while fading out/floating away. (Done)
