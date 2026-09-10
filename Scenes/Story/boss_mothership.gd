extends Area2D

signal health_changed(current: int, max_val: int)
signal boss_defeated
signal phase_changed(new_phase: int)

@export var max_health: int = 250
var current_health: int = 250
var phase: int = 1
var is_active: bool = false
var is_dying: bool = false
var is_invulnerable: bool = false

var bullet_scene: PackedScene = preload("res://Scenes/Story/boss_bullet.tscn")
var enemy_scene: PackedScene = preload("res://Scenes/enemy.tscn")
var explosion_scene: PackedScene = preload("res://Scenes/explosion.tscn")
var laser_hit_scene: PackedScene = preload("res://Scenes/laser_hit_effect.tscn")

var time_passed: float = 0.0
var base_x: float = 640.0
var move_amplitude: float = 160.0
var move_frequency: float = 0.8
var spiral_angle: float = 0.0

@onready var left_wing = $LeftWing
@onready var right_wing = $RightWing
@onready var sprite_hull = $Hull
@onready var core_sprite = $ThermalCore
@onready var left_turret = $LeftTurretPos
@onready var right_turret = $RightTurretPos
@onready var center_turret = $CenterTurretPos
@onready var attack_timer = $AttackTimer
@onready var explosion_sound = $ExplosionSound
@onready var shoot_sound = $ShootSound
@onready var hit_sound = $HitSound
@onready var boom_sound = get_node_or_null("BoomSound")
@onready var debris_particles = $DebrisParticles

func _ready():
	current_health = max_health
	collision_layer = 2
	collision_mask = 8 # Collides with player laser
	
	# Initial entry from above screen (stops at Y=175 for full clearance below boss health bar)
	position = Vector2(640, -220)
	var enter_tween = create_tween()
	enter_tween.tween_property(self, "position:y", 175.0, 3.0).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	enter_tween.tween_callback(func():
		is_active = true
		attack_timer.start(1.5)
	)

func _process(delta):
	if not is_active or is_dying:
		return
		
	time_passed += delta
	position.x = base_x + sin(time_passed * move_frequency) * move_amplitude
	
	# Phase 3 core rotation and pulse with radiant HDR thermal bloom
	if phase == 3 and core_sprite:
		core_sprite.rotation += delta * 3.0
		var pulse = (sin(time_passed * 8.0) + 1.0) * 0.5
		core_sprite.modulate = Color(3.5, 0.4 + pulse * 1.8, 0.2, 1.0)

func _on_attack_timer_timeout():
	if not is_active or is_dying:
		return
		
	match phase:
		1:
			_attack_phase_1()
			attack_timer.wait_time = randf_range(1.6, 2.2)
		2:
			_attack_phase_2()
			attack_timer.wait_time = randf_range(1.4, 2.0)
		3:
			_attack_phase_3()
			attack_timer.wait_time = randf_range(0.8, 1.4)
			
	attack_timer.start()

func _play_shoot_sfx(p: float = 1.0):
	if shoot_sound:
		shoot_sound.pitch_scale = p
		shoot_sound.play()

# Phase 1: Twin targeted turret bolts + 3-way spread
func _attack_phase_1():
	_play_shoot_sfx(0.9)
	var player = get_tree().get_first_node_in_group("player")
	var target_pos = player.global_position if player else Vector2(global_position.x, 700)
	
	# Twin laser fire
	_spawn_bullet(left_turret.global_position, (target_pos - left_turret.global_position).normalized(), 340.0)
	_spawn_bullet(right_turret.global_position, (target_pos - right_turret.global_position).normalized(), 340.0)
	
	# Center 3-way spread
	for angle_offset in [-0.25, 0.0, 0.25]:
		var dir = Vector2.DOWN.rotated(angle_offset)
		_spawn_bullet(center_turret.global_position, dir, 300.0, Color(1.0, 0.8, 0.2))

# Phase 2: 5-way spread fan + spawn scout drones
func _attack_phase_2():
	_play_shoot_sfx(1.1)
	
	for angle_offset in [-0.5, -0.25, 0.0, 0.25, 0.5]:
		var dir = Vector2.DOWN.rotated(angle_offset)
		_spawn_bullet(center_turret.global_position, dir, 360.0, Color(1.0, 0.3, 0.2))
	
	# Occasionally spawn scout drones
	if randf() < 0.4:
		var scout = enemy_scene.instantiate()
		scout.position = Vector2(global_position.x + randf_range(-180, 180), global_position.y + 40)
		get_parent().add_child(scout)

# Phase 3: Radial spiral bullet-hell
func _attack_phase_3():
	_play_shoot_sfx(1.3)
	var num_bullets = 8
	for i in range(num_bullets):
		var angle = spiral_angle + (i * (TAU / num_bullets))
		var dir = Vector2(cos(angle), sin(angle))
		_spawn_bullet(center_turret.global_position, dir, 330.0, Color(1.0, 0.1, 0.7))
	spiral_angle += 0.35

