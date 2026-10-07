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
var anomaly_timer: Timer = null

# Illusion Nexus Map variables (Maps 7 & 8)
var is_illusion_depth: bool = false
var is_illusion_horizon: bool = false
var illusion_fake_ship_timer: float = 12.0
var player_clone_sprite: Sprite2D = null
var clone_wander_dir: Vector2 = Vector2.ZERO
var clone_pos_target: Vector2 = Vector2.ZERO
var illusion_clone_active: bool = false
var illusion_clone_timer: float = 0.0
var illusion_depth_meteor_timer: float = 2.0
var foreground_debris_list: Array[Sprite2D] = []

# Map 1 Inertial Drift Zone Elements
var drift_hud_scene: PackedScene = preload("res://Scenes/Endless/drift_hud.tscn")
var drift_hud_node: Control = null
var is_map_1_drift: bool = false

# Map 9 Star Fox Mode-7 True 2.5D Elements
var is_mode7_radial: bool = false
var mode7_floor_rect: ColorRect = null
var mode7_material: ShaderMaterial = null
var volumetric_ship_layers: Array[Sprite2D] = []
var mode7_missile_scene: PackedScene = preload("res://Scenes/Endless/mode7_missile.tscn")
var mode7_crosshair: Node2D = null
var mode7_crosshair_sprite: Sprite2D = null
var mode7_locked_meteor: Node2D = null
var mode7_missile_cooldown: float = 0.0

var health: float = 100.0
var max_health: float = 100.0
var next_detachment_score: int = 10000
var is_revive_pending: bool = false
var combo_count: int = 0
var combo_timer: float = 0.0
const COMBO_TIMEOUT: float = 1.6

# ── RRR: Galaga Formation Wave Trigger ────────────────────────────────────
var wave_count: int = 0              # incremented every enemy spawn cycle
var formation_active: bool = false
var formation_remaining: int = 0     # enemies still alive from current formation
var formation_bonus_awarded: bool = false

# ── RRR: Capture Pulse Boss (Dreadnought) ─────────────────────────────────
var kills_until_boss: int = 15       # spawn a Dreadnought every 15 kills
var capture_pulse_active: bool = false
var capture_pulse_timer: float = 0.0
const CAPTURE_PULSE_DISABLE_TIME: float = 3.0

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
	
	is_illusion_depth = current_map_data.get("is_illusion_depth", false)
	is_illusion_horizon = current_map_data.get("is_illusion_horizon", false)
	is_mode7_radial = current_map_data.get("is_mode7_radial", false)
	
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
	if is_25d and not is_mode7_radial:
		_setup_25d_space()
		
	# Setup Illusion Nexus Environment if Map 7 or 8
	if is_illusion_depth or is_illusion_horizon:
		_setup_illusion_environment()
		
	# Setup Map 1 Drift Environment (Frost Vignette & Drift HUD)
	if is_map_1_drift:
		_setup_map_1_drift_environment()

	# Setup Star Fox Mode-7 Hyperway Environment if Map 9
	if is_mode7_radial:
		_setup_mode7_hyperway()
	
	# Illusion Nexus: Map 8 Horizon Warp — apply shader to background
	if is_illusion_horizon and has_node("SpaceBackground"):
		var bg1 = $SpaceBackground.get_node_or_null("BG1")
		var bg2 = $SpaceBackground.get_node_or_null("BG2")
		var horizon_shader = load("res://Scenes/horizon_perspective.gdshader")
		if horizon_shader:
			var mat = ShaderMaterial.new()
			mat.shader = horizon_shader
			if bg1: bg1.material = mat
			if bg2: bg2.material = mat
	
	if has_node("MeteorTimer"):
		$MeteorTimer.wait_time = map_wait_time
		$MeteorTimer.start()
		
	if has_node("EnemyTimer"):
		if is_mode7_radial:
			$EnemyTimer.stop()
		else:
			$EnemyTimer.start()

		
	if has_node("Music"):
		if not $Music.finished.is_connected($Music.play):
			$Music.finished.connect($Music.play)
		$Music.play()
		
	# Display map announcement on UI
	if has_node("UI"):
		get_tree().call_group("ui", "show_warp_announcement", sec_key)
	
	# RRR: Connect Temporal Rewind signal
	if has_node("Player") and $Player.has_signal("rewind_triggered"):
		if not $Player.rewind_triggered.is_connected(_on_player_rewind):
			$Player.rewind_triggered.connect(_on_player_rewind)

