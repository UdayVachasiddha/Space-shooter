extends Node2D


var meteor_scene: PackedScene = preload ("res://Scenes/meteor.tscn")
var laser_scene: PackedScene = preload ("res://Scenes/laser.tscn")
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
var wormhole_scene: PackedScene = preload("res://Scenes/wormhole.tscn")
var last_wormhole_score: int = 0
var chaos_fire_cooldown: float = 0.0
var chaos_shots_this_round: int = 0
var health: float = 100.0
var max_health: float = 100.0
var is_revive_pending: bool = false
var combo_count: int = 0
var combo_timer: float = 0.0
const COMBO_TIMEOUT: float = 1.6
var foreground_debris_list: Array[Sprite2D] = []
var is_mode7_radial: bool = false
var mode7_floor_rect: ColorRect = null
var mode7_material: ShaderMaterial = null
var volumetric_ship_layers: Array[Sprite2D] = []
var mode7_missile_scene: PackedScene = preload("res://Scenes/Endless/mode7_missile.tscn")
var mode7_crosshair: Node2D = null
var mode7_crosshair_sprite: Sprite2D = null
var mode7_locked_meteor: Node2D = null
var mode7_missile_cooldown: float = 0.0
var previous_sector_id: String = "debris"
var mode7_timer: float = 0.0
var mode7_timer_label: Label = null

func _ready():
	Engine.time_scale = 1.0
	Global.reset_run_economy()
	last_wormhole_score = 0
	max_health = Global.get_effective_max_health()
	health = max_health
	get_tree().call_group('ui', '_set_health', health)
	Global.set_current_sector("debris")
	if has_node("SpaceBackground"):
		$SpaceBackground.set_sector_instant("debris")
	if Global.current_sector_id == "ghost":
		$Music.stream = preload("res://Audio/space_ambient_theme.wav")
	else:
		$Music.stream = preload("res://Audio/chiphead64 - endgame.mp3")
	if not $Music.finished.is_connected($Music.play):
		$Music.finished.connect($Music.play)
	$Music.play()

func _process(delta):
	if combo_timer > 0.0:
		combo_timer -= delta
		if combo_timer <= 0.0:
			combo_count = 0
	if chaos_fire_cooldown > 0.0:
		chaos_fire_cooldown -= delta
	_check_wormhole_spawn()
	
	if is_mode7_radial:
		mode7_timer -= delta
		if mode7_timer_label and is_instance_valid(mode7_timer_label):
			mode7_timer_label.text = "STARFOX TRENCH - %.1fs" % maxf(0.0, mode7_timer)
		if mode7_timer <= 0.0:
			_on_wormhole_entered(previous_sector_id)
			return
			
		if mode7_missile_cooldown > 0.0:
			mode7_missile_cooldown -= delta
			
		if Input.is_action_pressed("shoot") or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
			if mode7_missile_cooldown <= 0.0:
				_launch_3d_missile()
			
		if mode7_crosshair and is_instance_valid(mode7_crosshair):
			var mouse_pos = get_global_mouse_position()
			mode7_crosshair.global_position = mouse_pos
			mode7_locked_meteor = _get_meteor_under_crosshair(mouse_pos)
			if mode7_locked_meteor and is_instance_valid(mode7_locked_meteor):
				mode7_crosshair_sprite.modulate = Color(1.0, 0.75, 0.15, 1.0)
				mode7_crosshair_sprite.scale = Vector2(0.10, 0.10)
				mode7_crosshair.rotation += delta * 4.0
			else:
				mode7_crosshair_sprite.modulate = Color(0.15, 0.95, 1.0, 0.85)
				mode7_crosshair_sprite.scale = Vector2(0.08, 0.08)
				mode7_crosshair.rotation = lerp_angle(mode7_crosshair.rotation, 0.0, delta * 10.0)

		if mode7_material and has_node("Player"):
			var bank = clampf($Player.velocity.x / 450.0, -1.0, 1.0)
			mode7_material.set_shader_parameter("bank_skew", bank * 0.35)
			
		if not volumetric_ship_layers.is_empty() and has_node("Player"):
			var bank = clampf($Player.velocity.x / 450.0, -1.0, 1.0)
			var pitch = clampf($Player.velocity.y / 450.0, -1.0, 1.0)
			for i in range(volumetric_ship_layers.size()):
				var slice = volumetric_ship_layers[i]
				if is_instance_valid(slice):
					var layer_shift = bank * float(i + 1) * 2.2
					var pitch_shift = -pitch * float(i + 1) * 1.2
					slice.position = Vector2(layer_shift, -float(i + 1) * 1.6 + pitch_shift)
					slice.rotation = lerpf(slice.rotation, bank * 0.35, delta * 12.0)
					slice.scale.x = 1.0 - abs(bank) * (0.05 + float(i) * 0.02)
	
	# Foreground Debris Parallax
	if not foreground_debris_list.is_empty():
		var p_vel = $Player.velocity if has_node("Player") else Vector2.ZERO
		for fg in foreground_debris_list:
			if is_instance_valid(fg):
				fg.rotation += delta * 0.12
				fg.position -= p_vel * delta * 0.04
				fg.position.y = clampf(fg.position.y, 480.0, 750.0)


