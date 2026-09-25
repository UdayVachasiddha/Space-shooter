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

# 2.5D Deep Space Elements
var space_depth_scene: PackedScene = preload("res://Scenes/Endless/space_depth_25d.tscn")
var energy_anomaly_scene: PackedScene = preload("res://Scenes/Endless/energy_anomaly.tscn")
var asteroid_25d_shader: Shader = preload("res://Scenes/Endless/asteroid_25d.gdshader")

var is_25d: bool = false
var space_depth_node: Node2D = null
var player_shadow: Sprite2D = null
var anomaly_timer: Timer = null

# Map 1 Inertial Drift Zone Elements
var drift_hud_scene: PackedScene = preload("res://Scenes/Endless/drift_hud.tscn")
var drift_hud_node: Control = null
var is_map_1_drift: bool = false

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
	is_25d = current_map_data.get("is_25d", false)
	is_map_1_drift = (Global.selected_runner_map == 1)
	
	var sec_key = current_map_data.get("key", "debris")
	Global.set_current_sector(sec_key)
	
	max_health = Global.get_effective_max_health()
	health = max_health
	get_tree().call_group('ui', '_set_health', health)
	
	if $Player.has_method("set_slippery"):
		$Player.set_slippery(current_map_data.get("slippery", false))
	
	if has_node("SpaceBackground"):
		$SpaceBackground.set_sector_instant(sec_key)
	
	# Setup 2.5D Deep Space Environment if Map 2 (Cygnus)
	if is_25d:
		_setup_25d_space()
		
	# Setup Map 1 Drift Environment (Frost Vignette & Drift HUD)
	if is_map_1_drift:
		_setup_map_1_drift_environment()
	
	if has_node("MeteorTimer"):
		$MeteorTimer.wait_time = map_wait_time
		$MeteorTimer.start()
		
	if has_node("EnemyTimer"):
		$EnemyTimer.start()
		
	if has_node("Music"):
		if not $Music.finished.is_connected($Music.play):
			$Music.finished.connect($Music.play)
		$Music.play()
		
	# Display map announcement on UI
	if has_node("UI"):
		get_tree().call_group("ui", "show_warp_announcement", sec_key)

func _setup_25d_space():
	# 1. Mount unified 2.5D space depth atmosphere (volumetric light shafts & multi-depth stardust)
	if space_depth_scene:
		space_depth_node = space_depth_scene.instantiate()
		add_child(space_depth_node)
		move_child(space_depth_node, 1) # Directly above SpaceBackground
		
	# 2. Configure Player altitude drop shadow
	if $Player.has_node("PlayerImage"):
		player_shadow = Sprite2D.new()
		player_shadow.name = "PlayerAltitudeShadow"
		player_shadow.texture = $Player.get_node("PlayerImage").texture
		player_shadow.modulate = Color(0.02, 0.01, 0.06, 0.55)
		player_shadow.position = Vector2(-12.0, 24.0)
		player_shadow.z_index = -1
		$Player.add_child(player_shadow)
		
	# 3. Energy Anomaly Periodic Spawner
	anomaly_timer = Timer.new()
	anomaly_timer.wait_time = 7.5
	anomaly_timer.autostart = true
	anomaly_timer.timeout.connect(_on_anomaly_timer_timeout)
	add_child(anomaly_timer)

func _setup_map_1_drift_environment():
	# Mount Drift HUD
	if drift_hud_scene:
		drift_hud_node = drift_hud_scene.instantiate()
		add_child(drift_hud_node)
		if has_node("Player") and $Player.has_signal("drift_updated"):
			$Player.drift_updated.connect(drift_hud_node.update_drift_status)

func _process(delta):
	if combo_timer > 0.0:
		combo_timer -= delta
		if combo_timer <= 0.0:
			combo_count = 0
			
	# In 2.5D mode: dynamic pseudo-3D ship rolling foreshortening and altitude shadow
	if is_25d:
		if $Player.has_node("PlayerImage"):
			var p_img = $Player.get_node("PlayerImage")
			var bank = clampf($Player.velocity.x / 450.0, -1.0, 1.0)
			p_img.rotation = lerpf(p_img.rotation, bank * 0.28, delta * 10.0)
			var target_scale_x = 1.0 - abs(bank) * 0.16
			var pitch_offset = ($Player.velocity.y / 450.0) * -0.06
			p_img.scale = p_img.scale.lerp(Vector2(target_scale_x, 1.0 + pitch_offset), delta * 8.0)
			if player_shadow:
				player_shadow.rotation = p_img.rotation
				player_shadow.scale = p_img.scale * 0.95
				player_shadow.position = Vector2(-12.0 - bank * 6.0, 24.0)

	# In Map 1: Near-Miss Asteroid Grazing Detection
	if is_map_1_drift and has_node("Player") and $Player.is_slippery and not $Player.is_space_braking:
		var p_pos = $Player.global_position
		if has_node("Meteors"):
			for m in $Meteors.get_children():
				if not m.is_inside_tree() or not ("is_grazed" in m) or m.is_grazed or not ("can_collide" in m) or not m.can_collide:
					continue
				var dist = p_pos.distance_to(m.global_position)
				if dist >= 55.0 and dist <= 125.0 and $Player.velocity.length() > 170.0:
					m.is_grazed = true
					_trigger_near_miss_graze(m.global_position)

