extends Node2D

# Map 2: Depth Illusion
# Delivers rich multi-layered cosmic depth perception:
# - Layered background with distant rotating spiral galaxies, glowing nebular clouds,
#   majestic ringed planets and lunar globes moving with smooth parallax
# - Ambient micro-asteroids drifting in the deep mid-space background
# - Full top-down 2D space shooter gameplay with standard player, lasers, powerups and hazards
# - Foreground stardust motes creating full volumetric depth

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

var health: float = 100.0
var max_health: float = 100.0
var is_revive_pending: bool = false
var combo_count: int = 0
var combo_timer: float = 0.0
const COMBO_TIMEOUT: float = 1.6

@onready var player = $Player
@onready var meteors_container = $Meteors
@onready var lasers_container = $Lasers
@onready var space_depth = get_node_or_null("SpaceDepth")

func _ready():
	Engine.time_scale = 1.0
	Global.reset_run_economy()
	Global.is_story_mode = false
	Global.is_chaos_mode = false
	Global.current_endless_map = "map2_depth"
	Global.score = 0
	
	max_health = Global.get_effective_max_health()
	health = max_health
	get_tree().call_group('ui', '_set_health', health)
	get_tree().call_group('ui', '_update_score', 0)
	
	Global.set_current_sector("cygnus")
	
	if $Music and not $Music.finished.is_connected($Music.play):
		$Music.finished.connect($Music.play)
	if $Music:
		$Music.play()
		
	if player:
		if not player.laser.is_connected(_on_player_laser):
			player.connect("laser", _on_player_laser)
			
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

func _on_meteor_timer_timeout():
	var meteor = meteor_scene.instantiate()
	meteors_container.add_child(meteor)
	meteor.speed = meteor.speed + mini(int(Global.score * 0.08), 160)
	meteor.connect("collision", _on_meteor_collision)

func _on_powerup_timer_timeout():
	if powerup_scenes.size() == 0: return
	var p_scene = powerup_scenes.pick_random()
	var powerup = p_scene.instantiate()
	powerup.position = Vector2(randf_range(80, 1200), -50)
	add_child(powerup)

func _on_enemy_timer_timeout():
	var enemy = enemy_scene.instantiate()
	enemy.position = Vector2(randf_range(120, 1160), -60)
	add_child(enemy)

func register_kill(pos: Vector2, base_points: int, _kill_type: String):
	combo_timer = COMBO_TIMEOUT
	combo_count = mini(combo_count + 1, 8)
	var awarded_points = base_points * combo_count
	Global.score += awarded_points
	Global.save_map_highscore("map2_depth", Global.score)
	get_tree().call_group('ui', '_update_score', Global.score)
	
	var popup = popup_scene.instantiate()
	popup.global_position = pos
	add_child(popup)
	var popup_text = "+%d" % awarded_points
	if combo_count > 1:
		popup_text = "+%d (x%d!)" % [awarded_points, combo_count]
	popup.setup(popup_text, Color(0.2, 0.9, 1.0))
	trigger_camera_shake(0.2)
	hit_stop(0.04)

func _on_meteor_collision(_target = null, _meteor_pos = Vector2.ZERO):
	if is_revive_pending or (player and player.is_invulnerable):
		return
		
	if player and player.has_shield:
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
		if player and player.has_method("play_collision_sound"):
			player.play_collision_sound()

func trigger_camera_shake(trauma_amount: float):
	get_tree().call_group("camera", "add_trauma", trauma_amount)

func hit_stop(duration: float):
	if is_revive_pending: return
	Engine.time_scale = 0.05
	await get_tree().create_timer(duration, true, false, true).timeout
	Engine.time_scale = 1.0

func _execute_player_death():
	Global.save_map_highscore("map2_depth", Global.score)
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