func request_chaos_fire() -> bool:
	if chaos_fire_cooldown > 0.0:
		return false
	chaos_shots_this_round += 1
	if chaos_shots_this_round >= 2:
		chaos_fire_cooldown = 3.0
		chaos_shots_this_round = 0
	return true

func _on_meteor_timer_timeout():
	var spawn_mult = Global.get_sector_spawn_multiplier()
	if Global.current_sector_id == "debris":
		spawn_mult *= 2.0
	if is_mode7_radial:
		spawn_mult *= 0.6
	# Gradually increase spawn rate as score climbs, scaled by sector density
	var base_wait = clampf(0.45 - (Global.score * 0.00025), 0.16, 0.45)
	$MeteorTimer.wait_time = base_wait / spawn_mult
	
	var meteor = meteor_scene.instantiate()
	meteor.speed = meteor.speed + mini(int(Global.score * 0.1), 160)
	$Meteors.add_child(meteor)

	#connect the signal
	meteor.connect('collision', _on_meteor_collision)

func _on_enemy_timer_timeout():
	if Global.current_sector_id == "chaos":
		if randf() < 0.35: # 35% chance to spawn a shifting enemy
			if ResourceLoader.exists("res://Scenes/shifting_enemy.tscn"):
				var shifting = load("res://Scenes/shifting_enemy.tscn").instantiate()
				add_child(shifting)
				$EnemyTimer.wait_time = clampf(8.0 - (Global.score * 0.002), 4.5, 8.0)
				return
				
	var enemy = enemy_scene.instantiate()
	add_child(enemy)
	if Global.current_sector_id == "ghost":
		$EnemyTimer.wait_time = clampf(2.5 - (Global.score * 0.002), 1.0, 2.5)
	else:
		$EnemyTimer.wait_time = clampf(8.0 - (Global.score * 0.002), 4.5, 8.0)

func register_kill(pos: Vector2, base_points: int, _kill_type: String):
	if is_mode7_radial:
		base_points = int(base_points * 1.4)
	combo_timer = COMBO_TIMEOUT
	var max_combo = Global.get_sector_combo_cap()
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
		
	# Check if the player has the shield active
	if $Player.has_shield:
		# Break the shield, but don't touch the health!
		$Player.break_shield()
		trigger_camera_shake(0.35)
		if has_node("PostProcessingOverlay"):
			$PostProcessingOverlay.trigger_hit_flash(0.45, 0.14)
		hit_stop(0.04)
	else:
		# Continuous percentage damage logic scaled by armor dampening
		var dmg = Global.get_effective_meteor_damage()
		health = maxf(0.0, health - dmg)
		get_tree().call_group('ui', '_set_health', health)
		trigger_camera_shake(0.55)
		
		# Floating red damage popup above starfighter
		var popup = popup_scene.instantiate()
		popup.global_position = $Player.global_position + Vector2(randf_range(-16.0, 16.0), -32.0)
		add_child(popup)
		popup.setup("-%d%%" % int(round(dmg)), Color(1.0, 0.25, 0.25))
		
		if has_node("PostProcessingOverlay"):
			$PostProcessingOverlay.trigger_hit_flash(0.85, 0.22)
			if health <= 30.0 and health > 0.0:
				$PostProcessingOverlay.set_critical_hull(true)
		
		if health <= 0.0:
			if Global.can_revive():
				_trigger_revive_prompt()
				return
			_execute_player_death()
			return
		
		hit_stop(0.06)
		$Player.play_collision_sound()

