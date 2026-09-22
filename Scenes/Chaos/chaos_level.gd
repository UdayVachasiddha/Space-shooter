extends Node2D

var meteor_scene: PackedScene = preload("res://Scenes/meteor.tscn")
var glitched_meteor_scene: PackedScene = preload("res://Scenes/Story/glitched_meteor.tscn")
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

# --- Debuff Roulette System ---
enum DebuffType {
	NONE,
	INVERTED_CONTROLS,
	THRUSTER_STALL,
	WEAPON_JAM,
	SENSOR_BLINDNESS,
	HYPER_SWARM,
	MAGNET_REVERSAL
}

const DEBUFF_NAMES = {
	DebuffType.INVERTED_CONTROLS: "REVERSED POLARITY // INVERTED FLIGHT AXIS",
	DebuffType.THRUSTER_STALL: "CORE OVERHEAT // -45% THRUSTER VELOCITY",
	DebuffType.WEAPON_JAM: "HEAT SINK LOCKOUT // WEAPONS COOLING STALL",
	DebuffType.SENSOR_BLINDNESS: "SENSOR STATIC // HUD MATRIX DISTORTION",
	DebuffType.HYPER_SWARM: "ASTEROID CRUNCH // 2x SURGE HAZARD DENSITY",
	DebuffType.MAGNET_REVERSAL: "REPULSION ANOMALY // SALVAGE POLARITY REVERSED"
}

var current_debuff: DebuffType = DebuffType.NONE
var debuff_duration_remaining: float = 0.0
var debuff_interval_timer: float = 12.0
const DEBUFF_ACTIVE_DURATION: float = 9.0
const DEBUFF_CYCLE_INTERVAL: float = 18.0

var original_speed: float = 500.0
var original_fire_rate: float = 0.25

@onready var player = $Player
@onready var meteors_container = $Meteors
@onready var lasers_container = $Lasers
@onready var debuff_banner = $HUD/DebuffBanner
@onready var debuff_title = $HUD/DebuffBanner/VBox/Title
@onready var debuff_timer_bar = $HUD/DebuffBanner/VBox/ProgressBar
@onready var debuff_sound = $DebuffAlarmSound
@onready var glitch_overlay = $GlitchOverlay

func _ready():
	Engine.time_scale = 1.0
	Global.reset_run_economy()
	Global.is_story_mode = false
	Global.is_chaos_mode = true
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
		
	if player:
		original_speed = player.speed
		original_fire_rate = player.default_fire_rate
		
	debuff_banner.hide()
	debuff_interval_timer = 10.0 # First debuff after 10 seconds

func _process(delta):
	# Score progression & combo
	if combo_timer > 0.0:
		combo_timer -= delta
		if combo_timer <= 0.0:
			combo_count = 0
			
	# Debuff logic
	_process_debuff_system(delta)

func _process_debuff_system(delta: float):
	if current_debuff != DebuffType.NONE:
		debuff_duration_remaining -= delta
		if debuff_timer_bar:
			debuff_timer_bar.value = (debuff_duration_remaining / DEBUFF_ACTIVE_DURATION) * 100.0
			
		# Handle frame-by-frame debuff effects
		if current_debuff == DebuffType.INVERTED_CONTROLS:
			# Override player input inversion
			if player and player.can_control:
				var inv_dir = Input.get_vector("Right", "Left", "Down", "Up")
				player.velocity = player.speed * inv_dir
		elif current_debuff == DebuffType.MAGNET_REVERSAL:
			# Push coins away from player
			for coin in get_tree().get_nodes_in_group("coins"):
				if is_instance_valid(coin) and player:
					var diff = coin.global_position - player.global_position
					if diff.length() < 300.0 and diff.length() > 5.0:
						coin.position += diff.normalized() * 320.0 * delta
						
		if debuff_duration_remaining <= 0.0:
			_clear_active_debuff()
	else:
		debuff_interval_timer -= delta
		if debuff_interval_timer <= 0.0:
			_trigger_random_debuff()

