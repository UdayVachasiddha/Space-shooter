extends Area2D

signal clone_destroyed

@export var max_health: int = 40
var current_health: int = 40
var is_dying: bool = false
var is_shuffling: bool = false
var is_entering: bool = false
var time_passed: float = 0.0

var current_slot: int = 0
var boss_parent: Node2D = null
var reveal_timer: float = 0.0

var bullet_scene: PackedScene = preload("res://Scenes/Story/boss_bullet.tscn")
var popup_scene: PackedScene = preload("res://Scenes/score_popup.tscn")

@onready var left_wing = $LeftWing
@onready var right_wing = $RightWing
@onready var sprite_hull = $Hull
@onready var core_sprite = $ThermalCore
@onready var attack_timer = $AttackTimer
@onready var shoot_sound = $ShootSound
@onready var zap_sound = $ZapSound

func _ready():
	current_health = max_health
	collision_layer = 2
	collision_mask = 8 # Player lasers
	add_to_group("boss_clone")
	add_to_group("enemies")
	
	# Exactly identical initial appearance to real flagship
	modulate = Color.WHITE
	
	attack_timer.start(randf_range(1.6, 2.4))

func setup_initial(parent_boss: Node2D, slot_index: int, duration: float = 3.0):
	boss_parent = parent_boss
	current_slot = slot_index
	global_position = Vector2(boss_parent.FORMATION_X[current_slot], -220)
	
	if duration > 0.0:
		is_entering = true
		# Descend in unison with real boss from upper screen
		var tw = create_tween()
		tw.tween_property(self, "position:y", 175.0, duration).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.tween_callback(func(): is_entering = false)
	else:
		position.y = 175.0

func setup(parent_boss: Node2D, offset: Vector2):
	boss_parent = parent_boss
	global_position = parent_boss.global_position + offset

func reveal_glitch(duration: float = 3.5):
	reveal_timer = duration

func swoop_to_slot(new_slot: int, y_arc_offset: float, duration: float = 1.35):
	if not boss_parent or not is_instance_valid(boss_parent):
		return
	is_shuffling = true
	current_slot = new_slot
	var target_x = boss_parent.FORMATION_X[new_slot]
	var mid_y = 175.0 + y_arc_offset
	
	var tw = create_tween()
	tw.tween_property(self, "position:y", mid_y, duration * 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(self, "position:x", target_x, duration).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(self, "position:y", 175.0, duration * 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	tw.tween_callback(func():
		is_shuffling = false
	)

func _process(delta):
	if is_dying:
		return
		
	if boss_parent and is_instance_valid(boss_parent) and not boss_parent.is_active:
		return
		
	time_passed += delta
	
	# Follow assigned formation slot when not executing a criss-cross shuffle
	if not is_shuffling and not is_entering and boss_parent and is_instance_valid(boss_parent):
		var sway = sin(boss_parent.time_passed * boss_parent.move_frequency) * 35.0
		position.x = boss_parent.FORMATION_X[current_slot] + sway
		position.y = 175.0 + sin(time_passed * 2.0) * 8.0
	
	# When Holographic Decoy EMP resonance scan is active:
	# Clones visibly glitch and flicker with blue scanlines, exposing the illusion!
	if reveal_timer > 0.0:
		reveal_timer -= delta
		var scan_flicker = 0.55 + sin(time_passed * 26.0) * 0.35
		modulate = Color(0.7, 1.25, 1.85, scan_flicker)
		position.x += randf_range(-1.2, 1.2)
	else:
		# Perfectly identical color, opacity, and thermal core to real dreadnought
		modulate = Color.WHITE
		if core_sprite:
			core_sprite.modulate = Color.WHITE

func _on_attack_timer_timeout():
	if is_dying or not is_visible_in_tree():
		return
		
	if boss_parent and is_instance_valid(boss_parent) and not boss_parent.is_active:
		attack_timer.wait_time = 0.5
		attack_timer.start()
		return
		
	# Fire twin red laser bolts matching the flagship's cannons
	if shoot_sound:
		shoot_sound.pitch_scale = randf_range(0.95, 1.15)
		shoot_sound.play()
		
	var player = get_tree().get_first_node_in_group("player")
	var decoy = get_tree().get_first_node_in_group("decoy")
	var target_node = decoy if (decoy and is_instance_valid(decoy)) else player
	var target_pos = target_node.global_position if target_node else Vector2(global_position.x, 700)
	var dir = (target_pos - global_position).normalized()
	
	_spawn_bullet(global_position + Vector2(-60, 30), dir, 320.0)
	_spawn_bullet(global_position + Vector2(60, 30), dir, 320.0)
	
	attack_timer.wait_time = randf_range(1.8, 2.6)
	attack_timer.start()

func _spawn_bullet(pos: Vector2, dir: Vector2, spd: float):
	var b = bullet_scene.instantiate()
	b.position = pos
	get_parent().add_child(b)
	# Same color bullet as boss mothership
	b.setup(dir, spd, Color(1.0, 0.2, 0.3))

func _on_area_entered(area):
	if is_dying:
		return
	if area.is_in_group("lasers") or area.name.begins_with("laser") or area.collision_layer == 8:
		var hit_scene = preload("res://Scenes/laser_hit_effect.tscn")
		var spark = hit_scene.instantiate()
		spark.global_position = area.global_position
		get_parent().add_child(spark)
		spark.setup(Color(0.3, 1.8, 2.5), Vector2.DOWN)
		
		area.queue_free()
		take_damage(10)

func take_damage(amount: int):
	if is_dying:
		return
		
	current_health = maxi(current_health - amount, 0)
	
	# Popup indicating to player that this is an illusion (deals 0 real boss core damage)
	if popup_scene:
		var popup = popup_scene.instantiate()
		popup.global_position = global_position + Vector2(randf_range(-30, 30), randf_range(-20, 20))
		get_parent().add_child(popup)
		popup.setup("MIRAGE // 0 DMG", Color(0.25, 0.9, 1.0))
		
	# Brief holographic desync flicker on hit
	var tw = create_tween()
	modulate = Color(2.0, 2.5, 3.2, 0.6)
	var base_target_col = Color(0.7, 1.25, 1.85, 0.7) if reveal_timer > 0.0 else Color.WHITE
	tw.tween_property(self, "modulate", base_target_col, 0.12)
	
	if current_health <= 0:
		dissipate()

func dissipate():
	if is_dying:
		return
	is_dying = true
	attack_timer.stop()
	clone_destroyed.emit()
	
	if zap_sound:
		zap_sound.pitch_scale = randf_range(1.3, 1.7)
		zap_sound.play()
		
	# Dissolve with digital scanline glitch
	var tw = create_tween().set_parallel(true)
	tw.tween_property(self, "scale:y", 0.05, 0.3).set_trans(Tween.TRANS_QUAD)
	tw.tween_property(self, "scale:x", 1.8, 0.3)
	tw.tween_property(self, "modulate:a", 0.0, 0.3)
	
	await tw.finished
	queue_free()