func _trigger_revive_prompt():
	is_revive_pending = true
	$Player.is_invulnerable = true
	if $Player.has_method("set_control_enabled"):
		$Player.set_control_enabled(false)
	if not active_revive_modal:
		active_revive_modal = revive_modal_scene.instantiate()
		add_child(active_revive_modal)
		active_revive_modal.revive_confirmed.connect(_on_player_revived)
		active_revive_modal.revive_declined.connect(_execute_player_death)
	active_revive_modal.show_revive_prompt()

func _on_player_revived():
	is_revive_pending = false
	health = max_health
	get_tree().call_group('ui', '_set_health', health)
	if has_node("PostProcessingOverlay"):
		$PostProcessingOverlay.set_critical_hull(false)
		$PostProcessingOverlay.trigger_hit_flash(0.8, 0.3)
	_trigger_emp_screen_clear()
	$Player.grant_revive_shield(3.5)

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
			
	var lasers = get_tree().get_nodes_in_group("lasers")
	for laser in lasers:
		laser.queue_free()
		
	var enemy_projectiles = get_tree().get_nodes_in_group("enemy_projectiles")
	for p in enemy_projectiles:
		p.queue_free()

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
	if is_mode7_radial:
		return
	var laser = laser_scene.instantiate()
	laser.laser_modulate = custom_color
	laser.direction = dir
	laser.position = pos
	$Lasers.add_child(laser)

func _on_powerup_timer_timeout():
	if Global.current_sector_id == "ghost":
		return
	if is_mode7_radial:
		_spawn_special_powerup_meteor()
		return

	# Randomly pick either the Shield or Health scene from our array
	var random_powerup_scene = powerup_scenes.pick_random()
	var powerup = random_powerup_scene.instantiate()
	add_child(powerup)
	
	# Keep the X position random so the player has to move for it, 
	# but spawn it cleanly above the screen
	var width = ProjectSettings.get_setting("display/window/size/viewport_width")
	var rng = RandomNumberGenerator.new()
	var random_x = rng.randi_range(50, width - 50) # Keeps it away from the extreme edges
	
	powerup.position = Vector2(random_x, -25)
	
func _on_player_health_collected():
	if health < max_health:
		health = minf(max_health, health + 30.0)
		get_tree().call_group('ui', '_set_health', health)
		var popup = popup_scene.instantiate()
		popup.global_position = $Player.global_position + Vector2(0.0, -32.0)
		add_child(popup)
		popup.setup("+30% HULL", Color(0.2, 1.0, 0.5))
		if has_node("PostProcessingOverlay"):
			$PostProcessingOverlay.set_critical_hull(health <= 35.0)

func _on_player_bomb_collected():
	# Player stores bomb in inventory until used
	pass

func _on_player_bomb_used():
	var screen_pos = $Player.get_global_transform_with_canvas().origin
	var explosion = explosion_scene.instantiate()
	explosion.explosion_position = screen_pos
	if Global.current_sector_id == "ghost":
		explosion.get_node("ExplosionContainer").modulate = Color(0.1, 0.1, 0.1, 1.0)
	add_child(explosion)
	
	if has_node("PostProcessingOverlay"):
		$PostProcessingOverlay.trigger_emp_shockwave(screen_pos, 0.7)
	
	trigger_camera_shake(0.85)
	hit_stop(0.06)
	
	# 1. Destroy all active meteors
	var active_meteors = $Meteors.get_children()
	for meteor in active_meteors:
		if meteor.has_method("explode"):
			meteor.explode()
			
	# 2. Destroy all active enemy ships
	var enemies = get_tree().get_nodes_in_group("enemies")
	for enemy in enemies:
		if enemy.has_method("explode"):
			enemy.explode()

