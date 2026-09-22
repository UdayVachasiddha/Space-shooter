extends Node2D

# ==============================================================================
# Pure Deep Space 2.5D Multi-Tier Parallax System
# ==============================================================================
# Tier 1 – Extreme Deep Void (z=-30): Pitch-black void + 240 micro-stars (0.012x parallax)
# Tier 2 – Deep Nebula Canvas (z=-25): Edge-to-edge seamless cosmic clouds (0.04x parallax)
# Tier 3 – Midground Celestials (z=-20): Luminous spiral galaxies & emission clusters (0.10x parallax)
# Tier 4 – Foreground Diamonds (z=-15): 28 brilliant diffraction-spiked stars (0.14x parallax)
# Tier 5 – Volumetric Stardust (z=-12): Radiant drifting particle motes (high velocity)
# ==============================================================================

@export var player_path: NodePath = ^"../Player"
var player: Node2D = null

# ── Nebula Canvas Layer ────────────────────────────────────────────────────────
@onready var nebula1: Sprite2D = $NebulaMidground/Nebula1
@onready var nebula2: Sprite2D = $NebulaMidground/Nebula2
const NEBULA_SCALE: float = 1.82
const NEBULA_ORIG_H: float = 1264.0
const NEBULA_TILE_H: float = NEBULA_ORIG_H * NEBULA_SCALE # 2300.48 px
var nebula_scroll_y: float = 0.0

# ── Midground Celestials ──────────────────────────────────────────────────────
@onready var celestials_container: Node2D = $MidgroundCelestials
@onready var galaxy1: Sprite2D = $MidgroundCelestials/GalaxySpiral
@onready var cluster1: Sprite2D = $MidgroundCelestials/CosmicCluster
@onready var galaxy2: Sprite2D = $MidgroundCelestials/GalaxySpiral2

# Midground celestial state trackers: [base_x, pos_y, speed_y, lat_factor, rot_speed, base_scale, pulse_speed]
var celestials_data: Array[Dictionary] = []

# ── Foreground Stardust ───────────────────────────────────────────────────────
@onready var stardust_particles: CPUParticles2D = $StarDustParticles

# ── Dynamic Parallax & Speed ──────────────────────────────────────────────────
var lateral_player_offset: float = 0.0
var target_lateral_offset: float = 0.0
var speed_mult: float = 1.0
var target_speed_mult: float = 1.0
var time_elapsed: float = 0.0

# ── Procedural Deep Starfield Data ───────────────────────────────────────────
const DEEP_STAR_COUNT: int = 240
var deep_star_pos: Array[Vector2] = []
var deep_star_size: Array[float] = []
var deep_star_alpha: Array[float] = []
var deep_star_speed: Array[float] = []
var deep_star_twinkle_freq: Array[float] = []
var deep_star_twinkle_phase: Array[float] = []

# ── Foreground Diamond Stars Data ─────────────────────────────────────────────
const DIAMOND_STAR_COUNT: int = 28
var diamond_star_pos: Array[Vector2] = []
var diamond_star_size: Array[float] = []
var diamond_star_color: Array[Color] = []
var diamond_star_spike_len: Array[float] = []

