# 🌌 2.5D Illusion Depth Plan — Sectors 7 & 8 (`to do 2.md` — Depth Overhaul)

This document specifies **every technique** required to transform the current flat top-down look (Screenshot 1)
into the rich 2.5D depth illusion seen in the reference (Screenshot 2). All changes target Sectors 7 & 8
in both Endless Mode (runner_level.gd) and Multiplayer (arena_level.gd).

---

## 🔍 Root Cause: Why It Looks Flat

| Problem | Current State | Reference Target |
|:--------|:-------------|:-----------------|
| **Background** | Tiny 2–3 KB solid noise PNGs (`darkPurple.png`, `purple.png`) | Rich painted nebula with galaxy band, depth gradients |
| **No parallax layers** | Single background sprite scrolls uniformly | Near stars / mid nebula / far galaxy move at different speeds |
| **Uniform meteor size** | All meteors spawn at `scale = 1.0`, same apparent depth | Meteors near top are small (far), near bottom are large (close) |
| **No drop shadows** | Meteors have no ground-plane shadow | Each meteor casts a blurred shadow offset below-left |
| **No depth-of-field** | Everything is in equal focus | Distant background is slightly blurred / hazed |
| **Flat meteor lighting** | `asteroid_25d.gdshader` exists but is only applied in Map 2 | All Sector 7/8 meteors get 3D sphere lighting + rim glow |
| **Camera angle** | Perfectly top-down (0° tilt) | Slight isometric tilt — vanishing point near top-center |
| **No atmospheric fog** | No depth tint | Distant (top-screen) objects tinted toward background hue |
| **Ship has no Z shadow** | No shadow on background plane | Ship casts a slightly offset, dimmed shadow to simulate altitude |

---

## 📋 Task Checklist

| # | Task | Files | Status |
|:--|:-----|:------|:-------|
| **Task 1** | Generate nebula background texture via code (procedural shader) | NEW `nebula_background.gdshader` | ✅ Complete |
| **Task 2** | Build a 3-layer parallax background scene for Sector 7 & 8 | NEW `illusion_background.gd` / `illusion_background.tscn` | ✅ Complete |
| **Task 3** | Perspective-scaled meteor spawning (top=small/far, bottom=large/close) | `meteor.gd`, `runner_level.gd`, `arena_level.gd`, `level.gd` | ✅ Complete |
| **Task 4** | Drop shadow for every meteor (blurred offset shadow sprite) | `meteor.gd`, `runner_level.gd`, `arena_level.gd` | ✅ Complete |
| **Task 5** | Apply `asteroid_25d.gdshader` to ALL meteors in Sectors 7 & 8 | `meteor.gd`, `runner_level.gd`, `arena_level.gd` | ✅ Complete |
| **Task 6** | Atmospheric depth tint (top-screen = haze) on meteors | `asteroid_25d.gdshader` — `depth_haze` param driven by depth_z | ✅ Complete |
| **Task 7** | Ship altitude drop shadow | `player.gd`, `runner_level.gd`, `multiplayer_player.gd` | ✅ Complete |
| **Task 8** | Ship visual banking & 3D rolling foreshortening | `player.gd`, `multiplayer_player.gd` | ✅ Complete |
| **Task 9** | Subtle screen-space camera tilt offset (virtual horizon) | `nebula_background.gdshader`, `illusion_background.gd` | ✅ Complete |
| **Task 10** | Near-camera large debris layer (foreground rocks, darkened, parallax) | `runner_level.gd`, `arena_level.gd`, `level.gd` | ✅ Complete |

---

## 🛠️ Detailed Specification Per Task

---

### Task 1 — Procedural Nebula Background Shader

**File to CREATE**: `Scenes/Endless/nebula_background.gdshader`

**Why**: The existing background files (`darkPurple.png`, `purple.png`) are 2–3 KB tiled noise textures.
They cannot produce the rich galactic nebula in the reference image. A procedural shader generates
the galaxy band, colour gradients, and depth at zero storage cost.