func _check_wormhole_spawn():
	if get_tree().get_nodes_in_group("wormholes").size() > 0:
		return
	if is_mode7_radial:
		return
	if Global.score >= 6000 and (Global.score - last_wormhole_score) >= 6000:
		last_wormhole_score = Global.score
		_spawn_wormhole()

func _spawn_wormhole():
	# Chaos mode restricted to the 5 maps from Endless Mode
	var chaos_pool: Array[String] = ["debris", "cygnus", "mode7_hyperway", "ghost", "chaos"]
	var pool: Array[String] = []
	for sid in chaos_pool:
		if sid != Global.current_sector_id:
			pool.append(sid)
	var dest_id = pool.pick_random() if not pool.is_empty() else "debris"
	
	var wh = wormhole_scene.instantiate()
	var spawn_x = randf_range(200.0, 1080.0)
	wh.position = Vector2(spawn_x, -50.0)
	wh.destination_sector = dest_id
	add_child(wh)
	wh.setup_destination(dest_id)
	wh.wormhole_entered.connect(_on_wormhole_entered)
	
	# Play spatial warp spawn audio cue
	var alert_sfx = AudioStreamPlayer.new()
	alert_sfx.stream = preload("res://Audio/sfx_shieldUp.ogg")
	alert_sfx.pitch_scale = 1.5
	alert_sfx.volume_db = 2.0
	add_child(alert_sfx)
	alert_sfx.play()
	alert_sfx.finished.connect(alert_sfx.queue_free)
	
	# High-visibility HUD notification
	get_tree().call_group("ui", "show_wormhole_detected_alert", dest_id)


func _on_wormhole_entered(dest_sector_id: String):
	if is_mode7_radial and dest_sector_id != "mode7_hyperway":
		_clear_mode7_hyperway()
	
	if dest_sector_id == "mode7_hyperway":
		previous_sector_id = Global.current_sector_id
		mode7_timer = 30.0
		is_mode7_radial = true
		_setup_mode7_hyperway()

	if $Player.has_method("deactivate_ghost_state"):
		$Player.deactivate_ghost_state()
		
	trigger_camera_shake(0.95)
	if has_node("PostProcessingOverlay"):
		$PostProcessingOverlay.trigger_emp_shockwave($Player.global_position, 0.8)
		
	if has_node("SpaceBackground"):
		$SpaceBackground.transition_to_sector(dest_sector_id)
		
	Global.set_current_sector(dest_sector_id)
	
	if Global.current_sector_id == "ghost":
		$Music.stream = preload("res://Audio/space_ambient_theme.wav")
		$Music.play()
	else:
		if $Music.stream != preload("res://Audio/chiphead64 - endgame.mp3"):
			$Music.stream = preload("res://Audio/chiphead64 - endgame.mp3")
			$Music.play()
	
	# Clear active meteors during hyperspace transition
	_trigger_emp_screen_clear()
	$Player.grant_revive_shield(3.0)
	
	# Display warp announcement on UI
	get_tree().call_group("ui", "show_warp_announcement", dest_sector_id)
	
	if dest_sector_id in ["illusion_depth", "illusion_horizon"]:
		_spawn_foreground_debris(dest_sector_id)
	else:
		_clear_foreground_debris()

func _clear_foreground_debris():
	for c in foreground_debris_list:
		if is_instance_valid(c): c.queue_free()
	foreground_debris_list.clear()