func _setup_25d_space():
	# 1. Mount unified 2.5D space depth atmosphere (volumetric light shafts & multi-depth stardust)
	if space_depth_scene:
		space_depth_node = space_depth_scene.instantiate()
		add_child(space_depth_node)
		move_child(space_depth_node, 1) # Directly above SpaceBackground
		
	# 3. Energy Anomaly Periodic Spawner
	anomaly_timer = Timer.new()
	anomaly_timer.wait_time = 7.5
	anomaly_timer.autostart = true
	anomaly_timer.timeout.connect(_on_anomaly_timer_timeout)
	add_child(anomaly_timer)

func _setup_illusion_environment():
	_spawn_foreground_debris()
	if not anomaly_timer and energy_anomaly_scene:
		anomaly_timer = Timer.new()
		anomaly_timer.wait_time = 6.5
		anomaly_timer.autostart = true
		anomaly_timer.timeout.connect(_on_anomaly_timer_timeout)
		add_child(anomaly_timer)

func _spawn_foreground_debris() -> void:
	for c in foreground_debris_list:
		if is_instance_valid(c): c.queue_free()
	foreground_debris_list.clear()
	
	var rng = RandomNumberGenerator.new()
	var sides = [-1.0, 1.0]
	for i in range(2):
		var fg = Sprite2D.new()
		fg.name = "ForegroundDebris_%d" % i
		var tex_idx = rng.randi_range(1, 4)
		fg.texture = load("res://Graphics/PNG/Meteors/%d.png" % tex_idx)
		
		var sc = randf_range(2.4, 3.8)
		fg.scale = Vector2(sc, sc)
		fg.z_index = 20 # In front of all combat entities
		
		var side = sides[i]
		var px = 640.0 + side * randf_range(520.0, 680.0)
		var py = randf_range(540.0, 720.0)
		fg.global_position = Vector2(px, py)
		fg.modulate = Color(0.65, 0.6, 0.68, 0.9)
		
		if asteroid_25d_shader:
			var mat = ShaderMaterial.new()
			mat.shader = asteroid_25d_shader
			mat.set_shader_parameter("depth_haze", 0.0)
			if is_illusion_horizon:
				mat.set_shader_parameter("rim_glow_color", Color(0.85, 0.3, 1.0, 1.0))
			else:
				mat.set_shader_parameter("rim_glow_color", Color(0.1, 0.85, 1.0, 1.0))
			fg.material = mat
		add_child(fg)
		foreground_debris_list.append(fg)

func _setup_map_1_drift_environment():
	# Mount Drift HUD
	if drift_hud_scene:
		drift_hud_node = drift_hud_scene.instantiate()
		add_child(drift_hud_node)
		if has_node("Player") and $Player.has_signal("drift_updated"):
			$Player.drift_updated.connect(drift_hud_node.update_drift_status)

