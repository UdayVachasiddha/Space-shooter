extends Node2D

var meteor_scene: PackedScene = preload("res://Scenes/meteor.tscn")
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
var revive_modal_scene: PackedScene = preload("res://Scenes/revive_modal.tscn")
var active_revive_modal: Node = null

var health: float = 100.0
var max_health: float = 100.0
var is_revive_pending: bool = false
var combo_count: int = 0
var combo_timer: float = 0.0
const COMBO_TIMEOUT: float = 1.6

var current_map_data: Dictionary = {}
var map_speed_multiplier: float = 0.5
var map_wait_time: float = 0.65

func _ready():
	Engine.time_scale = 1.0
	Global.is_runner_mode = true
	Global.is_story_mode = false
	Global.last_played_scene = "res://Scenes/Endless/runner_level.tscn"
	Global.reset_run_economy()
	
	current_map_data = RunnerMapData.get_map(Global.selected_runner_map)
	map_speed_multiplier = current_map_data.get("speed_mult", 0.5)
	map_wait_time = current_map_data.get("spawn_wait", 0.6)
	
	var sec_key = current_map_data.get("key", "debris")
	Global.set_current_sector(sec_key)
	
	max_health = Global.get_effective_max_health()
	health = max_health
	get_tree().call_group('ui', '_set_health', health)
	
	if has_node("SpaceBackground"):
		$SpaceBackground.set_sector_instant(sec_key)
	
	if has_node("MeteorTimer"):
		$MeteorTimer.wait_time = map_wait_time
		$MeteorTimer.start()
		
	if has_node("EnemyTimer"):
		$EnemyTimer.start()
		
	if has_node("Music"):
		if not $Music.finished.is_connected($Music.play):
			$Music.finished.connect($Music.play)
		$Music.play()
		
	# Display map intro badge on UI
	if has_node("UI"):
		var map_name = current_map_data.get("name", "RUNNER")
		var map_code = current_map_data.get("code", "MAP 01")
		get_tree().call_group("ui", "show_warp_announcement", sec_key)

func _process(delta):
	if combo_timer > 0.0:
		combo_timer -= delta
		if combo_timer <= 0.0:
			combo_count = 0

func _on_meteor_timer_timeout():
	var meteor = meteor_scene.instantiate()
	var base_speed = meteor.get("speed")
	if base_speed == null or base_speed == 0:
		base_speed = randi_range(200, 480)
		
	var final_speed = int(base_speed * map_speed_multiplier) + int(min(Global.score * 0.04, 100))
	meteor.set("speed", final_speed)
	
	if has_node("Meteors"):
		$Meteors.add_child(meteor)
	else:
		add_child(meteor)
		
	if not meteor.is_connected("collision", _on_meteor_collision):
		meteor.connect("collision", _on_meteor_collision)

func _on_enemy_timer_timeout():
	var enemy = enemy_scene.instantiate()
	add_child(enemy)
	if has_node("EnemyTimer"):
		$EnemyTimer.wait_time = clampf(9.0 - (Global.score * 0.001), 5.5, 9.0)
		$EnemyTimer.start()

func register_kill(pos: Vector2, base_points: int, _kill_type: String):
	combo_timer = COMBO_TIMEOUT
	var max_combo = 8
	combo_count = mini(combo_count + 1, max_combo)
	
	var awarded_points = base_points * combo_count
	Global.score += awarded_points
	get_tree().call_group('ui', '_update_score', Global.score)
	
	var popup = popup_scene.instantiate()
	popup.global_position = pos
	add_child(popup)
	
	var popup_text = "+%d" % awarded_points
	var popup_color = Color(1.0, 0.9, 0.2)
	if combo_count > 1:
		popup_text = "+%d (x%d!)" % [awarded_points, combo_count]
		popup_color = Color(1.0, 0.5, 0.1)
	if combo_count >= 4:
		popup_color = Color(1.0, 0.2, 0.8)
		
	popup.setup(popup_text, popup_color)

func trigger_camera_shake(trauma_amount: float):
	get_tree().call_group("camera", "add_trauma", trauma_amount)