func _spawn_foreground_debris(sector_id: String) -> void:
	_clear_foreground_debris()
	var rng = RandomNumberGenerator.new()
	var sides = [-1.0, 1.0]
	for i in range(2):
		var fg = Sprite2D.new()
		fg.name = "ForegroundDebris_%d" % i
		var tex_idx = rng.randi_range(1, 4)
		fg.texture = load("res://Graphics/PNG/Meteors/%d.png" % tex_idx)
		
		var sc = randf_range(2.4, 3.8)
		fg.scale = Vector2(sc, sc)
		fg.z_index = 20 # in front of ships & normal meteors
		
		var side = sides[i]
		var px = 640.0 + side * randf_range(520.0, 680.0)
		var py = randf_range(540.0, 720.0)
		fg.global_position = Vector2(px, py)
		fg.modulate = Color(0.65, 0.6, 0.68, 0.9)
		
		var shader_res = load("res://Scenes/Endless/asteroid_25d.gdshader")
		if shader_res:
			var mat = ShaderMaterial.new()
			mat.shader = shader_res
			mat.set_shader_parameter("depth_haze", 0.0)
			if sector_id == "illusion_horizon":
				mat.set_shader_parameter("rim_glow_color", Color(0.85, 0.3, 1.0, 1.0))
			else:
				mat.set_shader_parameter("rim_glow_color", Color(0.1, 0.85, 1.0, 1.0))
			fg.material = mat
		add_child(fg)
		foreground_debris_list.append(fg)

func _setup_mode7_hyperway():
	mode7_floor_rect = ColorRect.new()
	mode7_floor_rect.name = "Mode7FloorPlane"
	mode7_floor_rect.size = Vector2(1280.0, 360.0)
	mode7_floor_rect.position = Vector2(0.0, 360.0)
	mode7_floor_rect.z_index = -6
	
	var shader_res = load("res://Scenes/Endless/mode7_floor.gdshader")
	if shader_res:
		mode7_material = ShaderMaterial.new()
		mode7_material.shader = shader_res
		mode7_material.set_shader_parameter("horizon_y", 0.0)
		mode7_material.set_shader_parameter("fov", 0.85)
		mode7_material.set_shader_parameter("camera_height", 0.38)
		mode7_material.set_shader_parameter("scroll_speed", 4.5)
		mode7_material.set_shader_parameter("bank_skew", 0.0)
		mode7_material.set_shader_parameter("grid_color", Color(0.12, 0.95, 1.0, 0.90))
		mode7_material.set_shader_parameter("grid_sub_color", Color(0.04, 0.45, 0.75, 0.45))
		mode7_material.set_shader_parameter("floor_color", Color(0.0, 0.0, 0.0, 0.0))
		mode7_material.set_shader_parameter("horizon_glow", Color(0.2, 0.95, 1.0, 0.60))
		mode7_floor_rect.material = mode7_material
	
	add_child(mode7_floor_rect)
	move_child(mode7_floor_rect, 1)
	
	if has_node("Player") and $Player.has_node("LaserSound"):
		$Player.get_node("LaserSound").volume_db = -80.0

	var cl = CanvasLayer.new()
	cl.name = "Mode7UI"
	cl.layer = 100
	mode7_timer_label = Label.new()
	mode7_timer_label.text = "STARFOX TRENCH - 30.0s"
	mode7_timer_label.add_theme_font_size_override("font_size", 28)
	mode7_timer_label.add_theme_color_override("font_color", Color(0.15, 0.95, 1.0))
	mode7_timer_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mode7_timer_label.size = Vector2(400, 40)
	mode7_timer_label.position = Vector2(440, 95)
	cl.add_child(mode7_timer_label)
	add_child(cl)

	_setup_volumetric_chase_ship()
	_setup_mode7_crosshair()
	if has_node("EnemyTimer"):
		$EnemyTimer.stop()

func _clear_mode7_hyperway():
	is_mode7_radial = false
	if mode7_floor_rect and is_instance_valid(mode7_floor_rect):
		mode7_floor_rect.queue_free()
		mode7_floor_rect = null
	if mode7_crosshair and is_instance_valid(mode7_crosshair):
		mode7_crosshair.queue_free()
		mode7_crosshair = null
	if has_node("Mode7UI"):
		$Mode7UI.queue_free()
	for c in volumetric_ship_layers:
		if is_instance_valid(c): c.queue_free()
	volumetric_ship_layers.clear()
	if has_node("Player") and $Player.has_node("LaserSound"):
		$Player.get_node("LaserSound").volume_db = 0.0
	if has_node("EnemyTimer"):
		$EnemyTimer.start()

