extends Node2D

var meteor_scene: PackedScene = preload("res://Scenes/meteor.tscn")
var ghost_meteor_scene: PackedScene = preload("res://Scenes/Endless/ghost_meteor.tscn")
var fake_meteor_scene: PackedScene = preload("res://Scenes/Endless/fake_meteor.tscn")
var ghost_ship_scene: PackedScene = preload("res://Scenes/Endless/ghost_ship.tscn")
var laser_scene: PackedScene = preload("res://Scenes/laser.tscn")
var enemy_scene: PackedScene = preload("res://Scenes/enemy.tscn")
var popup_scene: PackedScene = preload("res://Scenes/score_popup.tscn")
var powerup_scenes: Array[PackedScene] = [
	preload("res://Scenes/powerup.tscn"),
	preload("res://Scenes/health_powerup.tscn"), 
	preload("res://Scenes/bomb_powerup.tscn"),
	preload("res://Scenes/rapid_powerup.tscn"),
	preload("res://Scenes/spread_powerup.tscn")
]
var explosion_scene: PackedScene = preload("res://Scenes/explosion.tscn")
var player_death_scene: PackedScene = preload("res://Scenes/player_death_effect.tscn")

var health: float = 100.0
var max_health: float = 100.0
var is_revive_pending: bool = false
var combo_count: int = 0
var combo_timer: float = 0.0
const COMBO_TIMEOUT: float = 1.6

var is_ghost_active: bool = false
var active_ghost: CharacterBody2D = null

@onready var player = $Player
@onready var meteors_container = $Meteors
@onready var lasers_container = $Lasers
@onready var ghost_status_banner = $HUD/GhostStatusBanner
@onready var ghost_status_label = $HUD/GhostStatusBanner/Label

func _ready():
	Engine.time_scale = 1.0
	Global.reset_run_economy()
	Global.is_story_mode = false
	Global.is_chaos_mode = false
	Global.current_endless_map = "map3_ghost"
	Global.score = 0
	
	max_health = Global.get_effective_max_health()
	health = max_health
	get_tree().call_group('ui', '_set_health', health)
	get_tree().call_group('ui', '_update_score', 0)
	
	Global.set_current_sector("void")
	if has_node("SpaceBackground"):
		$SpaceBackground.set_sector_instant("void")
		
	if $Music and not $Music.finished.is_connected($Music.play):
		$Music.finished.connect($Music.play)
	if $Music:
		$Music.play()
		
	ghost_status_banner.hide()
	_show_map_intro()

func _show_map_intro():
	if has_node("MapBanner"):
		$MapBanner.show()
		$MapBanner.modulate.a = 0.0
		var t = create_tween()
		t.tween_property($MapBanner, "modulate:a", 1.0, 0.4)
		t.tween_interval(3.0)
		t.tween_property($MapBanner, "modulate:a", 0.0, 0.5)
		t.tween_callback($MapBanner.hide)

func _process(delta):
	if combo_timer > 0.0:
		combo_timer -= delta
		if combo_timer <= 0.0:
			combo_count = 0
			
	# Keep original craft in untargetable illusion state while ghost is active
	if is_ghost_active and player:
		player.modulate.a = 0.42 + sin(Time.get_ticks_msec() * 0.008) * 0.08
		player.is_invulnerable = true
		
	# Update neural Quantum Tether between original body and Ghost avatar
	if has_node("QuantumTether"):
		var tether: Line2D = $QuantumTether
		if is_ghost_active and active_ghost and is_instance_valid(active_ghost) and player:
			tether.visible = true
			tether.points = PackedVector2Array([player.global_position, active_ghost.global_position])
			var pulse = 0.55 + sin(Time.get_ticks_msec() * 0.018) * 0.35
			tether.default_color = Color(1.8, 0.4, 3.2, pulse)
		else:
			tether.visible = false