func _trigger_near_miss_graze(meteor_pos: Vector2):
	var mult = $Player.drift_multiplier if ("drift_multiplier" in $Player) else 1.0
	var bonus = int(250 * mult)
	Global.score += bonus
	get_tree().call_group('ui', '_update_score', Global.score)
	
	if drift_hud_node and drift_hud_node.has_method("show_near_miss"):
		drift_hud_node.show_near_miss(bonus)
		
	if popup_scene:
		var popup = popup_scene.instantiate()
		popup.global_position = meteor_pos.lerp($Player.global_position, 0.5)
		add_child(popup)
		popup.setup("CLOSE SHAVE! +%d" % bonus, Color(0.2, 1.0, 0.75))
		
	var sfx = AudioStreamPlayer2D.new()
	sfx.stream = preload("res://Audio/sfx_radio_chime.wav")
	sfx.pitch_scale = randf_range(1.3, 1.6)
	add_child(sfx)
	sfx.play()
	sfx.finished.connect(sfx.queue_free)
	
	trigger_camera_shake(0.16)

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
	
	# In Map 1: 28% chance of spawning Frozen Magnetic Bumper Asteroids
	if is_map_1_drift and randf() < 0.28:
		meteor.set_as_bumper()
	
	if is_25d:
		# Full screen width spawn
		var rx = randf_range(60, 1220)
		var ry = randf_range(-120, -50)
		meteor.position = Vector2(rx, ry)
		meteor.direction_x = randf_range(-0.35, 0.35)
		
		# 3D Directional faceted lighting
		if meteor.has_node("MeteorBrownBig1") and asteroid_25d_shader:
			var mat = ShaderMaterial.new()
			mat.shader = asteroid_25d_shader
			meteor.get_node("MeteorBrownBig1").material = mat
			
			var shadow = Sprite2D.new()
			shadow.texture = meteor.get_node("MeteorBrownBig1").texture
			shadow.modulate = Color(0.02, 0.01, 0.06, 0.5)
			shadow.position = Vector2(-12.0, 22.0)
			shadow.scale = Vector2(0.88, 0.88)
			shadow.z_index = -1
			meteor.add_child(shadow)
			
		# Deep space Z-emergence: starts in distance and barrels toward combat plane
		meteor.scale = Vector2(0.3, 0.3)
		meteor.modulate.a = 0.4
		var z_tween = create_tween()
		z_tween.tween_property(meteor, "scale", Vector2(1.0, 1.0), 0.7).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		z_tween.parallel().tween_property(meteor, "modulate:a", 1.0, 0.7)
	


func _on_anomaly_timer_timeout():
	if not energy_anomaly_scene or not is_25d:
		return
	var anomaly = energy_anomaly_scene.instantiate()
	var rx = randf_range(120, 1160)
	var ry = -40.0
	anomaly.position = Vector2(rx, ry)
	anomaly.drift_dir = Vector2(randf_range(-0.2, 0.2), 1.0).normalized()
	add_child(anomaly)

func _on_enemy_timer_timeout():
	var enemy = enemy_scene.instantiate()
	add_child(enemy)
	if has_node("EnemyTimer"):
		if Global.current_sector_id == "ghost":
			$EnemyTimer.wait_time = clampf(2.5 - (Global.score * 0.001), 1.0, 2.5)
		else:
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
		
	var dmg = Global.get_effective_meteor_damage()
	health = maxf(0.0, health - dmg)
	
	get_tree().call_group('ui', '_set_health', health)
	trigger_camera_shake(0.65)
	hit_stop(0.05)
	
	if has_node("PostProcessingOverlay"):
		$PostProcessingOverlay.trigger_damage_flash(0.4)
		if health <= 35.0:
			$PostProcessingOverlay.set_critical_hull(true)
			
	if health <= 0:
		if Global.can_revive() and not is_revive_pending:
			_prompt_revive()
		else:
			_execute_player_death()
	else:
		$Player.play_collision_sound()

func _prompt_revive():
	is_revive_pending = true
	active_revive_modal = revive_modal_scene.instantiate()
	add_child(active_revive_modal)
	if active_revive_modal.has_signal("revive_confirmed"):
		active_revive_modal.revive_confirmed.connect(_on_revive_accepted)
	elif active_revive_modal.has_signal("revive_accepted"):
		active_revive_modal.revive_accepted.connect(_on_revive_accepted)
	if active_revive_modal.has_signal("revive_declined"):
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
			
	var enemies = get_tree().get_nodes_in_group("enemies")
	for enemy in enemies:
		if enemy.has_method("explode"):
			enemy.explode()
		else:
			enemy.queue_free()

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
	if is_25d:
		# Radiant cyan high-energy plasma bolts
		laser.laser_modulate = Color(0.25, 0.95, 1.0)
		laser.direction = Vector2.UP
	else:
		laser.laser_modulate = custom_color
		laser.direction = dir
		
	laser.position = pos
	$Lasers.add_child(laser)

func _on_powerup_timer_timeout():
	if Global.current_sector_id == "ghost":
		return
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
	var screen_pos = $Player.get_global_transform_with_canvas().origin if has_node("Player") else Vector2(640, 360)
	var explosion = explosion_scene.instantiate()
	explosion.explosion_position = screen_pos
	add_child(explosion)
	
	if has_node("PostProcessingOverlay"):
		$PostProcessingOverlay.trigger_emp_shockwave(screen_pos, 0.7)
		
	_trigger_emp_screen_clear()