func _setup_mode7_crosshair():
	if mode7_crosshair != null and is_instance_valid(mode7_crosshair):
		return
	mode7_crosshair = Node2D.new()
	mode7_crosshair.name = "Mode7Crosshair"
	mode7_crosshair.z_index = 60
	mode7_crosshair_sprite = Sprite2D.new()
	mode7_crosshair_sprite.name = "CrosshairSprite"
	if ResourceLoader.exists("res://Graphics/UI/crosshair.png"):
		mode7_crosshair_sprite.texture = load("res://Graphics/UI/crosshair.png")
		mode7_crosshair_sprite.scale = Vector2(0.08, 0.08)
	elif ResourceLoader.exists("res://Graphics/UI/reticle.svg"):
		mode7_crosshair_sprite.texture = load("res://Graphics/UI/reticle.svg")
		mode7_crosshair_sprite.scale = Vector2(0.45, 0.45)
	mode7_crosshair_sprite.modulate = Color(0.15, 0.95, 1.0, 0.85)
	mode7_crosshair.add_child(mode7_crosshair_sprite)
	add_child(mode7_crosshair)

func _get_meteor_under_crosshair(mouse_pos: Vector2) -> Node2D:
	if not has_node("Meteors"): return null
	var best_meteor: Node2D = null
	var best_dist: float = 85.0
	for m in $Meteors.get_children():
		if not is_instance_valid(m) or not m.visible: continue
		var dist = m.global_position.distance_to(mouse_pos)
		var m_scale = m.scale.x if "scale" in m else 1.0
		var threshold = maxf(40.0, 60.0 * m_scale)
		if dist <= threshold and dist < best_dist:
			best_dist = dist
			best_meteor = m
	return best_meteor

func _launch_3d_missile():
	if not is_mode7_radial or not has_node("Player") or not $Player.visible: return
	if mode7_missile_cooldown > 0.0: return
	mode7_missile_cooldown = 0.38
	var missile = mode7_missile_scene.instantiate()
	var start_pos = $Player.global_position + Vector2(0, -22)
	var aim_pos = get_global_mouse_position()
	var target = mode7_locked_meteor if (is_instance_valid(mode7_locked_meteor) and mode7_locked_meteor.visible) else null
	missile.setup(start_pos, aim_pos, target, $Meteors if has_node("Meteors") else null)
	add_child(missile)
	trigger_camera_shake(0.14)

func _unhandled_input(event: InputEvent):
	if is_mode7_radial:
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			_launch_3d_missile()

func _setup_volumetric_chase_ship():
	if not has_node("Player") or not $Player.has_node("PlayerImage"): return
	var p_img = $Player.get_node("PlayerImage")
	for c in volumetric_ship_layers:
		if is_instance_valid(c): c.queue_free()
	volumetric_ship_layers.clear()
	for i in range(1, 9):
		var slice = Sprite2D.new()
		slice.name = "VolumetricSlice_%d" % i
		slice.texture = p_img.texture
		slice.position = Vector2(0.0, -float(i) * 1.6)
		slice.z_index = p_img.z_index + i
		var t = float(i) / 8.0
		slice.modulate = Color.WHITE.lerp(Color(0.85, 1.15, 1.3), t * 0.35)
		slice.scale = Vector2(1.0 - t * 0.07, 1.0 - t * 0.04)
		$Player.add_child(slice)
		volumetric_ship_layers.append(slice)

func _spawn_special_powerup_meteor():
	var p_meteor = meteor_scene.instantiate()
	p_meteor.set_as_powerup_meteor()
	p_meteor.speed = 850
	if has_node("Meteors"):
		$Meteors.add_child(p_meteor)
	else:
		add_child(p_meteor)
	if not p_meteor.is_connected("collision", _on_meteor_collision):
		p_meteor.connect("collision", _on_meteor_collision)