func _on_meteor_timer_timeout():
	var roll = randf()
	if roll < 0.22 and not is_ghost_active:
		# Spawn Ghost Meteor Trigger
		var gm = ghost_meteor_scene.instantiate()
		meteors_container.add_child(gm)
		gm.ghost_trigger.connect(_on_ghost_trigger_hit)
	elif roll < 0.55:
		# Spawn Fake / Illusory Hazard (deals 0 damage)
		var fm = fake_meteor_scene.instantiate()
		meteors_container.add_child(fm)
	else:
		# Spawn Standard Physical Meteor
		var meteor = meteor_scene.instantiate()
		meteor.speed = meteor.speed + mini(int(Global.score * 0.08), 160)
		meteors_container.add_child(meteor)
		meteor.connect("collision", _on_meteor_collision)

func _on_ghost_trigger_hit(pos: Vector2):
	if is_ghost_active:
		return
	_activate_ghost_shift(pos)

func _activate_ghost_shift(pos: Vector2):
	is_ghost_active = true
	
	# Control Shift: Relinquish original player input
	player.set_control_enabled(false)
	player.is_invulnerable = true
	player.modulate = Color(0.7, 0.8, 1.2, 0.45)
	
	# Instantiate Ghost Ship
	active_ghost = ghost_ship_scene.instantiate()
	active_ghost.global_position = pos + Vector2(0, -30)
	add_child(active_ghost)
	
	# Connect Ghost signals
	active_ghost.laser.connect(_on_ghost_laser)
	active_ghost.powerup_displaced.connect(_on_ghost_powerup_displaced)
	active_ghost.ghost_damaged.connect(_on_ghost_damaged)
	active_ghost.ghost_destroyed.connect(_on_ghost_destroyed)
	
	# Show Ghost Status HUD
	ghost_status_banner.show()
	ghost_status_label.text = "[ GHOST SHIFT ACTIVE // CONTROL TRANSFERRED ]"
	
	trigger_camera_shake(0.4)
	var popup = popup_scene.instantiate()
	popup.global_position = pos
	add_child(popup)
	popup.setup("GHOST SHIFT ACTIVE!", Color(1.8, 0.5, 3.2))

func _on_ghost_laser(pos, custom_color, dir):
	var laser = laser_scene.instantiate()
	laser.laser_modulate = custom_color
	laser.direction = dir
	laser.position = pos
	lasers_container.add_child(laser)

func _on_ghost_powerup_displaced(powerup_type: int):
	# The ghost collects the powerup, but the ORIGINAL body utilizes the abilities!
	if player and is_instance_valid(player):
		player.collect_powerup(powerup_type)
		
	var popup = popup_scene.instantiate()
	if active_ghost:
		popup.global_position = active_ghost.global_position + Vector2(0, -36)
	add_child(popup)
	popup.setup("DISPLACED ➔ ORIGINAL CRAFT!", Color(0.2, 1.8, 1.2))

func _on_ghost_damaged(amount: float):
	trigger_camera_shake(0.45)
	var popup = popup_scene.instantiate()
	if active_ghost:
		popup.global_position = active_ghost.global_position + Vector2(0, -28)
	add_child(popup)
	popup.setup("GHOST -%d HP" % int(amount), Color(1.8, 0.3, 0.5))

func _on_ghost_destroyed():
	is_ghost_active = false
	active_ghost = null
	
	# Snap control back to original ship
	if player and is_instance_valid(player):
		player.set_control_enabled(true)
		player.is_invulnerable = false
		player.modulate = Color(1, 1, 1, 1)
		
		# Feedback penalty: 25% hull loss on ghost rupture
		health = maxf(10.0, health - 25.0)
		get_tree().call_group('ui', '_set_health', health)
		
	ghost_status_banner.hide()
	trigger_camera_shake(0.6)
	
	var popup = popup_scene.instantiate()
	popup.global_position = player.global_position + Vector2(0, -32)
	add_child(popup)
	popup.setup("CONTROL RESYNCED", Color(1.0, 0.8, 0.2))