func _trigger_random_debuff():
	var pool = [
		DebuffType.INVERTED_CONTROLS,
		DebuffType.THRUSTER_STALL,
		DebuffType.WEAPON_JAM,
		DebuffType.SENSOR_BLINDNESS,
		DebuffType.HYPER_SWARM,
		DebuffType.MAGNET_REVERSAL
	]
	# Pick a different debuff
	current_debuff = pool.pick_random()
	debuff_duration_remaining = DEBUFF_ACTIVE_DURATION
	
	# Apply instant stat modifications
	match current_debuff:
		DebuffType.THRUSTER_STALL:
			if player: player.speed = int(original_speed * 0.52)
		DebuffType.WEAPON_JAM:
			if player and player.has_node("LaserTimer"):
				player.get_node("LaserTimer").wait_time = original_fire_rate * 2.6
		DebuffType.SENSOR_BLINDNESS:
			if glitch_overlay:
				glitch_overlay.flash_glitch(0.8, 0.4)
				glitch_overlay.set_glitch_intensity(0.35)
		DebuffType.HYPER_SWARM:
			$MeteorTimer.wait_time = 0.16
			
	# Update HUD Banner
	if debuff_banner and debuff_title:
		debuff_title.text = DEBUFF_NAMES.get(current_debuff, "UNKNOWN DEBUFF")
		debuff_banner.show()
		debuff_banner.modulate.a = 0.0
		var t = create_tween()
		t.tween_property(debuff_banner, "modulate:a", 1.0, 0.25)
		
	if debuff_sound:
		debuff_sound.pitch_scale = randf_range(0.85, 1.1)
		debuff_sound.play()
		
	trigger_camera_shake(0.4)
	
	# Popup warning text
	var popup = popup_scene.instantiate()
	popup.global_position = player.global_position + Vector2(0.0, -48.0)
	add_child(popup)
	popup.setup("⚠ DEBUFF ACTIVATED ⚠", Color(1.0, 0.2, 0.2))

func _clear_active_debuff():
	# Restore stats
	match current_debuff:
		DebuffType.THRUSTER_STALL:
			if player: player.speed = int(original_speed)
		DebuffType.WEAPON_JAM:
			if player and player.has_node("LaserTimer"):
				player.get_node("LaserTimer").wait_time = original_fire_rate
		DebuffType.SENSOR_BLINDNESS:
			if glitch_overlay:
				glitch_overlay.set_glitch_intensity(0.0)
		DebuffType.HYPER_SWARM:
			$MeteorTimer.wait_time = 0.35
			
	current_debuff = DebuffType.NONE
	debuff_interval_timer = DEBUFF_CYCLE_INTERVAL
	
	if debuff_banner:
		var t = create_tween()
		t.tween_property(debuff_banner, "modulate:a", 0.0, 0.25)
		t.tween_callback(debuff_banner.hide)

func _on_meteor_timer_timeout():
	var meteor = null
	if randf() < 0.28:
		meteor = glitched_meteor_scene.instantiate()
	else:
		meteor = meteor_scene.instantiate()
		
	var spd_bonus = mini(int(Global.score * 0.12), 220)
	if current_debuff == DebuffType.HYPER_SWARM:
		spd_bonus += 120
	meteor.speed = meteor.speed + spd_bonus
	meteors_container.add_child(meteor)
	meteor.connect("collision", _on_meteor_collision)

func _on_enemy_timer_timeout():
	var enemy = enemy_scene.instantiate()
	add_child(enemy)
	$EnemyTimer.wait_time = clampf(6.5 - (Global.score * 0.003), 3.2, 6.5)

func _on_powerup_timer_timeout():
	var random_powerup_scene = powerup_scenes.pick_random()
	var powerup = random_powerup_scene.instantiate()
	add_child(powerup)
	var width = ProjectSettings.get_setting("display/window/size/viewport_width")
	powerup.position = Vector2(randi_range(60, width - 60), -25)

func register_kill(pos: Vector2, base_points: int, _kill_type: String):
	combo_timer = COMBO_TIMEOUT
	combo_count = mini(combo_count + 1, 8)
	var awarded_points = base_points * combo_count
	Global.score += awarded_points
	Global.save_chaos_highscore(Global.score)
	get_tree().call_group('ui', '_update_score', Global.score)
	
	var popup = popup_scene.instantiate()
	popup.global_position = pos
	add_child(popup)
	var popup_text = "+%d" % awarded_points
	if combo_count > 1:
		popup_text = "+%d (x%d!)" % [awarded_points, combo_count]
	popup.setup(popup_text, Color(1.0, 0.35, 0.35))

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
		if glitch_overlay:
			glitch_overlay.trigger_damage_glitch(0.65, 0.22)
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
				
		if glitch_overlay:
			glitch_overlay.trigger_damage_glitch(0.95, 0.3)
			
		if health <= 0.0:
			_execute_player_death()
			return
			
		hit_stop(0.06)
		player.play_collision_sound()

func _execute_player_death():
	Global.save_chaos_highscore(Global.score)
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
