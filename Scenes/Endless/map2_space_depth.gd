extends Node2D

# 2.5D Space Station Trench Depth Engine:
# Implements 3 distinct depth planes:
# 1. Background (z = -35): Deep starry cosmos and atmospheric haze fading into low-contrast darkness
# 2. Midground (z = -20): Sci-fi mechanical platforms and trench walls with planar volume & 3D thickness
# 3. Foreground (z = -5): Sharp high-contrast framing conduits and overhead scaffolding with strong parallax

@export var player_path: NodePath = ^"../Player"
var player: Node2D = null

# Midground trench loop
@onready var trench1: Sprite2D = $TrenchMidground/Trench1
@onready var trench2: Sprite2D = $TrenchMidground/Trench2
const TILE_H: float = 768.0
var scroll_y: float = 0.0

# Foreground framing
@onready var fg_framing: Sprite2D = $ForegroundFraming/FramingLayer

# Ambient trench elements
@onready var ambient_debris: Node2D = $AmbientDebris
@onready var trench_particles: CPUParticles2D = $TrenchDustParticles

var lateral_player_offset: float = 0.0
var target_lateral_offset: float = 0.0
var speed_mult: float = 1.0
var target_speed_mult: float = 1.0
var time_elapsed: float = 0.0

func _ready():
	if has_node(player_path):
		player = get_node(player_path)
		
	scroll_y = 0.0
	if trench1: trench1.position = Vector2(640, 384)
	if trench2: trench2.position = Vector2(640, 384 + TILE_H)
	
	_spawn_ambient_debris()

func _process(delta):
	time_elapsed += delta
	
	# Lateral parallax offset tracking from player position
	if player and is_instance_valid(player):
		target_lateral_offset = (player.position.x - 640.0)
	else:
		var move_l = Input.is_action_pressed("Left")
		var move_r = Input.is_action_pressed("Right")
		if move_l: target_lateral_offset = -220.0
		elif move_r: target_lateral_offset = 220.0
		else: target_lateral_offset = 0.0
		
	lateral_player_offset = lerpf(lateral_player_offset, target_lateral_offset, delta * 3.5)
	
	# Vertical speed acceleration from controls
	if Input.is_action_pressed("Up"):
		target_speed_mult = 1.8
	elif Input.is_action_pressed("Down"):
		target_speed_mult = 0.6
	else:
		target_speed_mult = 1.0
	speed_mult = lerpf(speed_mult, target_speed_mult, delta * 4.0)
	
	# 1. Scroll Midground Trench (Speed: 55 px/s, parallax factor: -lateral * 0.08)
	var scroll_step = 55.0 * speed_mult * delta
	scroll_y = fmod(scroll_y + scroll_step, TILE_H)
	var mid_offset_x = -lateral_player_offset * 0.08
	if trench1 and trench2:
		trench1.position = Vector2(640.0 + mid_offset_x, scroll_y)
		trench2.position = Vector2(640.0 + mid_offset_x, scroll_y - TILE_H)
		
	# 2. Foreground High-Contrast Framing (Heightened Parallax: -lateral * 0.22)
	if fg_framing:
		var fg_offset_x = -lateral_player_offset * 0.22
		fg_framing.position = Vector2(640.0 + fg_offset_x, 384.0)
		
	# 3. Ambient Micro-Debris tumbling in trench channel
	_process_ambient_debris(delta)
	
	# 4. Trench dust motes adaptation
	if trench_particles:
		trench_particles.speed_scale = speed_mult * 1.2
		trench_particles.position.x = 640.0 - lateral_player_offset * 0.3

func _spawn_ambient_debris():
	if not ambient_debris: return
	for i in range(5):
		var debris = Sprite2D.new()
		var meteor_num = (i % 4) + 1
		debris.texture = load("res://Graphics/PNG/Meteors/%d.png" % meteor_num)
		var s = randf_range(0.18, 0.32)
		debris.scale = Vector2(s, s)
		# Tonal depth separation: darkened to blend with trench depth
		debris.modulate = Color(0.4, 0.45, 0.6, randf_range(0.35, 0.6))
		debris.position = Vector2(randf_range(280.0, 1000.0), randf_range(-100.0, 720.0))
		debris.set_meta("speed_y", randf_range(80.0, 140.0))
		debris.set_meta("rot_spd", randf_range(-35.0, 35.0))
		ambient_debris.add_child(debris)

func _process_ambient_debris(delta: float):
	if not ambient_debris: return
	for d in ambient_debris.get_children():
		var spd = d.get_meta("speed_y", 100.0) * speed_mult
		var rot = d.get_meta("rot_spd", 20.0)
		d.position.y += spd * delta
		d.position.x -= lateral_player_offset * 0.15 * delta
		d.rotation_degrees += rot * delta
		if d.position.y > 780.0:
			d.position.y = -60.0
			d.position.x = randf_range(260.0, 1020.0)
