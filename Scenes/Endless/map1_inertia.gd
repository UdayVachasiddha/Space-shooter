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

var health: float = 100.0
var max_health: float = 100.0
var is_revive_pending: bool = false
var combo_count: int = 0
var combo_timer: float = 0.0
const COMBO_TIMEOUT: float = 1.6

# Inertia Physics parameters
var current_drift_velocity: Vector2 = Vector2.ZERO
const ACCELERATION_RATE: float = 3.2
const INERTIA_FRICTION: float = 1.1
var drift_ghost_timer: float = 0.0

@onready var player = $Player
@onready var meteors_container = $Meteors
@onready var lasers_container = $Lasers

func _ready():
	Engine.time_scale = 1.0
	Global.reset_run_economy()
	Global.is_story_mode = false
	Global.is_chaos_mode = false
	Global.current_endless_map = "map1_inertia"
	Global.score = 0
	
	max_health = Global.get_effective_max_health()
	health = max_health
	get_tree().call_group('ui', '_set_health', health)
	get_tree().call_group('ui', '_update_score', 0)
	
	Global.set_current_sector("debris")
	if has_node("SpaceBackground"):
		$SpaceBackground.set_sector_instant("debris")
		
	if $Music and not $Music.finished.is_connected($Music.play):
		$Music.finished.connect($Music.play)
	if $Music:
		$Music.play()
		
	# Disable direct velocity in player so we control momentum drift
	if player:
		current_drift_velocity = Vector2.ZERO
		
	# Show initial map modifier banner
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

func _physics_process(delta):
	# Handle slippery momentum-based spacecraft movement
	if player and player.can_control:
		var input_dir = Input.get_vector("Left", "Right", "Up", "Down")
		if input_dir != Vector2.ZERO:
			# Accelerate toward target velocity
			var target_vel = input_dir * player.speed
			current_drift_velocity = current_drift_velocity.lerp(target_vel, delta * ACCELERATION_RATE)
		else:
			# Drift with minimal friction (slippery momentum)
			current_drift_velocity = current_drift_velocity.lerp(Vector2.ZERO, delta * INERTIA_FRICTION)
			
		# Apply drift velocity to character body
		player.velocity = current_drift_velocity
		player.move_and_slide()
		
		# Spawn subtle momentum afterimages when sliding
		if current_drift_velocity.length() > 140.0:
			drift_ghost_timer += delta
			if drift_ghost_timer > 0.08:
				drift_ghost_timer = 0.0
				_spawn_drift_ghost()

func _spawn_drift_ghost():
	if not player or not player.has_node("PlayerImage"):
		return
	var ghost = Sprite2D.new()
	ghost.texture = player.get_node("PlayerImage").texture
	ghost.global_position = player.global_position
	ghost.rotation = player.rotation
	ghost.scale = player.scale
	ghost.modulate = Color(0.2, 0.7, 1.0, 0.35)
	add_child(ghost)
	var t = create_tween()
	t.tween_property(ghost, "modulate:a", 0.0, 0.28)
	t.tween_callback(ghost.queue_free)

func _process(delta):
	if combo_timer > 0.0:
		combo_timer -= delta
		if combo_timer <= 0.0:
			combo_count = 0

func _on_meteor_timer_timeout():
	var meteor = meteor_scene.instantiate()
	meteors_container.add_child(meteor)
	# Explicitly slowed asteroid speeds (40% normal speed for time stasis feel)
	meteor.speed = int(randf_range(80, 160))
	meteor.rotation_speed = int(randf_range(15, 45))
	meteor.connect("collision", _on_meteor_collision)

func _on_enemy_timer_timeout():
	var enemy = enemy_scene.instantiate()
	# Slower enemy descent to match deep time dilation
	if "speed" in enemy:
		enemy.speed = int(enemy.speed * 0.65)
	add_child(enemy)
	$EnemyTimer.wait_time = clampf(8.5 - (Global.score * 0.002), 5.0, 8.5)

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
	Global.save_map_highscore("map1_inertia", Global.score)
	get_tree().call_group('ui', '_update_score', Global.score)
	
	var popup = popup_scene.instantiate()
	popup.global_position = pos
	add_child(popup)
	var popup_text = "+%d" % awarded_points
	if combo_count > 1:
		popup_text = "+%d (x%d!)" % [awarded_points, combo_count]
	popup.setup(popup_text, Color(0.4, 0.8, 1.0))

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
	Global.save_map_highscore("map1_inertia", Global.score)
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