func _spawn_bullet(pos: Vector2, dir: Vector2, spd: float, col: Color = Color(1.0, 0.2, 0.3)):
	var b = bullet_scene.instantiate()
	b.position = pos
	get_parent().add_child(b)
	b.setup(dir, spd, col)

func _on_area_entered(area):
	if is_dying:
		return
	# Player laser contact
	if area.is_in_group("lasers") or area.name.begins_with("laser") or area.collision_layer == 8:
		var hit_color = Color(0.4, 1.8, 3.2)
		if "laser_modulate" in area:
			hit_color = area.laser_modulate
		var hit_scene = preload("res://Scenes/laser_hit_effect.tscn")
		var spark = hit_scene.instantiate()
		spark.global_position = area.global_position
		get_parent().add_child(spark)
		spark.setup(hit_color, Vector2.DOWN)
		
		area.queue_free()
		take_damage(10)

func take_damage(amount: int):
	if not is_active or is_dying or is_invulnerable:
		return
		
	current_health = maxi(current_health - amount, 0)
	health_changed.emit(current_health, max_health)
	
	# Flash effect
	if hit_sound:
		hit_sound.pitch_scale = randf_range(0.9, 1.1)
		hit_sound.play()
	_flash_white()
	
	# Phase checking
	var hp_ratio = float(current_health) / float(max_health)
	if hp_ratio <= 0.65 and phase == 1:
		_transition_to_phase(2)
	elif hp_ratio <= 0.30 and phase == 2:
		_transition_to_phase(3)
		
	if current_health <= 0:
		_die()

func _flash_white():
	modulate = Color(2.5, 2.5, 2.5)
	var t = create_tween()
	t.tween_property(self, "modulate", Color.WHITE, 0.08)

func _transition_to_phase(next_phase: int):
	phase = next_phase
	phase_changed.emit(phase)
	is_invulnerable = true
	
	# Minor phase-shift shockwave
	if explosion_sound:
		explosion_sound.pitch_scale = 1.3
		explosion_sound.play()
	get_tree().call_group("camera", "add_trauma", 0.4)
	
	if phase == 3 and core_sprite:
		core_sprite.show()
		
	await get_tree().create_timer(0.4).timeout
	is_invulnerable = false

func explode():
	# Responds to EMP bomb: massive damage
	take_damage(40)

func _die():
	if is_dying:
		return
	is_dying = true
	is_active = false
	attack_timer.stop()
	
	# Disable collision immediately so player is safe
	$CollisionShape2D.set_deferred("disabled", true)
	
	# Clear active enemy bullets and scout drones around the boss
	for b in get_tree().get_nodes_in_group("enemy_projectiles"):
		b.queue_free()
	for e in get_tree().get_nodes_in_group("enemies"):
		if e != self and e.has_method("explode"):
			e.explode()

	# Lock player controls during the destruction spectacle so they can watch in awe
	var player = get_tree().get_first_node_in_group("player")
	if player and player.has_method("set_control_enabled"):
		player.set_control_enabled(false)

	# Execute cinematic multi-stage destruction
	_execute_destruction_sequence()

