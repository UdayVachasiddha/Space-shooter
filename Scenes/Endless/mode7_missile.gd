class_name Mode7Missile
extends Area2D

## Star Fox True 2.5D Mode-7 Missile
## Aimed with reticle crosshair, launched via Shift key.
## Dynamically scales down in true 3D perspective towards center / target.

var target_meteor: Node2D = null
var target_virtual_pos: Vector3 = Vector3.ZERO
var virtual_pos: Vector3 = Vector3.ZERO
var forward_speed_z: float = 1600.0
var base_scale: float = 1.25
var meteors_parent: Node = null
var is_detonated: bool = false
var lifetime_timer: float = 2.5

@onready var sprite: Sprite2D = $MissileSprite
@onready var trail_particles: CPUParticles2D = $EngineTrail
@onready var glow_sprite: Sprite2D = get_node_or_null("GlowSprite")

func setup(start_screen_pos: Vector2, aim_screen_pos: Vector2, locked_target: Node2D = null, meteors_node: Node = null) -> void:
	meteors_parent = meteors_node
	target_meteor = locked_target
	global_position = start_screen_pos
	
	# Start at player combat plane Z = 0.0
	virtual_pos = RadialProjection25D.screen_to_virtual(start_screen_pos, 0.0)
	
	if target_meteor != null and is_instance_valid(target_meteor) and "virtual_pos" in target_meteor:
		target_virtual_pos = target_meteor.virtual_pos
	else:
		# Project aim point into deep space (Z = 950.0)
		target_virtual_pos = RadialProjection25D.screen_to_virtual(aim_screen_pos, 950.0)

func _ready() -> void:
	add_to_group("lasers") # Compatible with laser interactions
	scale = Vector2(base_scale, base_scale)
	
	# Play launch ignition sound
	var sfx = AudioStreamPlayer.new()
	sfx.stream = preload("res://Audio/sfx_laser_super.wav") if ResourceLoader.exists("res://Audio/sfx_laser_super.wav") else preload("res://Audio/sfx_laser2.ogg")
	sfx.pitch_scale = randf_range(1.15, 1.3)
	sfx.volume_db = 1.0
	get_parent().add_child(sfx)
	sfx.play()
	sfx.finished.connect(sfx.queue_free)

func _process(delta: float) -> void:
	if is_detonated:
		return
		
	lifetime_timer -= delta
	if lifetime_timer <= 0.0:
		_detonate(null)
		return
		
	# 1. Advance along virtual depth axis towards horizon
	virtual_pos.z += forward_speed_z * delta
	
	# 2. Homing / steering towards target in 3D virtual coordinates
	var current_dest = target_virtual_pos
	if is_instance_valid(target_meteor) and target_meteor.visible and "virtual_pos" in target_meteor:
		current_dest = target_meteor.virtual_pos
		
	var steer_rate = delta * 12.0
	virtual_pos.x = lerpf(virtual_pos.x, current_dest.x, steer_rate)
	virtual_pos.y = lerpf(virtual_pos.y, current_dest.y, steer_rate)
	
	# 3. Project to 2D screen coordinate & dynamic scaling
	var prev_pos = global_position
	var proj = RadialProjection25D.project(virtual_pos)
	global_position = proj.screen_pos
	
	# DYNAMIC SCALING: Scales down towards vanishing center
	var s = clampf(proj.scale * base_scale, 0.12, 1.5)
	scale = Vector2(s, s)
	
	# Dynamic perspective fading & depth glow
	modulate.a = clampf(1.0 - (virtual_pos.z / (RadialProjection25D.Z_HORIZON * 1.1)), 0.35, 1.0)
	
	# 4. Orient towards screen velocity vector
	var delta_pos = global_position - prev_pos
	if delta_pos.length_squared() > 0.04:
		rotation = delta_pos.angle() + PI / 2.0
		
	# 5. Check depth collision with target or nearby meteors
	_check_depth_collisions()
	
	# Reached horizon boundary without impact
	if virtual_pos.z >= RadialProjection25D.Z_HORIZON:
		_detonate(null)

func _check_depth_collisions() -> void:
	if is_detonated:
		return
		
	# Check locked target first
	if is_instance_valid(target_meteor) and target_meteor.visible and target_meteor.has_method("explode"):
		if "virtual_pos" in target_meteor:
			var depth_delta = absf(virtual_pos.z - target_meteor.virtual_pos.z)
			if depth_delta <= 110.0:
				var screen_dist = global_position.distance_to(target_meteor.global_position)
				var hit_radius = (32.0 * scale.x) + (40.0 * (target_meteor.scale.x if "scale" in target_meteor else 1.0))
				if screen_dist <= hit_radius:
					_detonate(target_meteor)
					return

	# Proximity check against all active meteors
	if meteors_parent and is_instance_valid(meteors_parent):
		for m in meteors_parent.get_children():
			if not is_instance_valid(m) or not m.visible or not m.has_method("explode"):
				continue
			if "virtual_pos" in m and "is_radial_3d" in m and m.is_radial_3d:
				if RadialProjection25D.check_depth_collision(virtual_pos, 26.0, m.virtual_pos, 38.0, 95.0):
					_detonate(m)
					return

func _detonate(hit_meteor: Node2D) -> void:
	if is_detonated:
		return
	is_detonated = true
	
	if hit_meteor != null:
		# Explosion visual effect
		var expl_scene = preload("res://Scenes/explosion.tscn")
		if expl_scene:
			var expl = expl_scene.instantiate()
			expl.global_position = global_position
			expl.scale = scale * 1.6
			get_parent().add_child(expl)
			
		# Audio impact cue
		var boom = AudioStreamPlayer.new()
		boom.stream = preload("res://Audio/sfx_shieldDown.ogg")
		boom.pitch_scale = randf_range(1.1, 1.4)
		boom.volume_db = 3.0
		get_parent().add_child(boom)
		boom.play()
		boom.finished.connect(boom.queue_free)
		
		# Camera shake punch
		get_tree().call_group("camera", "add_trauma", 0.32)
		
		# Blast the meteor
		if is_instance_valid(hit_meteor) and hit_meteor.has_method("explode"):
			hit_meteor.explode()
			
	queue_free()