func _setup_mode7_hyperway():
	# 1. Mount Mode 7 perspective floor plane
	mode7_floor_rect = ColorRect.new()
	mode7_floor_rect.name = "Mode7FloorPlane"
	mode7_floor_rect.size = Vector2(1280.0, 360.0)
	mode7_floor_rect.position = Vector2(0.0, 360.0) # From horizon Y=360 (center) to screen bottom Y=720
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
	move_child(mode7_floor_rect, 1) # Directly above SpaceBackground
	
	# Mute normal laser sound in Map 9 so missile has sole audio presence
	if has_node("Player") and $Player.has_node("LaserSound"):
		$Player.get_node("LaserSound").volume_db = -80.0

	# 2. Setup volumetric stacked spacecraft
	_setup_volumetric_chase_ship()
	
	# 3. Setup Crosshair Reticle for Map 9
	_setup_mode7_crosshair()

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
	if not has_node("Meteors"):
		return null
	var best_meteor: Node2D = null
	var best_dist: float = 85.0
	for m in $Meteors.get_children():
		if not is_instance_valid(m) or not m.visible:
			continue
		var dist = m.global_position.distance_to(mouse_pos)
		var m_scale = m.scale.x if "scale" in m else 1.0
		var threshold = maxf(40.0, 60.0 * m_scale)
		if dist <= threshold and dist < best_dist:
			best_dist = dist
			best_meteor = m
	return best_meteor

func _launch_3d_missile():
	if not is_mode7_radial or not has_node("Player") or not $Player.visible:
		return
	if mode7_missile_cooldown > 0.0:
		return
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
	if not has_node("Player") or not $Player.has_node("PlayerImage"):
		return
	var p_img = $Player.get_node("PlayerImage")
	
	for c in volumetric_ship_layers:
		if is_instance_valid(c): c.queue_free()
	volumetric_ship_layers.clear()
	
	# Construct 8 stacked cross-section slices with micro-depth tints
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

func _process(delta):

	if Global.current_sector_id == "void" and Global.score >= next_detachment_score:
		next_detachment_score = ((Global.score / 10000) + 1) * 10000
		if health <= max_health * 0.2:
			var p = get_node_or_null("Player")
			if p and not p.has_rapid_fire and not p.has_spread_fire and not p.has_shield:
				if p.has_method("trigger_detachment_illusion"):
					p.trigger_detachment_illusion()
	if combo_timer > 0.0:
		combo_timer -= delta
		if combo_timer <= 0.0:
			combo_count = 0
			
	# RRR: Capture Pulse disable countdown
	if capture_pulse_active and has_node("Player"):
		capture_pulse_timer -= delta
		if capture_pulse_timer <= 0.0:
			capture_pulse_active = false
			$Player.set_control_enabled(true)
			if popup_scene:
				var popup = popup_scene.instantiate()
				popup.global_position = $Player.global_position + Vector2(0, -60)
				add_child(popup)
				popup.setup("ESCAPED!", Color(0.2, 1.0, 0.4))
			
	# Foreground Debris Parallax & Rotation
	if not foreground_debris_list.is_empty():
		var p_vel = $Player.velocity if has_node("Player") else Vector2.ZERO
		for fg in foreground_debris_list:
			if is_instance_valid(fg):
				fg.rotation += delta * 0.12
				fg.position -= p_vel * delta * 0.04
				fg.position.y = clampf(fg.position.y, 480.0, 750.0)
			
	# In 2.5D mode: dynamic pseudo-3D ship rolling foreshortening and altitude shadow
	if is_25d:
		if $Player.has_node("PlayerImage"):
			var p_img = $Player.get_node("PlayerImage")
			var bank = clampf($Player.velocity.x / 450.0, -1.0, 1.0)
			p_img.rotation = lerpf(p_img.rotation, bank * 0.28, delta * 10.0)
			var target_scale_x = 1.0 - abs(bank) * 0.16
			var pitch_offset = ($Player.velocity.y / 450.0) * -0.06
			p_img.scale = p_img.scale.lerp(Vector2(target_scale_x, 1.0 + pitch_offset), delta * 8.0)

	# Star Fox Mode-7 Hyperway updates (Map 9)
	if is_mode7_radial:
		if mode7_missile_cooldown > 0.0:
			mode7_missile_cooldown -= delta
			
		# Handle continuous or held left-click / shoot action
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

	# Illusion Nexus: Fake Ship Timer (Maps 7 & 8)
	if is_illusion_depth or is_illusion_horizon:
		illusion_fake_ship_timer -= delta
		if illusion_fake_ship_timer <= 0.0:
			illusion_fake_ship_timer = randf_range(14.0, 22.0)
			_trigger_single_player_illusion()
		
		# Animate the wandering clone while it is active
		if illusion_clone_active:
			illusion_clone_timer -= delta
			if player_clone_sprite and is_instance_valid(player_clone_sprite):
				clone_pos_target += clone_wander_dir * 480.0 * delta
				player_clone_sprite.global_position = player_clone_sprite.global_position.lerp(clone_pos_target, delta * 3.5)
				player_clone_sprite.rotation += clone_wander_dir.x * 2.5 * delta
				if player_clone_sprite.global_position.x < 48 or player_clone_sprite.global_position.x > 1232:
					clone_wander_dir.x *= -1
				if player_clone_sprite.global_position.y < 48 or player_clone_sprite.global_position.y > 672:
					clone_wander_dir.y *= -1
			if illusion_clone_timer <= 0.0:
				illusion_clone_active = false
				# Restore player visibility
				if has_node("Player") and $Player.has_node("PlayerImage"):
					var tw = create_tween()
					tw.tween_property($Player.get_node("PlayerImage"), "modulate:a", 1.0, 0.5)
				# Fade and free clone
				if player_clone_sprite and is_instance_valid(player_clone_sprite):
					var tw2 = create_tween()
					tw2.tween_property(player_clone_sprite, "modulate:a", 0.0, 0.5)
					tw2.tween_callback(player_clone_sprite.queue_free)
					player_clone_sprite = null
	
	# Illusion Nexus: Z-Depth special meteor timer (Map 7 only)
	if is_illusion_depth:
		illusion_depth_meteor_timer -= delta
		if illusion_depth_meteor_timer <= 0.0:
			illusion_depth_meteor_timer = randf_range(1.8, 4.0)
			_spawn_runner_z_depth_meteor()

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

