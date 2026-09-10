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

var time_passed: float = 0.0
var base_x: float = 640.0
var move_amplitude: float = 160.0
var move_frequency: float = 0.8
var spiral_angle: float = 0.0

@onready var sprite_hull = $Hull
@onready var core_sprite = $ThermalCore
@onready var left_turret = $LeftTurretPos
@onready var right_turret = $RightTurretPos
@onready var center_turret = $CenterTurretPos
@onready var attack_timer = $AttackTimer
@onready var explosion_sound = $ExplosionSound
@onready var shoot_sound = $ShootSound
@onready var hit_sound = $HitSound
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
	
	# Dramatic sequential explosion sequence
	var tween = create_tween()
	for i in range(7):
		tween.tween_callback(func():
			if explosion_sound:
				explosion_sound.pitch_scale = randf_range(0.8, 1.4)
				explosion_sound.play()
			if debris_particles:
				debris_particles.position = Vector2(randf_range(-140, 140), randf_range(-40, 60))
				debris_particles.restart()
			get_tree().call_group("camera", "add_trauma", 0.35)
		)
		tween.tween_interval(0.18)
		
	tween.tween_callback(func():
		get_tree().call_group("camera", "add_trauma", 0.85)
		boss_defeated.emit()
	)
	tween.tween_property(self, "modulate:a", 0.0, 0.8)
	tween.tween_callback(queue_free)