func hit_stop(duration: float = 0.05):
	Engine.time_scale = 0.05
	await get_tree().create_timer(duration, true, false, true).timeout
	Engine.time_scale = 1.0

func _on_meteor_collision():
	if is_revive_pending or $Player.is_invulnerable:
		return
		
	if $Player.has_shield:
		$Player.break_shield()
		trigger_camera_shake(0.4)
		hit_stop(0.04)
		return
		
	var dmg_reduction = Global.get_equipped_ship_data().get("damage_reduction", 0.0)
	var raw_damage = 34.0
	var final_dmg = raw_damage * (1.0 - dmg_reduction)
	health -= final_dmg
	
	get_tree().call_group('ui', '_set_health', health)
	trigger_camera_shake(0.65)
	hit_stop(0.05)
	
	if has_node("PostProcessingOverlay"):
		$PostProcessingOverlay.trigger_damage_flash(0.4)
		if health <= 35.0:
			$PostProcessingOverlay.set_critical_hull(true)
			
	if health <= 0:
		if Global.can_prompt_revive() and not is_revive_pending:
			_prompt_revive()
		else:
			_execute_player_death()
	else:
		$Player.play_collision_sound()

func _prompt_revive():
	is_revive_pending = true
	active_revive_modal = revive_modal_scene.instantiate()
	add_child(active_revive_modal)
	active_revive_modal.revive_accepted.connect(_on_revive_accepted)
	active_revive_modal.revive_declined.connect(_on_revive_declined)
	active_revive_modal.show_revive_prompt()

func _on_revive_accepted():
	is_revive_pending = false
	active_revive_modal = null
	health = max_health
	get_tree().call_group('ui', '_set_health', health)
	if has_node("PostProcessingOverlay"):
		$PostProcessingOverlay.set_critical_hull(false)
	_trigger_emp_screen_clear()
	$Player.grant_revive_shield(3.5)

func _on_revive_declined():
	is_revive_pending = false
	active_revive_modal = null
	_execute_player_death()

func _trigger_emp_screen_clear():
	trigger_camera_shake(0.85)
	var boom = AudioStreamPlayer.new()
	boom.stream = preload("res://Audio/sfx_shieldDown.ogg")
	boom.pitch_scale = 0.65
	boom.volume_db = 4.0
	add_child(boom)
	boom.play()
	boom.finished.connect(boom.queue_free)
	
	for m in $Meteors.get_children():
		if m.has_method("explode"):
			m.explode()
		else:
			m.queue_free()

func _execute_player_death():
	is_revive_pending = false
	Engine.time_scale = 1.0
	if has_node("PostProcessingOverlay"):
		$PostProcessingOverlay.set_critical_hull(false)
	if $Player.has_method("set_control_enabled"):
		$Player.set_control_enabled(false)
	$Player.set_physics_process(false)
	$Player.hide()
	
	var death_effect = player_death_scene.instantiate()
	death_effect.global_position = $Player.global_position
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
	$Lasers.add_child(laser)

func _on_powerup_timer_timeout():
	var random_powerup_scene = powerup_scenes.pick_random()
	var powerup = random_powerup_scene.instantiate()
	add_child(powerup)
	
	var width = ProjectSettings.get_setting("display/window/size/viewport_width")
	var rng = RandomNumberGenerator.new()
	var random_x = rng.randi_range(50, width - 50)
	powerup.position = Vector2(random_x, -25)

func _on_player_health_collected():
	if health < max_health:
		health = minf(max_health, health + 30.0)
		get_tree().call_group('ui', '_set_health', health)
		var popup = popup_scene.instantiate()
		popup.global_position = $Player.global_position + Vector2(0, -30)
		add_child(popup)
		popup.setup("+30 HP", Color(0.2, 1.0, 0.4))

func _on_player_bomb_used():
	_trigger_emp_screen_clear()
	var explosion = explosion_scene.instantiate()
	explosion.global_position = Vector2(640, 360)
	add_child(explosion)
	explosion.trigger_massive_bomb()