**What the shader does**:
- Generates a galaxy band (bright diagonal streak of stars and dust) using sine noise
- Colour gradient: deep black at edges → vivid purple/teal/magenta in the band center
- Animated subtle cloud drift (very slow `TIME * 0.015` speed so it's barely noticeable)
- Star field: white dots randomly scattered at low density using fract(sin()) hash noise

**Shader uniforms**:
```glsl
uniform vec4 nebula_color_a : source_color = vec4(0.45, 0.1, 0.65, 1.0); // Primary nebula hue
uniform vec4 nebula_color_b : source_color = vec4(0.1, 0.55, 0.8, 1.0);  // Secondary hue
uniform float band_angle : hint_range(-3.14, 3.14) = 0.45; // Galaxy band diagonal
uniform float band_width : hint_range(0.05, 0.6) = 0.22;
uniform float star_density : hint_range(0.0, 1.0) = 0.015;
uniform float drift_speed : hint_range(0.0, 0.1) = 0.015;
```

**Where used**: Applied as a `ShaderMaterial` on the `BG1` and `BG2` Sprite2D nodes inside
`SpaceBackground` whenever `sector_id == "illusion_depth"` or `"illusion_horizon"`.

---

### Task 2 — 3-Layer Parallax Background

**Files to CREATE**: `Scenes/Endless/illusion_background.tscn` + `illusion_background.gd`

**Why**: True parallax (layers moving at different speeds) is the #1 technique for creating depth in 2D.

**Layer architecture**:
```
Layer 0 — Distant Galaxy (z_index = -25, moves at 0.15x player movement)
  └── ColorRect 1280×720 with nebula_background.gdshader

Layer 1 — Mid Nebula Clouds (z_index = -18, moves at 0.30x)
  └── CPUParticles2D: large soft blobs, low density, purple/cyan tinted

Layer 2 — Near Stardust (z_index = -10, moves at 0.60x)
  └── CPUParticles2D: small bright dots, higher density, white/cyan
```

**Parallax formula** (in `_process`):
```gdscript
var player_vel = Vector2.ZERO
if get_tree().current_scene.has_node("Player"):
    player_vel = get_tree().current_scene.get_node("Player").velocity

layer_galaxy.position = base_pos + player_vel * -0.003   # barely moves
layer_nebula.position = base_pos + player_vel * -0.008   # medium
layer_stardust.position = base_pos + player_vel * -0.018 # fastest
```

**Instantiation**: In `runner_level.gd` and `arena_level.gd`, when sector is 7 or 8:
```gdscript
var illusion_bg = preload("res://Scenes/Endless/illusion_background.tscn").instantiate()
add_child(illusion_bg)
move_child(illusion_bg, 0) # behind everything
```

---

### Task 3 — Perspective-Scaled Meteor Spawning

**Files**: `runner_level.gd` (in `_on_meteor_timer_timeout`), `arena_level.gd` (in `_spawn_z_depth_meteor`)

**Why**: In the reference image, meteors near the top of the screen are visually smaller (suggesting
they're farther away in 3D space), while meteors near the bottom are large (close to camera).
This is the core of the parallax illusion.

**Implementation — Depth Z value**:
Every newly spawned meteor in Sectors 7 & 8 gets a random `depth_z` float from `0.0` (far) to `1.0` (near).

```gdscript
var depth_z: float = randf() # 0.0 = far (small, top), 1.0 = near (large, bottom)

# Scale: far = 0.25x, near = 1.2x
var depth_scale = lerpf(0.25, 1.2, depth_z)
meteor.scale = Vector2(depth_scale, depth_scale)

# Y spawn position: far = top 30% of screen, near = bottom 60%
var y_band_min = lerpf(-120.0, 200.0, depth_z)  # higher depth_z → lower on screen
var y_band_max = lerpf(-50.0, 600.0, depth_z)
meteor.position.y = randf_range(y_band_min, y_band_max)

# Z-index: far = behind player, near = in front
meteor.z_index = int(lerpf(-5, 5, depth_z))

# Speed: far = slow, near = fast (perspective)
var base_speed = lerpf(80.0, 520.0, depth_z)
meteor.speed = int(base_speed * map_speed_multiplier)

# Depth haze on shader: far objects get atmospheric tint
if meteor.has_node("MeteorBrownBig1") and asteroid_25d_shader:
    var mat = ShaderMaterial.new()
    mat.shader = asteroid_25d_shader
    mat.set_shader_parameter("depth_haze", lerpf(0.65, 0.0, depth_z))
    meteor.get_node("MeteorBrownBig1").material = mat
```

---

### Task 4 — Drop Shadow for Every Meteor

**Files**: `runner_level.gd`, `arena_level.gd`

**Why**: The reference image shows each meteor casting a soft shadow on the background below-left of it.
This is the single biggest indicator that an object has volume and is floating above a plane.

**Implementation**:
After spawning a meteor in Sectors 7 & 8, attach a shadow Sprite2D:

```gdscript
func _add_meteor_depth_shadow(meteor: Node2D, depth_z: float) -> void:
    if not meteor.has_node("MeteorBrownBig1"):
        return
    var shadow = Sprite2D.new()
    shadow.texture = meteor.get_node("MeteorBrownBig1").texture
    # Shadow offset: farther objects have smaller, closer shadows
    var shadow_dist = lerpf(6.0, 24.0, depth_z)
    shadow.position = Vector2(-shadow_dist * 0.7, shadow_dist) # offset down-left
    shadow.scale = meteor.get_node("MeteorBrownBig1").scale * lerpf(0.7, 0.92, depth_z)
    # Dark translucent tint, slightly blurred via modulate alpha
    shadow.modulate = Color(0.02, 0.01, 0.06, lerpf(0.25, 0.55, depth_z))
    shadow.z_index = -1 # behind the meteor sprite
    # Optionally apply blur_dof.gdshader for soft shadow
    var blur_mat = ShaderMaterial.new()
    blur_mat.shader = load("res://Scenes/Endless/blur_dof.gdshader")
    blur_mat.set_shader_parameter("blur_amount", lerpf(0.5, 2.5, 1.0 - depth_z))
    shadow.material = blur_mat
    meteor.add_child(shadow)
    meteor.move_child(shadow, 0)
```

---

### Task 5 — Apply `asteroid_25d.gdshader` to ALL Meteors in Sectors 7 & 8

**Files**: `runner_level.gd` (`_on_meteor_timer_timeout`), `arena_level.gd` (normal meteor spawn)

**Why**: The shader gives meteors a pseudo-3D sphere with directional lighting, specular highlight,
and Fresnel rim glow. Currently only Map 2 (Cygnus) applies it. Sectors 7 & 8 must apply it too.

**Implementation**: After instantiating any meteor in Sectors 7 & 8:
```gdscript
if meteor.has_node("MeteorBrownBig1") and asteroid_25d_shader:
    var mat = ShaderMaterial.new()
    mat.shader = asteroid_25d_shader
    # Tune light for each sector
    if is_illusion_horizon:
        mat.set_shader_parameter("light_direction", Vector3(0.65, -0.55, 0.80))
        mat.set_shader_parameter("rim_glow_color", Color(0.85, 0.3, 1.0, 1.0)) # purple rim
    else:
        mat.set_shader_parameter("light_direction", Vector3(0.55, -0.65, 0.75))
        mat.set_shader_parameter("rim_glow_color", Color(0.1, 0.85, 1.0, 1.0)) # cyan rim
    meteor.get_node("MeteorBrownBig1").material = mat
```

---

### Task 6 — Atmospheric Depth Tint (already integrated in Task 3 via `depth_haze`)

**How it works**: The `depth_haze` uniform on `asteroid_25d.gdshader` already mixes the lit color
toward a `haze_color`. Far objects (depth_z = 0) get `depth_haze = 0.65` → appear tinted toward
the nebula background color (blending into the distance). Near objects get `depth_haze = 0.0` → full
contrast. **No additional code needed** beyond the depth_z assignment in Task 3.

Set `haze_color` to match each sector's nebula:
- Sector 7: `Color(0.05, 0.25, 0.45)` (dark cyan-teal haze)
- Sector 8: `Color(0.2, 0.05, 0.35)` (dark purple haze)

---

### Task 7 — Ship Altitude Drop Shadow

**Files**: `runner_level.gd` (in `_setup_25d_space` pattern → new `_setup_illusion_depth_environment`),
`multiplayer_player.gd` (already has `player_shadow` logic for Map 2, extend it)

**Implementation for runner**:
```gdscript
func _setup_illusion_ship_shadow():
    if not has_node("Player") or not $Player.has_node("PlayerImage"):
        return
    player_shadow = Sprite2D.new()
    player_shadow.name = "PlayerAltitudeShadow"
    player_shadow.texture = $Player.get_node("PlayerImage").texture
    player_shadow.modulate = Color(0.01, 0.0, 0.05, 0.5)
    player_shadow.scale = Vector2(0.88, 0.55) # squashed = overhead view shadow
    player_shadow.position = Vector2(-18.0, 32.0) # offset forward & left
    player_shadow.z_index = -2
    $Player.add_child(player_shadow)
```

**Update in `_process`**:
```gdscript
if player_shadow and has_node("Player") and $Player.has_node("PlayerImage"):
    var p_img = $Player.get_node("PlayerImage")
    player_shadow.rotation = p_img.rotation * 0.4 # shadows tilt less than ship
    player_shadow.position = Vector2(-18.0 - ($Player.velocity.x * 0.015), 32.0)
```

---

### Task 8 — Ship Visual Banking (Runner Port)

**File**: `Scenes/player.gd`

**Why**: The multiplayer ship already banks when strafing. The solo runner ship (`player.gd`)
uses `PlayerImage` — the same banking logic must be added.

**Implementation** (in `player.gd` `_process`):
```gdscript
# In Sectors 7 & 8 only (check Global.current_sector_id)
if Global.current_sector_id in ["illusion_depth", "illusion_horizon"]:
    if has_node("PlayerImage"):
        var bank = clampf(velocity.x / 450.0, -1.0, 1.0)
        var p_img = $PlayerImage
        p_img.rotation = lerpf(p_img.rotation, bank * 0.28, delta * 10.0)
        var tx = 1.0 - abs(bank) * 0.16
        var pitch = (velocity.y / 450.0) * -0.06
        p_img.scale = p_img.scale.lerp(Vector2(tx, 1.0 + pitch), delta * 8.0)
```

---

### Task 9 — Virtual Horizon Tilt (Camera Perspective Offset)

**File**: `illusion_background.gd`

**Why**: The reference image has a very subtle feeling that the camera is slightly angled down —
not perfectly top-down. The galaxy band is diagonal. This is created by keeping the play area
perfectly flat but offsetting the background so its horizon vanishing point is near the top-center
of the screen, not in the middle.

**Implementation**: Position the background layers so the visually "richest" part of the nebula
(bright galaxy band) sits in the upper-center third of the screen. The lower portion is darker
(as if the "floor" is closer to camera). This is a pure background composition choice, no math needed —
just set the `band_angle` shader param correctly.

```gdscript
# In illusion_background.gd _ready():
var mat = bg_rect.material as ShaderMaterial
mat.set_shader_parameter("band_angle", 0.38)  # ~22° diagonal band
mat.set_shader_parameter("nebula_color_a", Color(0.45, 0.1, 0.65))  # Sector 8
mat.set_shader_parameter("nebula_color_b", Color(0.1, 0.55, 0.8))
```

---

### Task 10 — Foreground Large Debris Layer

**Files**: `runner_level.gd`, `arena_level.gd`

**Why**: Reference has 1–2 very large rocks in the foreground (bottom-right, bottom-left)
that are partially off-screen. These "foreground objects" are the strongest cue that the
camera is inside a 3D space and the scene has Z-depth extending in front of the camera.

**Implementation**: Spawn 2–3 "foreground debris" sprites at level start:
```gdscript
func _spawn_foreground_debris():
    for i in range(2):
        var fg = Sprite2D.new()
        var rng = RandomNumberGenerator.new()
        fg.texture = load("res://Graphics/PNG/Meteors/%d.png" % rng.randi_range(1, 4))
        # Large: 2.0–3.5x scale
        var sc = randf_range(2.0, 3.5)
        fg.scale = Vector2(sc, sc)
        fg.z_index = 15  # in front of player even
        # Position: anchored to screen edges, partially off-screen
        var side = [-1, 1][i]
        fg.global_position = Vector2(640 + side * randf_range(500.0, 750.0), randf_range(520.0, 680.0))
        fg.modulate = Color(0.6, 0.55, 0.5, 0.85)  # slightly darker = closer = less lit
        # Apply 3D shader with ZERO depth haze (closest possible)
        if asteroid_25d_shader:
            var mat = ShaderMaterial.new()
            mat.shader = asteroid_25d_shader
            mat.set_shader_parameter("depth_haze", 0.0)
            fg.material = mat
        add_child(fg)
        # Slow drift: foreground parallaxes most with player movement
        _register_foreground_parallax(fg, 0.04)
```

---

## 🎮 Final Visual Result Per Sector

### Sector 7 — ILLUSION NEXUS: Z-DEPTH
```
[Far background]   Procedural nebula — cyan/deep blue galaxy band, drifting slowly
[Layer 2]          Dim stardust particles moving at 60% parallax speed
[Far meteors]      Scale 0.25x, z_index -5, high depth_haze (0.65), slow speed
[Mid meteors]      Scale 0.6–0.8x, z_index 0, medium haze (0.3)
[Near meteors]     Scale 1.0–1.2x, z_index 5, zero haze, fast speed, large shadow
[Player]           z_index 10, casts squashed shadow below
[Foreground rocks] Scale 2.0–3.5x, z_index 15, darkened, partially off-screen
```

### Sector 8 — ILLUSION NEXUS: HORIZON
```
[Far background]   Same nebula but purple/magenta hues + Mode7 horizon warp shader
[Layers 1–2]       Same parallax stardust but tinted purple
[All meteors]      Depth-scaled as Sector 7 + purple rim glow on shader
[Background warp]  horizon_perspective.gdshader warps BG only (not meteors or player)
[Player]           Same shadow + banking
[Foreground rocks] Same as Sector 7
```

---

## 📂 Files To Create / Modify

| File | Action | Content |
|:-----|:-------|:--------|
| `Scenes/Endless/nebula_background.gdshader` | CREATE | Procedural nebula with galaxy band, star field |
| `Scenes/Endless/illusion_background.tscn` | CREATE | 3-layer parallax: ColorRect + 2× CPUParticles2D |
| `Scenes/Endless/illusion_background.gd` | CREATE | Parallax logic driven by Player velocity |
| `Scenes/Endless/runner_level.gd` | MODIFY | Tasks 3, 4, 5, 7, 8, 10 |
| `Scenes/Multiplayer/arena_level.gd` | MODIFY | Tasks 3, 4, 5, 7, 10 |
| `Scenes/Multiplayer/multiplayer_player.gd` | MODIFY | Task 7 shadow extension |
| `Scenes/player.gd` | MODIFY | Task 8 banking |
| `Scenes/Endless/asteroid_25d.gdshader` | MODIFY | Improve haze_color defaults |