func _trigger_single_player_illusion():
	if not has_node("Player"):
		return
	var p = $Player
	# Find the player sprite (PlayerImage for solo mode)
	var p_img = p.get_node_or_null("PlayerImage")
	if not p_img:
		return
	if illusion_clone_active:
		illusion_clone_timer = 6.0
		return
	illusion_clone_active = true
	illusion_clone_timer = 6.0
	# Spawn wandering clone
	if player_clone_sprite != null and is_instance_valid(player_clone_sprite):
		player_clone_sprite.queue_free()
	player_clone_sprite = Sprite2D.new()
	player_clone_sprite.texture = p_img.texture
	player_clone_sprite.top_level = true
	player_clone_sprite.global_position = p.global_position
	player_clone_sprite.global_rotation = p.rotation
	add_child(player_clone_sprite)
	clone_pos_target = p.global_position
	var ang = randf() * TAU
	clone_wander_dir = Vector2(cos(ang), sin(ang))
	# Fade out real ship sprite
	var tw = create_tween()
	tw.tween_property(p_img, "modulate:a", 0.0, 0.3)

func _spawn_runner_z_depth_meteor():
	var sprite = Sprite2D.new()
	var rng = RandomNumberGenerator.new()
	var tex_path = "res://Graphics/PNG/Meteors/%d.png" % rng.randi_range(1, 4)
	if ResourceLoader.exists(tex_path):
		sprite.texture = load(tex_path)
	sprite.global_position = Vector2(randf_range(100.0, 1180.0), randf_range(80.0, 600.0))
	sprite.scale = Vector2(0.08, 0.08)
	sprite.z_index = -8
	sprite.modulate = Color(0.65, 0.85, 1.0, 0.35)
	
	if asteroid_25d_shader:
		var mat = ShaderMaterial.new()
		mat.shader = asteroid_25d_shader
		mat.set_shader_parameter("depth_haze", 0.6)
		mat.set_shader_parameter("rim_glow_color", Color(0.1, 0.85, 1.0, 1.0))
		sprite.material = mat
		
	add_child(sprite)
	
	var shadow = Sprite2D.new()
	shadow.texture = sprite.texture
	shadow.modulate = Color(0.01, 0.01, 0.04, 0.35)
	shadow.position = Vector2(-16.0, 24.0)
	shadow.scale = Vector2(0.88, 0.88)
	shadow.z_index = -1
	sprite.add_child(shadow)
	
	# Phase 1: Grow from background, opacity rises
	var tw = create_tween().set_parallel(true)
	tw.tween_property(sprite, "scale", Vector2(1.2, 1.2), 2.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_property(sprite, "modulate:a", 1.0, 2.0)
	if sprite.material is ShaderMaterial:
		tw.tween_method(func(v: float): sprite.material.set_shader_parameter("depth_haze", v), 0.6, 0.0, 2.4)
		
	# Phase 2: Brief collision window then pass the camera
	var tw2 = create_tween()
	tw2.tween_interval(2.4)
	tw2.tween_callback(func():
		sprite.z_index = 12
		if has_node("Player"):
			var dist = sprite.global_position.distance_to($Player.global_position)
			if dist < 65.0:
				_on_meteor_collision()
	)
	tw2.tween_property(sprite, "scale", Vector2(3.8, 3.8), 0.9)
	tw2.parallel().tween_property(sprite, "modulate:a", 0.0, 0.9)
	tw2.tween_callback(sprite.queue_free)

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
	
	if is_mode7_radial:
		# Mode-7 radial pseudo-3D handles depth, radial trajectory, scale, and shaders autonomously
		return
	
	var raw_speed = randi_range(220, 460)
	meteor.speed = int(raw_speed * map_speed_multiplier) + mini(int(Global.score * 0.04), 100)
	
	# In Map 1: 28% chance of spawning Frozen Magnetic Bumper Asteroids
	if is_map_1_drift and randf() < 0.28:
		meteor.set_as_bumper()
	
	if is_25d or is_illusion_depth or is_illusion_horizon:
		# Full screen width spawn
		var rx = randf_range(60, 1220)
		var ry = randf_range(-120, -50)
		meteor.position = Vector2(rx, ry)
		meteor.direction_x = randf_range(-0.35, 0.35)
		
		# 3D Directional faceted lighting
		if meteor.has_node("MeteorBrownBig1") and asteroid_25d_shader:
			var mat = ShaderMaterial.new()
			mat.shader = asteroid_25d_shader
			if is_illusion_horizon:
				mat.set_shader_parameter("rim_glow_color", Color(0.85, 0.3, 1.0, 1.0))
				mat.set_shader_parameter("haze_color", Color(0.2, 0.05, 0.35, 1.0))
			else:
				mat.set_shader_parameter("rim_glow_color", Color(0.1, 0.85, 1.0, 1.0))
				mat.set_shader_parameter("haze_color", Color(0.05, 0.25, 0.45, 1.0))
			meteor.get_node("MeteorBrownBig1").material = mat
			
			if not meteor.has_node("DepthShadow") and not meteor.has_node("IllusionDepthShadow"):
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
	if not energy_anomaly_scene or not (is_25d or is_illusion_depth or is_illusion_horizon):
		return
	var anomaly = energy_anomaly_scene.instantiate()
	var rx = randf_range(120, 1160)
	var ry = -40.0
	anomaly.position = Vector2(rx, ry)
	anomaly.drift_dir = Vector2(randf_range(-0.2, 0.2), 1.0).normalized()
	add_child(anomaly)

func _on_enemy_timer_timeout():
	if is_mode7_radial:
		return
	
	wave_count += 1
	# RRR: Every 5th wave spawn a Galaga V-formation
	if wave_count % 5 == 0:
		_spawn_galaga_formation()
	else:
		var enemy = enemy_scene.instantiate()
		add_child(enemy)
	
	if has_node("EnemyTimer"):
		if Global.current_sector_id == "ghost":
			$EnemyTimer.wait_time = clampf(2.5 - (Global.score * 0.001), 1.0, 2.5)
		else:
			$EnemyTimer.wait_time = clampf(9.0 - (Global.score * 0.001), 5.5, 9.0)
		$EnemyTimer.start()

# ── RRR: Galaga Formation ───────────────────────────────────────────────────────
func _spawn_galaga_formation() -> void:
	var formation_xs: Array = [320.0, 470.0, 640.0, 810.0, 960.0]
	formation_remaining = formation_xs.size()
	formation_active = true
	formation_bonus_awarded = false
	
	for cx in formation_xs:
		var enemy = enemy_scene.instantiate()
		add_child(enemy)
		enemy.is_formation = true
		enemy.setup_as_formation(cx, 220.0)
	
	# Announce
	if popup_scene:
		var popup = popup_scene.instantiate()
		popup.global_position = Vector2(640.0, 90.0)
		add_child(popup)
		popup.setup("GALAGA FORMATION INCOMING!", Color(1.0, 0.75, 0.0))
	trigger_camera_shake(0.3)

func on_formation_kill() -> void:
	if not formation_active:
		return
	formation_remaining -= 1
	if formation_remaining <= 0:
		formation_active = false
		if not formation_bonus_awarded:
			formation_bonus_awarded = true
			var bonus: int = maxi(600, int(Global.score * 0.08))
			Global.score += bonus
			get_tree().call_group('ui', '_update_score', Global.score)
			if popup_scene:
				var popup = popup_scene.instantiate()
				popup.global_position = Vector2(640.0, 180.0)
				add_child(popup)
				popup.setup("FORMATION BONUS! x3  +%d" % bonus, Color(1.0, 0.45, 0.0))
			trigger_camera_shake(0.6)

func on_formation_escape() -> void:
	# A formation enemy reached the bottom without being destroyed
	if formation_active:
		formation_remaining -= 1
		if formation_remaining <= 0:
			formation_active = false

# ── RRR: Capture Pulse Boss ──────────────────────────────────────────────────────
func _spawn_capture_boss() -> void:
	# Don’t spawn a boss while one is likely still alive
	if get_tree().get_nodes_in_group("enemies").any(func(e): return "is_dreadnought" in e and e.is_dreadnought):
		kills_until_boss = 5   # retry sooner
		return
	var boss = enemy_scene.instantiate()
	boss.is_dreadnought = true
	add_child(boss)
	if popup_scene:
		var popup = popup_scene.instantiate()
		popup.global_position = Vector2(640.0, 90.0)
		add_child(popup)
		popup.setup("⚠ DREADNOUGHT INCOMING!", Color(1.0, 0.15, 0.15))
	trigger_camera_shake(0.6)

func _on_capture_pulse_hit() -> void:
	if not has_node("Player") or is_revive_pending:
		return
	# Shield absorbs the pulse
	if $Player.has_shield:
		$Player.break_shield()
		if popup_scene:
			var popup = popup_scene.instantiate()
			popup.global_position = $Player.global_position + Vector2(0, -55)
			add_child(popup)
			popup.setup("SHIELD BLOCKED PULSE!", Color(0.4, 0.8, 1.0))
		return
	# Invulnerable (just revived) also blocks it
	if $Player.is_invulnerable or capture_pulse_active:
		return
	
	capture_pulse_active = true
	capture_pulse_timer = CAPTURE_PULSE_DISABLE_TIME
	$Player.set_control_enabled(false)
	
	if popup_scene:
		var popup = popup_scene.instantiate()
		popup.global_position = $Player.global_position + Vector2(0, -60)
		add_child(popup)
		popup.setup("CAPTURE PULSE! CONTROLS LOCKED 3s", Color(0.0, 1.0, 1.0))
	trigger_camera_shake(0.85)
	if has_node("PostProcessingOverlay"):
		$PostProcessingOverlay.trigger_damage_flash(0.6)

func register_kill(pos: Vector2, base_points: int, _kill_type: String):
	combo_timer = COMBO_TIMEOUT
	var max_combo = 8
	combo_count = mini(combo_count + 1, max_combo)
	
	var awarded_points = base_points * combo_count
	Global.score += awarded_points
	get_tree().call_group('ui', '_update_score', Global.score)
	
	# RRR: Dreadnought kill counter — spawn boss every 15 kills
	if _kill_type == "ENEMY" and not is_mode7_radial:
		kills_until_boss -= 1
		if kills_until_boss <= 0:
			kills_until_boss = 15
			_spawn_capture_boss()
	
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
	if $Player.has_method("set_control_enabled"):
		$Player.set_control_enabled(false)
	$Player.is_invulnerable = true
	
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
	if mode7_crosshair and is_instance_valid(mode7_crosshair):
		mode7_crosshair.show()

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
	if mode7_crosshair and is_instance_valid(mode7_crosshair):
		mode7_crosshair.hide()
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
	if is_mode7_radial:
		_spawn_special_powerup_meteor()
		return
	if Global.current_sector_id == "ghost":
		return
	var random_powerup_scene = powerup_scenes.pick_random()
	var powerup = random_powerup_scene.instantiate()
	add_child(powerup)
	
	var width = ProjectSettings.get_setting("display/window/size/viewport_width")
	var rng = RandomNumberGenerator.new()
	var random_x = rng.randi_range(50, width - 50)
	powerup.position = Vector2(random_x, -25)

func _spawn_special_powerup_meteor():
	var meteor = meteor_scene.instantiate()
	var base_speed = randi_range(200, 360)
	var final_speed = int(base_speed * map_speed_multiplier) + int(min(Global.score * 0.04, 100))
	meteor.set("speed", final_speed)
	
	if has_node("Meteors"):
		$Meteors.add_child(meteor)
	else:
		add_child(meteor)
		
	if not meteor.is_connected("collision", _on_meteor_collision):
		meteor.connect("collision", _on_meteor_collision)
		
	meteor.set_as_powerup_meteor()

func _on_player_health_collected():
	if health < max_health:
		health = minf(max_health, health + 30.0)
		get_tree().call_group('ui', '_set_health', health)
		var popup = popup_scene.instantiate()
		popup.global_position = $Player.global_position + Vector2(0, -30)
		add_child(popup)
		popup.setup("+30 HP", Color(0.2, 1.0, 0.4))
		if has_node("PostProcessingOverlay"):
			$PostProcessingOverlay.set_critical_hull(health <= 35.0)

# RRR: Temporal Rewind — restores health + EMP screen clear + camera shake
func _on_player_rewind() -> void:
	# Restore 30 HP (capped at max)
	health = minf(max_health, health + 30.0)
	get_tree().call_group('ui', '_set_health', health)
	if has_node("PostProcessingOverlay"):
		$PostProcessingOverlay.set_critical_hull(health <= 35.0)
	
	# Clear all hazards on screen (EMP effect on rewind)
	_trigger_emp_screen_clear()
	
	# Announce in the HUD
	if popup_scene and has_node("Player"):
		var popup = popup_scene.instantiate()
		popup.global_position = $Player.global_position + Vector2(0, -75)
		add_child(popup)
		popup.setup("SIMULATION REWIND", Color(0.2, 1.0, 3.0))
	
	trigger_camera_shake(1.0)

func _on_player_bomb_used():
	var screen_pos = $Player.get_global_transform_with_canvas().origin if has_node("Player") else Vector2(640, 360)
	var explosion = explosion_scene.instantiate()
	explosion.explosion_position = screen_pos
	add_child(explosion)
	
	if has_node("PostProcessingOverlay"):
		$PostProcessingOverlay.trigger_emp_shockwave(screen_pos, 0.7)
		
	_trigger_emp_screen_clear()