func _ready() -> void:
	if has_node(player_path):
		player = get_node(player_path)

	# Seed deep stars
	var rng := RandomNumberGenerator.new()
	rng.seed = 1337
	for i in range(DEEP_STAR_COUNT):
		deep_star_pos.append(Vector2(rng.randf_range(-100.0, 1380.0), rng.randf_range(-50.0, 770.0)))
		deep_star_size.append(rng.randf_range(0.6, 1.8))
		deep_star_alpha.append(rng.randf_range(0.25, 0.85))
		deep_star_speed.append(rng.randf_range(8.0, 18.0))
		deep_star_twinkle_freq.append(rng.randf_range(1.2, 3.2))
		deep_star_twinkle_phase.append(rng.randf_range(0.0, TAU))

	# Seed foreground brilliant diamond stars with diffraction spikes
	for i in range(DIAMOND_STAR_COUNT):
		diamond_star_pos.append(Vector2(rng.randf_range(20.0, 1260.0), rng.randf_range(-100.0, 820.0)))
		diamond_star_size.append(rng.randf_range(1.6, 2.8))
		diamond_star_spike_len.append(rng.randf_range(8.0, 16.0))
		# Alternating cosmic jewel tints: diamond white, electric cyan, luminous violet, pale gold
		var tint_choice: int = i % 4
		match tint_choice:
			0: diamond_star_color.append(Color(0.85, 0.95, 1.0))   # pure diamond white
			1: diamond_star_color.append(Color(0.40, 0.85, 1.0))   # electric cyan
			2: diamond_star_color.append(Color(0.85, 0.60, 1.0))   # luminous violet
			3: diamond_star_color.append(Color(1.0, 0.90, 0.65))   # warm stellar gold

	# Setup midground celestials data
	_init_celestials()

	# Init nebula position
	nebula_scroll_y = 0.0
	if nebula1:
		nebula1.scale = Vector2(NEBULA_SCALE, NEBULA_SCALE)
		nebula1.position = Vector2(640.0, NEBULA_TILE_H * 0.5)
	if nebula2:
		nebula2.scale = Vector2(NEBULA_SCALE, NEBULA_SCALE)
		nebula2.position = Vector2(640.0, -NEBULA_TILE_H * 0.5)

func _init_celestials() -> void:
	# Galaxy 1 (Spiral)
	if galaxy1:
		celestials_data.append({
			"node": galaxy1,
			"base_x": 380.0,
			"pos_y": 240.0,
			"speed_y": 52.0,
			"lat_factor": 0.09,
			"rot_speed": 0.035,
			"base_scale": 0.70,
			"pulse_speed": 1.6
		})

	# Cluster 1 (Cosmic Emission Nursery)
	if cluster1:
		celestials_data.append({
			"node": cluster1,
			"base_x": 920.0,
			"pos_y": -350.0,
			"speed_y": 64.0,
			"lat_factor": 0.11,
			"rot_speed": -0.025,
			"base_scale": 0.75,
			"pulse_speed": 2.1
		})

	# Galaxy 2 (Second Spiral, mirrored)
	if galaxy2:
		celestials_data.append({
			"node": galaxy2,
			"base_x": 580.0,
			"pos_y": -950.0,
			"speed_y": 46.0,
			"lat_factor": 0.08,
			"rot_speed": 0.05,
			"base_scale": 0.54,
			"pulse_speed": 1.9
		})

