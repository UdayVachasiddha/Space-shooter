extends Node2D

var meteor_scene: PackedScene = preload("res://Scenes/meteor.tscn")
var fake_meteor_scene: PackedScene = preload("res://Scenes/Endless/fake_meteor.tscn")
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

const SEAM_X: float = 640.0
var mirror_echo: Sprite2D = null

@onready var player = $Player
@onready var meteors_container = $Meteors
@onready var lasers_container = $Lasers

func _ready():
	Engine.time_scale = 1.0
	Global.reset_run_economy()
	Global.is_story_mode = false
	Global.is_chaos_mode = false
	Global.current_endless_map = "map4_mirror"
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
		
	# Spawn Quantum Mirror Echo sprite
	_setup_mirror_echo()
	_show_map_intro()

func _setup_mirror_echo():
	mirror_echo = Sprite2D.new()
	mirror_echo.name = "QuantumMirrorEcho"
	if player and player.has_node("PlayerImage"):
		mirror_echo.texture = player.get_node("PlayerImage").texture
	mirror_echo.modulate = Color(0.3, 1.5, 2.5, 0.45)
	mirror_echo.scale = Vector2(-1.0, 1.0)
	add_child(mirror_echo)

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
			
	# Update mirror echo position across the vertical reality seam
	if mirror_echo and player and is_instance_valid(player):
		var offset_from_seam = player.position.x - SEAM_X
		mirror_echo.position = Vector2(SEAM_X - offset_from_seam, player.position.y)
		if player.has_node("PlayerImage"):
			mirror_echo.rotation = -player.get_node("PlayerImage").rotation
		mirror_echo.visible = player.visible
		
	# Subtle energy oscillation along the reality seam
	if has_node("RealitySeam/RealitySeamGlow"):
		$RealitySeam/RealitySeamGlow.modulate.a = 0.55 + sin(Time.get_ticks_msec() * 0.005) * 0.35

func _on_meteor_timer_timeout():
	var spawn_x = randf_range(60.0, SEAM_X - 60.0)
	var mirrored_x = SEAM_X + (SEAM_X - spawn_x)
	var real_is_left = randf() > 0.5
	
	# Spawn real meteor on one side
	var real_meteor = meteor_scene.instantiate()
	real_meteor.speed = real_meteor.speed + mini(int(Global.score * 0.08), 160)
	real_meteor.position = Vector2(spawn_x if real_is_left else mirrored_x, randf_range(-120.0, -50.0))
	meteors_container.add_child(real_meteor)
	real_meteor.connect("collision", _on_meteor_collision)
	
	# Spawn mirrored illusory echo on opposite side
	var fake_meteor = fake_meteor_scene.instantiate()
	fake_meteor.speed = real_meteor.speed
	fake_meteor.position = Vector2(mirrored_x if real_is_left else spawn_x, real_meteor.position.y)
	meteors_container.add_child(fake_meteor)

func _on_enemy_timer_timeout():
	var enemy = enemy_scene.instantiate()
	add_child(enemy)
	$EnemyTimer.wait_time = clampf(7.5 - (Global.score * 0.002), 4.5, 7.5)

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
	Global.save_map_highscore("map4_mirror", Global.score)
	get_tree().call_group('ui', '_update_score', Global.score)
	
	var popup = popup_scene.instantiate()
	popup.global_position = pos
	add_child(popup)
	var popup_text = "+%d" % awarded_points
	if combo_count > 1:
		popup_text = "+%d (x%d!)" % [awarded_points, combo_count]
	popup.setup(popup_text, Color(0.3, 0.8, 1.0))

func trigger_camera_shake(trauma_amount: float):
	get_tree().call_group("camera", "add_trauma", trauma_amount)

func hit_stop(duration: float = 0.05):
	Engine.time_scale = 0.05
	await get_tree().create_timer(duration, true, false, true).timeout
	Engine.time_scale = 1.0

func _on_meteor_collision():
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

func _execute_player_death():
	Global.save_map_highscore("map4_mirror", Global.score)
	Engine.time_scale = 1.0
	if has_node("PostProcessingOverlay"):
		$PostProcessingOverlay.set_critical_hull(false)
	if player and player.has_method("set_control_enabled"):
		player.set_control_enabled(false)
	player.set_physics_process(false)
	player.hide()
	if mirror_echo:
		mirror_echo.hide()
	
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