func _execute_destruction_sequence():
	var tween = create_tween()
	
	# --- STAGE 1: CATASTROPHIC CORE MELTDOWN & HULL JITTER (0.0s - 1.2s) ---
	core_sprite.show()
	
	# Rapid hull shudder and electrical arcing
	for step in range(8):
		tween.tween_callback(func():
			var jitter = Vector2(randf_range(-6.0, 6.0), randf_range(-4.0, 4.0))
			sprite_hull.position = Vector2(0, 10) + jitter
			if left_wing: left_wing.position = Vector2(-150, -10) + jitter * 0.8
			if right_wing: right_wing.position = Vector2(150, -10) + jitter * 0.8
			
			# Arc sparks popping across hull
			var spark_pos = global_position + Vector2(randf_range(-140, 140), randf_range(-50, 50))
			var spark = laser_hit_scene.instantiate()
			spark.global_position = spark_pos
			get_parent().add_child(spark)
			spark.setup(Color(0.2, 1.8, 3.5), Vector2.UP)
			
			if explosion_sound:
				explosion_sound.pitch_scale = randf_range(1.2, 1.8)
				explosion_sound.play()
				
			get_tree().call_group("camera", "add_trauma", 0.35)
		)
		tween.parallel().tween_property(core_sprite, "scale", Vector2(1.3, 1.3), 0.12)
		tween.parallel().tween_property(core_sprite, "modulate", Color(5.0, 0.8, 3.0, 1.0), 0.12)
		tween.tween_interval(0.12)
		tween.parallel().tween_property(core_sprite, "scale", Vector2(0.9, 0.9), 0.08)
		tween.parallel().tween_property(core_sprite, "modulate", Color(3.0, 0.3, 1.0, 1.0), 0.08)
	
	# --- STAGE 2: CASCADING STRUCTURAL RUPTURES & WING DETACHMENT (1.2s - 2.6s) ---
	# Left Wing Detonation
	tween.tween_callback(func():
		_trigger_wing_detonation(true)
		if boom_sound:
			boom_sound.pitch_scale = randf_range(1.1, 1.3)
			boom_sound.play()
		get_tree().call_group("camera", "add_trauma", 0.6)
	)
	tween.tween_interval(0.35)
	
	# Right Wing Detonation
	tween.tween_callback(func():
		_trigger_wing_detonation(false)
		if boom_sound:
			boom_sound.pitch_scale = randf_range(0.95, 1.15)
			boom_sound.play()
		get_tree().call_group("camera", "add_trauma", 0.65)
	)
	tween.tween_interval(0.35)
	
	# Central Turret Platform Rupture
	tween.tween_callback(func():
		var exp_node = explosion_scene.instantiate()
		exp_node.explosion_position = global_position + Vector2(0, 40)
		get_parent().add_child(exp_node)
		get_tree().call_group("camera", "add_trauma", 0.75)
		
		# Brief dramatic slow-motion bullet-time
		Engine.time_scale = 0.35
	)
	tween.tween_interval(0.4)
	
	# --- STAGE 3: CORE SUPERNOVA & FULL EMP DETONATION (2.6s - 3.8s) ---
	# Restore normal time scale right before supernova
	tween.tween_callback(func():
		Engine.time_scale = 1.0
	)
	# Implosion shrink
	tween.parallel().tween_property(core_sprite, "scale", Vector2(0.3, 0.3), 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	tween.parallel().tween_property(core_sprite, "modulate", Color(6.0, 6.0, 6.0, 1.0), 0.25)
	tween.tween_interval(0.25)
	
	# SUPERNOVA DETONATION
	tween.tween_callback(func():
		var grand_exp = explosion_scene.instantiate()
		grand_exp.explosion_position = global_position
		get_parent().add_child(grand_exp)
		
		var post_proc = get_parent().get_node_or_null("PostProcessingOverlay")
		if post_proc and post_proc.has_method("trigger_emp_shockwave"):
			post_proc.trigger_emp_shockwave(global_position, 1.0)
			
		if boom_sound:
			boom_sound.pitch_scale = 0.65
			boom_sound.play()
			
		get_tree().call_group("camera", "add_trauma", 1.0)
		
		# Core vanishes into blinding flash
		core_sprite.hide()
		sprite_hull.modulate = Color(4.0, 3.0, 1.5, 1.0)
		
		if debris_particles:
			debris_particles.amount = 80
			debris_particles.lifetime = 1.4
			debris_particles.initial_velocity_max = 500.0
			debris_particles.restart()
	)
	
	# Hull shattering & burning dispersion
	tween.parallel().tween_property(sprite_hull, "scale", Vector2(4.2, 3.4), 0.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(sprite_hull, "modulate", Color(0.1, 1.0, 0.5, 0.0), 0.9).set_trans(Tween.TRANS_SINE)
	
	# --- STAGE 4: DIGITAL MATRIX CODE DISSOLUTION (3.8s - 4.6s) ---
	tween.tween_callback(func():
		var glitch = get_parent().get_node_or_null("GlitchOverlay")
		if glitch:
			glitch.flash_glitch(1.0, 0.6)
			glitch.set_matrix_mode(true)
	)
	tween.tween_interval(0.8)
	
	# Final handoff to story_level
	tween.tween_callback(func():
		boss_defeated.emit()
		queue_free()
	)

func _trigger_wing_detonation(is_left: bool):
	var wing = left_wing if is_left else right_wing
	if not wing:
		return
		
	# Local explosion at wing root
	var exp_pos = wing.global_position
	var spark = laser_hit_scene.instantiate()
	spark.global_position = exp_pos
	get_parent().add_child(spark)
	spark.setup(Color(3.0, 1.2, 0.2), Vector2.UP)
	
	# Wing snaps off and tumbles away with rotation and drift
	var wing_tween = create_tween()
	var drift_dir = Vector2(-180, randf_range(-100, -20)) if is_left else Vector2(180, randf_range(-100, -20))
	var rot_speed = -6.0 if is_left else 6.0
	
	wing_tween.parallel().tween_property(wing, "position", wing.position + drift_dir, 1.8).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	wing_tween.parallel().tween_property(wing, "rotation", rot_speed, 1.8)
	wing_tween.parallel().tween_property(wing, "modulate", Color(0.2, 0.2, 0.2, 0.0), 1.8)