func _process(delta: float) -> void:
	time_elapsed += delta

	# Lateral offset smoothly tracks player
	if player and is_instance_valid(player):
		target_lateral_offset = (player.position.x - 640.0)
	else:
		if   Input.is_action_pressed("Left"):  target_lateral_offset = -240.0
		elif Input.is_action_pressed("Right"): target_lateral_offset =  240.0
		else:                                  target_lateral_offset =  0.0
	lateral_player_offset = lerpf(lateral_player_offset, target_lateral_offset, delta * 3.5)

	# Dynamic speed multiplier (Up = Boost, Down = Brake)
	if   Input.is_action_pressed("Up"):   target_speed_mult = 1.85
	elif Input.is_action_pressed("Down"): target_speed_mult = 0.55
	else:                                 target_speed_mult = 1.0
	speed_mult = lerpf(speed_mult, target_speed_mult, delta * 4.0)

	# Update stardust particles speed scale
	if stardust_particles:
		stardust_particles.speed_scale = speed_mult

	# ── Scroll Deep Nebula Midground (Edge-to-edge) ──────────────────────────
	nebula_scroll_y = fmod(nebula_scroll_y + 32.0 * speed_mult * delta, NEBULA_TILE_H)
	var nebula_x: float = 640.0 - lateral_player_offset * 0.04
	if nebula1:
		nebula1.position = Vector2(nebula_x, nebula_scroll_y + NEBULA_TILE_H * 0.5)
	if nebula2:
		nebula2.position = Vector2(nebula_x, nebula_scroll_y + NEBULA_TILE_H * 0.5 - NEBULA_TILE_H)

	# ── Update Midground Floating Celestials ─────────────────────────────────
	for c in celestials_data:
		var node: Sprite2D = c["node"]
		c["pos_y"] += c["speed_y"] * speed_mult * delta
		node.rotation += c["rot_speed"] * delta
		
		# Lateral parallax reaction
		var cur_x: float = c["base_x"] - lateral_player_offset * c["lat_factor"]
		node.position = Vector2(cur_x, c["pos_y"])

		# Subtle organic pulsation
		var pulse: float = 1.0 + 0.03 * sin(time_elapsed * c["pulse_speed"])
		node.scale = Vector2(c["base_scale"] * pulse, c["base_scale"] * pulse)

		# Wrap around when scrolling past bottom of screen
		if c["pos_y"] > 1150.0:
			c["pos_y"] = randf_range(-750.0, -450.0)
			c["base_x"] = randf_range(220.0, 1060.0)

	queue_redraw()

func _draw() -> void:
	# ── 1. Deep Distant Micro-Starfield (Slowest Parallax) ───────────────────
	for i in range(DEEP_STAR_COUNT):
		var base := deep_star_pos[i]
		var drift_y: float = fmod(base.y + deep_star_speed[i] * speed_mult * time_elapsed, 780.0) - 30.0
		var shift_x: float = fmod(base.x - lateral_player_offset * 0.015 + 1480.0, 1480.0) - 100.0
		var twinkle: float = 0.65 + 0.35 * sin(time_elapsed * deep_star_twinkle_freq[i] + deep_star_twinkle_phase[i])
		var alpha: float = deep_star_alpha[i] * twinkle
		var sz: float = deep_star_size[i]

		# Draw faint soft halo for slightly larger stars
		if sz > 1.3:
			draw_circle(Vector2(shift_x, drift_y), sz * 2.2, Color(0.45, 0.60, 0.95, alpha * 0.18))
		draw_circle(Vector2(shift_x, drift_y), sz, Color(0.92, 0.95, 1.0, alpha))

	# ── 2. Foreground Brilliant Diamond Stars with Diffraction Spikes ────────
	for i in range(DIAMOND_STAR_COUNT):
		var base := diamond_star_pos[i]
		var drift_y: float = fmod(base.y + 75.0 * speed_mult * time_elapsed, 860.0) - 70.0
		var shift_x: float = fmod(base.x - lateral_player_offset * 0.14 + 1400.0, 1400.0) - 60.0
		var pos := Vector2(shift_x, drift_y)
		var col: Color = diamond_star_color[i]
		var sz: float = diamond_star_size[i]
		var spike: float = diamond_star_spike_len[i]
		var pulse: float = 0.8 + 0.2 * sin(time_elapsed * 2.8 + float(i) * 1.3)

		# Outer chromatic halo
		draw_circle(pos, sz * 3.5, Color(col.r, col.g, col.b, 0.12 * pulse))
		# Inner bright core
		draw_circle(pos, sz, Color(1.0, 1.0, 1.0, 0.95))

		# 4-Point Cross Diffraction Spikes (Astronomical telescope flare)
		var spike_col := Color(col.r, col.g, col.b, 0.55 * pulse)
		var sp_len: float = spike * pulse
		draw_line(pos - Vector2(sp_len, 0.0), pos + Vector2(sp_len, 0.0), spike_col, 1.2)
		draw_line(pos - Vector2(0.0, sp_len), pos + Vector2(0.0, sp_len), spike_col, 1.2)