func _on_meteor_collision():
	# If ghost is active, original ship is in untargetable illusion state!
	if is_ghost_active:
		return
		
	if is_revive_pending or player.is_invulnerable:
		return
		
	if player.has_shield:
		player.break_shield()
		trigger_camera_shake(0.35)
		if has_node("PostProcessingOverlay"):
			$PostProcessingOverlay.trigger_hit_flash(0.45, 0.14)
		hit_stop(0.04)
	else:
		var dmg = Global.get_effective_meteor_damage()
		health = maxf(0.0, health - dmg)
		get_tree().call_group('ui', '_set_health', health)
		trigger_camera_shake(0.55)
		
		var popup = popup_scene.instantiate()
		popup.global_position = player.global_position + Vector2(randf_range(-16.0, 16.0), -32.0)
		add_child(popup)
		popup.setup("-%d%%" % int(round(dmg)), Color(1.0, 0.25, 0.25))
		
		if has_node("PostProcessingOverlay"):
			$PostProcessingOverlay.trigger_hit_flash(0.85, 0.22)
			if health <= 30.0 and health > 0.0:
				$PostProcessingOverlay.set_critical_hull(true)
				
		if health <= 0.0:
			_execute_player_death()
			return
			
		hit_stop(0.06)
		player.play_collision_sound()

func _on_enemy_timer_timeout():
	var enemy = enemy_scene.instantiate()
	add_child(enemy)
	$EnemyTimer.wait_time = clampf(7.0 - (Global.score * 0.002), 4.0, 7.0)

func _on_powerup_timer_timeout():
	var random_powerup_scene = powerup_scenes.pick_random()
	var powerup = random_powerup_scene.instantiate()
	add_child(powerup)
	var width = ProjectSettings.get_setting("display/window/size/viewport_width")
	powerup.position = Vector2(randi_range(60, width - 60), -25)

func register_kill(pos: Vector2, base_points: int, _kill_type: String):
	combo_timer = COMBO_TIMEOUT
	combo_count = mini(combo_count + 1, 6)
	var awarded_points = base_points * combo_count
	Global.score += awarded_points
	Global.save_map_highscore("map3_ghost", Global.score)
	get_tree().call_group('ui', '_update_score', Global.score)
	
	var popup = popup_scene.instantiate()
	popup.global_position = pos
	add_child(popup)
	var popup_text = "+%d" % awarded_points
	if combo_count > 1:
		popup_text = "+%d (x%d!)" % [awarded_points, combo_count]
	popup.setup(popup_text, Color(0.8, 0.4, 1.0))

func trigger_camera_shake(trauma_amount: float):
	get_tree().call_group("camera", "add_trauma", trauma_amount)

func hit_stop(duration: float = 0.05):
	Engine.time_scale = 0.05
	await get_tree().create_timer(duration, true, false, true).timeout
	Engine.time_scale = 1.0

func _execute_player_death():
	Global.save_map_highscore("map3_ghost", Global.score)
	Engine.time_scale = 1.0
	if has_node("PostProcessingOverlay"):
		$PostProcessingOverlay.set_critical_hull(false)
	if player and player.has_method("set_control_enabled"):
		player.set_control_enabled(false)
	player.set_physics_process(false)
	player.hide()
	
	var death_effect = player_death_scene.instantiate()
	death_effect.global_position = player.global_position
	add_child(death_effect)
	death_effect.play_death()
	death_effect.death_finished.connect(func():
		get_tree().change_scene_to_file.call_deferred("res://Scenes/control.tscn")
	, CONNECT_ONE_SHOT)

func _on_player_laser(pos, custom_color = Color(1, 1, 1), dir = Vector2.UP):
	var laser = laser_scene.instantiate()
	laser.laser_modulate = custom_color
	laser.direction = dir
	laser.position = pos
	lasers_container.add_child(laser)
