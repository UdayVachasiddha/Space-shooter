extends Area2D

var speed: int
var rotation_speed: int
var direction_x: float

signal collision 
var can_collide := true
enum GhostType { NONE, BREAKABLE, BACKGROUND, POWERUP, SHRAPNEL, SPECIAL }
var ghost_type: GhostType = GhostType.NONE
var is_chaos_meteor := false
var chaos_time_passed: float = 0.0
var destroyed_by_player := false

# Story Mode Matrix Glitch properties
var is_story_glitched: bool = false
var glitch_jitter_timer: float = 0.0

# Map 1 Inertial Drift Zone Bumper Asteroid & Grazing properties
var is_bumper: bool = false
var is_grazed: bool = false
var bumper_pulse_timer: float = 0.0

# 2.5D Illusion Depth properties (Sectors 7 & 8)
var depth_z: float = 0.5
var is_illusion_depth_meteor: bool = false
var depth_shadow_sprite: Sprite2D = null
var shadow_offset_vec: Vector2 = Vector2(-12.0, 18.0)

# True 2.5D Mode-7 Perspective Properties (Map 9)
var is_radial_3d: bool = false
var virtual_pos: Vector3 = Vector3.ZERO
var radial_velocity: Vector3 = Vector3.ZERO
var is_special_powerup_meteor: bool = false
var powerup_pulse_time: float = 0.0

func set_as_powerup_meteor() -> void:
	is_special_powerup_meteor = true
	modulate = Color(2.2, 1.8, 0.4, 1.0)
	if has_node("MeteorBrownBig1") and $MeteorBrownBig1.material is ShaderMaterial:
		$MeteorBrownBig1.material.set_shader_parameter("rim_glow_color", Color(1.0, 0.85, 0.1, 1.0))
		$MeteorBrownBig1.material.set_shader_parameter("haze_color", Color(0.4, 0.25, 0.05, 1.0))
	if not has_node("PowerupAura"):
		var aura = CPUParticles2D.new()
		aura.name = "PowerupAura"
		aura.amount = 20
		aura.lifetime = 0.65
		aura.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
		aura.emission_sphere_radius = 32.0
		aura.gravity = Vector2.ZERO
		aura.initial_velocity_min = 15.0
		aura.initial_velocity_max = 40.0
		aura.scale_amount_min = 3.0
		aura.scale_amount_max = 6.0
		aura.color = Color(1.0, 0.9, 0.25, 0.95)
		add_child(aura)

func set_as_bumper() -> void:
	is_bumper = true
	modulate = Color(0.35, 1.4, 2.2, 1.0)
	if has_node("MeteorBrownBig1"):
		$MeteorBrownBig1.self_modulate = Color(0.4, 1.2, 2.0, 1.0)
	var aura = Sprite2D.new()
	aura.name = "BumperAura"
	aura.texture = load("res://Graphics/PNG/Effects/shield3.png")
	aura.scale = Vector2(1.15, 1.15)
	aura.modulate = Color(0.2, 1.0, 1.8, 0.45)
	add_child(aura)

func _ready():
	var rng := RandomNumberGenerator.new()
	
	ghost_type = GhostType.NONE
	is_chaos_meteor = false
	
	var path: String = "res://Graphics/PNG/Meteors/" + str(rng.randi_range(1,4)) + ".png"
	if Global.is_story_mode:
		path = "res://Graphics/PNG/Meteors/meteorGrey_big" + str(rng.randi_range(1, 4)) + ".png"
	
	if Global.current_sector_id == "ghost":
		if has_meta("is_shrapnel"):
			ghost_type = GhostType.NONE
		else:
			var r = rng.randf()
			if r < 0.40: # 40% chance to be the special ghost meteor
				ghost_type = GhostType.SPECIAL
			elif r < 0.55:
				ghost_type = GhostType.BACKGROUND
				z_index = -10
				scale *= 0.6
				collision_layer = 0
				collision_mask = 0
			elif r < 0.75:
				ghost_type = GhostType.SHRAPNEL
			elif r < 0.95:
				ghost_type = GhostType.BREAKABLE
			else:
				ghost_type = GhostType.NONE
				
		if ghost_type != GhostType.NONE:
			var mat = ShaderMaterial.new()
			mat.shader = load("res://Scenes/meteor_torn.gdshader")
			$MeteorBrownBig1.material = mat
			
	elif Global.current_sector_id == "chaos":
		is_chaos_meteor = true
		var enemy_colors = ["Black", "Blue", "Green", "Red"]
		
		# If it's a special type, make it strictly Red to stand out
		if has_meta("chaos_special_type"):
			path = "res://Graphics/PNG/Enemies/enemyRed" + str(rng.randi_range(1, 5)) + ".png"
			modulate = Color(1.5, 0.8, 0.8, 1.0) # Highlight it
		else:
			path = "res://Graphics/PNG/Enemies/enemy" + enemy_colors.pick_random() + str(rng.randi_range(1, 5)) + ".png"
		
	$MeteorBrownBig1.texture = load(path)
	
	#start positon
	var width = get_viewport().get_visible_rect().size[0]
	var random_x = rng.randi_range(0, width)
	var random_y = rng.randi_range(-150, -50)
	if not has_meta("is_shrapnel"):
		position = Vector2(random_x, random_y)
	
	#speed / rotation / direction with sector speed scaling
	var speed_mult = Global.get_sector_speed_multiplier()
	if ghost_type == GhostType.SPECIAL: speed_mult *= 3.0
	if not has_meta("is_shrapnel"):
		speed = int(rng.randi_range(200, 500) * speed_mult)
		direction_x = rng.randf_range(-1, 1)
	rotation_speed = rng.randi_range(40,100)
	
	# Sector-thematic meteor visual adaptation
	if Global.is_story_mode:
		modulate = Color(1.15, 1.15, 1.15, 1.0) # Always uniform white across all 5 story chapters
	else:
		var sec = Global.current_sector_id
		if sec == "corona":
			modulate = Color(1.25, 0.75, 0.45) # Solar baked glowing rock
		elif sec == "void":
			modulate = Color(0.85, 0.65, 1.25) # Cyber void crystallized obsidian
		elif sec == "cygnus":
			modulate = Color(0.85, 1.1, 1.25) # Radiant ionized dust
		elif sec in ["illusion_depth", "illusion_horizon"]:
			is_illusion_depth_meteor = true
			depth_z = rng.randf() # 0.0 (far away) to 1.0 (near camera)
			var depth_scale = lerpf(0.35, 1.25, depth_z)
			scale = Vector2(depth_scale, depth_scale)
			z_index = int(lerpf(-5, 6, depth_z))
			
			# Speed perspective: distant meteors move slower across screen
			speed = int(lerpf(130.0, 490.0, depth_z) * speed_mult)
			
			# 3D Normal Shading & Rim Lighting
			var shader_res = load("res://Scenes/Endless/asteroid_25d.gdshader")
			if shader_res and has_node("MeteorBrownBig1"):
				var mat = ShaderMaterial.new()
				mat.shader = shader_res
				if sec == "illusion_horizon":
					mat.set_shader_parameter("light_direction", Vector3(0.65, -0.55, 0.80))
					mat.set_shader_parameter("rim_glow_color", Color(0.85, 0.3, 1.0, 1.0))
					mat.set_shader_parameter("haze_color", Color(0.2, 0.05, 0.35, 1.0))
				else:
					mat.set_shader_parameter("light_direction", Vector3(0.55, -0.65, 0.75))
					mat.set_shader_parameter("rim_glow_color", Color(0.1, 0.85, 1.0, 1.0))
					mat.set_shader_parameter("haze_color", Color(0.05, 0.25, 0.45, 1.0))
				mat.set_shader_parameter("depth_haze", lerpf(0.65, 0.0, depth_z))
				$MeteorBrownBig1.material = mat
				
			# 2.5D Ground-Plane Drop Shadow (Blurred offset sprite)
			if has_node("MeteorBrownBig1"):
				depth_shadow_sprite = Sprite2D.new()
				depth_shadow_sprite.name = "DepthShadow"
				depth_shadow_sprite.texture = $MeteorBrownBig1.texture
				var s_dist = lerpf(8.0, 26.0, depth_z)
				shadow_offset_vec = Vector2(-s_dist * 0.7, s_dist)
				depth_shadow_sprite.top_level = true
				depth_shadow_sprite.global_position = global_position + shadow_offset_vec
				depth_shadow_sprite.scale = scale * 0.92
				depth_shadow_sprite.modulate = Color(0.01, 0.01, 0.04, lerpf(0.28, 0.65, depth_z))
				depth_shadow_sprite.z_index = z_index - 1
				
				var blur_shader = load("res://Scenes/Endless/blur_dof.gdshader")
				if blur_shader:
					var bmat = ShaderMaterial.new()
					bmat.shader = blur_shader
					bmat.set_shader_parameter("blur_amount", lerpf(0.6, 2.6, 1.0 - depth_z))
					depth_shadow_sprite.material = bmat
				add_child(depth_shadow_sprite)
		elif sec == "mode7_hyperway" or (Global.is_runner_mode and Global.selected_runner_map == 9):
			is_radial_3d = true
			can_collide = false
			var spawn_x = rng.randf_range(-520.0, 520.0)
			var spawn_y = rng.randf_range(-120.0, 320.0)
			virtual_pos = Vector3(spawn_x, spawn_y, RadialProjection25D.Z_HORIZON)
			var forward_spd = float(speed) * 1.85
			radial_velocity = Vector3(spawn_x * 0.14, spawn_y * 0.14, -forward_spd)
			var proj = RadialProjection25D.project(virtual_pos)
			position = proj.screen_pos
			var s = clampf(proj.scale, 0.05, 1.4)
			scale = Vector2(s, s)
			modulate = Color(0.85, 1.2, 1.4)
			
			var shader_res = load("res://Scenes/Endless/asteroid_25d.gdshader")
			if shader_res and has_node("MeteorBrownBig1"):
				var mat = ShaderMaterial.new()
				mat.shader = shader_res
				mat.set_shader_parameter("light_direction", Vector3(0.5, -0.6, 0.8))
				mat.set_shader_parameter("rim_glow_color", Color(0.2, 0.95, 1.0, 1.0))
				mat.set_shader_parameter("haze_color", Color(0.02, 0.2, 0.45, 1.0))
				mat.set_shader_parameter("depth_haze", 0.5)
				$MeteorBrownBig1.material = mat
		else:
			modulate = Color(1.0, 1.0, 1.0)
	
func _process(delta):
	if is_radial_3d:
		virtual_pos += radial_velocity * delta
		rotation_degrees += rotation_speed * delta
		var proj = RadialProjection25D.project(virtual_pos)
		position = proj.screen_pos
		var s = clampf(proj.scale, 0.04, 1.4)
		scale = Vector2(s, s)
		
		if is_special_powerup_meteor:
			powerup_pulse_time += delta * 6.0
			var pulse = 1.0 + sin(powerup_pulse_time) * 0.18
			modulate = Color(2.2 * pulse, 1.8 * pulse, 0.35 * pulse, clampf(proj.depth_factor * 1.8, 0.4, 1.0))
		else:
			modulate.a = clampf(proj.depth_factor * 1.6, 0.25, 1.0)
		
		# Atmospheric depth haze clears as asteroid nears camera plane
		if has_node("MeteorBrownBig1") and $MeteorBrownBig1.material is ShaderMaterial:
			$MeteorBrownBig1.material.set_shader_parameter("depth_haze", clampf(virtual_pos.z / RadialProjection25D.Z_HORIZON, 0.0, 0.6))
		
		# Collision window: only collidable with player ship when crossing camera plane
		can_collide = (virtual_pos.z >= -35.0 and virtual_pos.z <= 90.0)
		
		if virtual_pos.z < RadialProjection25D.Z_CLIP_NEAR:
			queue_free()
		return

	if ghost_type == GhostType.SHRAPNEL:
		if randf() < (0.01 * delta * 60.0): # ~1% chance per frame at 60fps to shatter
			_spawn_shrapnel()
			queue_free()
			return
			
	if is_illusion_depth_meteor and depth_shadow_sprite and is_instance_valid(depth_shadow_sprite):
		depth_shadow_sprite.global_position = global_position + shadow_offset_vec
		depth_shadow_sprite.global_rotation = global_rotation
		depth_shadow_sprite.scale = scale * 0.92
		
	if is_chaos_meteor:
		var special_type = 0
		if has_meta("chaos_special_type"):
			special_type = get_meta("chaos_special_type")
			
		if special_type > 0:
			chaos_time_passed += delta
			position.x += sin(chaos_time_passed * 2.0) * 150.0 * delta # side-to-side
			position.y += speed * delta * 0.7 # Slower to allow player reaction
			rotation_degrees += rotation_speed * delta
			
			var level = get_tree().current_scene
			if special_type == 1:
				# Type 1: Shoot lasers in all directions
				var laser_cd = get_meta("chaos_laser_cd") if has_meta("chaos_laser_cd") else 1.0
				laser_cd -= delta
				if laser_cd <= 0.0:
					laser_cd = 0.8
					if level and level.has_node("Lasers"):
						var laser_scene = preload("res://Scenes/enemy_laser.tscn")
						for i in range(8):
							var laser = laser_scene.instantiate()
							laser.rotation = i * PI / 4.0
							laser.position = global_position
							if "laser_modulate" in laser:
								laser.laser_modulate = Color(1.0, 0.2, 0.2)
							level.get_node("Lasers").add_child(laser)
				set_meta("chaos_laser_cd", laser_cd)
			elif special_type == 2:
				# Type 2: Explode on proximity
				if level and level.has_node("Player"):
					var player = level.get_node("Player")
					var dist = global_position.distance_to(player.global_position)
					if dist < 180.0 and global_position.y < player.global_position.y:
						if can_collide:
							collision.emit()
							explode()
		else:
			# Normal chaos meteor: behaves exactly like a meteor
			var move_dir = Vector2(direction_x, 1.0).normalized()
			position += move_dir * speed * delta
			rotation_degrees += rotation_speed * delta
	else:
		var move_dir = Vector2(direction_x, 1.0).normalized()
		position += move_dir * speed * delta
		rotation_degrees += rotation_speed * delta
	
	# Story Mode matrix glitch jitter
	if is_story_glitched:
		glitch_jitter_timer += delta
		if glitch_jitter_timer >= 1.6:
			glitch_jitter_timer = 0.0
			if randf() < 0.65:
				$MeteorBrownBig1.position = Vector2(randf_range(-4.0, 4.0), randf_range(-4.0, 4.0))
				await get_tree().create_timer(0.06).timeout
				if is_instance_valid(self) and has_node("MeteorBrownBig1"):
					$MeteorBrownBig1.position = Vector2(1, 2)
	
	# Bumper aura rotation and pulse
	if is_bumper and has_node("BumperAura"):
		bumper_pulse_timer += delta * 3.5
		var aura_node = get_node("BumperAura")
		aura_node.rotation_degrees += delta * 45.0
		var s = 1.15 + sin(bumper_pulse_timer) * 0.1
		aura_node.scale = Vector2(s, s)
		
	# Despawn when far off-screen to avoid leaking memory
	var view_size = get_viewport_rect().size
	if position.y > view_size.y + 100 or position.x < -200 or position.x > view_size.x + 200:
		queue_free()

func _on_body_entered(_body):
	if is_story_glitched:
		return
	
	if not can_collide:
		return
	if ghost_type == GhostType.BACKGROUND:
		return
	if ghost_type == GhostType.POWERUP:
		if _body.name == "Player":
			if _body.has_method("collect_powerup"):
				var rng = RandomNumberGenerator.new()
				_body.collect_powerup(rng.randi_range(0, 4))
			queue_free()
		return
	if is_bumper and _body.is_in_group("player"):
		_handle_bumper_ricochet(_body)
		return
	if _body.name == "GhostShip":
		if can_collide:
			collision.emit()
			explode()
		return
	
	if ghost_type == GhostType.SPECIAL:
		if _body.name == "Player" and _body.has_method("activate_ghost_state"):
			_body.call_deferred("activate_ghost_state")
		queue_free()
		return

	if _body.name == "Player" and _body.has_method("is_in_shadow_state") and _body.is_in_shadow_state():
		return

	if can_collide:
		collision.emit()
		explode()

func _handle_bumper_ricochet(player_node: Node2D) -> void:
	var bounce_dir = (player_node.global_position - global_position).normalized()
	if bounce_dir == Vector2.ZERO:
		bounce_dir = Vector2.UP
	
	var base_spd = player_node.speed if "speed" in player_node else 500.0
	var current_spd = player_node.velocity.length() if "velocity" in player_node else base_spd
	var launch_vel = bounce_dir * maxf(base_spd * 1.65, current_spd * 1.35)
	
	if player_node.has_method("apply_bumper_impulse"):
		player_node.apply_bumper_impulse(launch_vel)
	elif "velocity" in player_node:
		player_node.velocity = launch_vel
		
	# Bumper visual recoil and cyan flash
	position -= bounce_dir * 25.0
	var orig_mod = modulate
	modulate = Color(2.5, 3.5, 4.0, 1.0)
	var tw = create_tween()
	tw.tween_property(self, "modulate", orig_mod, 0.25)
	
	# Audio bounce effect
	var sfx = AudioStreamPlayer2D.new()
	sfx.stream = preload("res://Audio/sfx_zap.ogg")
	sfx.pitch_scale = randf_range(1.2, 1.5)
	add_child(sfx)
	sfx.play()
	sfx.finished.connect(sfx.queue_free)
	
	# Camera trauma punch
	get_tree().call_group("camera", "add_trauma", 0.28)
	
	# Award score & show popup
	Global.score += 100
	get_tree().call_group('ui', '_update_score', Global.score)
	
	var level = get_tree().current_scene
	if level and "popup_scene" in level and level.popup_scene:
		var popup = level.popup_scene.instantiate()
		popup.global_position = global_position
		level.add_child(popup)
		popup.setup("BUMPER +100!", Color(0.2, 0.95, 1.0))

func _on_area_entered(area):
	if is_story_glitched:
		return
	if area.is_in_group("wormholes") or "destination_sector" in area:
		return
	if not (area.is_in_group("lasers") or "laser_modulate" in area or area.name.to_lower().begins_with("laser")):
		return
		
	# In True 2.5D Mode-7 (Sector 9): Check if laser and asteroid share the same depth slice
	if is_radial_3d and "virtual_pos" in area and "is_radial_3d" in area and area.is_radial_3d:
		var depth_delta = absf(area.virtual_pos.z - virtual_pos.z)
		if depth_delta > 160.0:
			return # Laser is passing in front of or behind the asteroid in 3D depth!

	var hit_color = Color(0.4, 1.8, 3.2)
	if "laser_modulate" in area:
		hit_color = area.laser_modulate
	var hit_scene = preload("res://Scenes/laser_hit_effect.tscn")
	var spark = hit_scene.instantiate()
	spark.global_position = area.global_position
	get_parent().add_child(spark)
	spark.setup(hit_color, Vector2.DOWN)
	
	area.queue_free()
	destroyed_by_player = true
	explode()

func explode():
	if is_story_glitched or (not can_collide and not is_radial_3d):
		return
	can_collide = false
	is_radial_3d = false
	$CollisionShape2D.set_deferred("disabled", true)
	$ExplosionSound.pitch_scale = randf_range(0.85, 1.2)
	$ExplosionSound.play()
	$MeteorBrownBig1.hide()
	if depth_shadow_sprite and is_instance_valid(depth_shadow_sprite):
		depth_shadow_sprite.hide()
		depth_shadow_sprite.queue_free()
		depth_shadow_sprite = null
	
	if Global.current_sector_id == "ghost":
		_spawn_black_residue()
		if destroyed_by_player:
			var pow_script = load("res://Scenes/pow_effect.gd")
			if pow_script:
				var pow_node = pow_script.new()
				pow_node.position = position
				get_parent().call_deferred("add_child", pow_node)
		
		if destroyed_by_player and randf() < 0.45:
			_spawn_powerup()
	elif is_chaos_meteor:
		var death_effect_scene = load("res://Scenes/enemy_death_effect.tscn")
		var effect = death_effect_scene.instantiate()
		effect.global_position = global_position
		get_parent().add_child(effect)
	else:
		if has_node("DebrisParticles"):
			$DebrisParticles.emitting = true
		
	# Report kill to Level for score and popup
	var level = get_tree().current_scene
	if level and level.has_method("register_kill"):
		level.register_kill(global_position, 20, "METEOR")
		
	# Camera shake punch on each meteor explosion
	get_tree().call_group("camera", "add_trauma", 0.18)
	
	if is_special_powerup_meteor:
		_grant_powerup_reward()
	else:
		# Drop Star Credits and rare Quantum Keys
		_spawn_drops()
	
	await get_tree().create_timer(0.5).timeout
	queue_free()

func _grant_powerup_reward() -> void:
	var level = get_tree().current_scene
	if not level:
		return
	var player = level.get_node_or_null("Player")
	if not player or not player.has_method("collect_powerup"):
		return
		
	var p_type = randi_range(0, 4)
	if "health" in level and "max_health" in level and level.health < level.max_health * 0.45:
		p_type = [0, 1].pick_random()
		
	player.collect_powerup(p_type)
	
	var p_names = ["SHIELD RECHARGE!", "+30 HULL REPAIR!", "QUANTUM BOMB!", "RAPID PLASMA!", "SPREAD CANNON!"]
	var p_colors = [Color(0.2, 0.9, 1.0), Color(0.2, 1.0, 0.4), Color(1.0, 0.35, 0.2), Color(1.0, 0.9, 0.15), Color(1.0, 0.4, 0.9)]
	if "popup_scene" in level and level.popup_scene:
		var popup = level.popup_scene.instantiate()
		popup.global_position = global_position
		level.add_child(popup)
		popup.setup("★ " + p_names[p_type] + " ★", p_colors[p_type])
		
	var sfx = AudioStreamPlayer.new()
	sfx.stream = preload("res://Audio/sfx_shieldUp.ogg")
	sfx.pitch_scale = 1.3
	sfx.volume_db = 3.0
	level.add_child(sfx)
	sfx.play()
	sfx.finished.connect(sfx.queue_free)
	
	if level.has_method("register_kill"):
		level.register_kill(global_position, 120, "POWERUP_METEOR")

func _spawn_drops():
	if Global.is_story_mode or Global.current_sector_id == "ghost" or is_radial_3d:
		return
	var level = get_tree().current_scene
	if not level:
		return
		
	var coin_scene = load("res://Scenes/coin.tscn")
	if not coin_scene:
		return
		
	var roll = randf()
	# 2% chance scaled by sector key multiplier for rare Quantum Key
	var key_mult = Global.get_sector_key_multiplier()
	if roll < (0.02 * key_mult):
		var key = coin_scene.instantiate()
		key.type = key.CollectibleType.KEY
		key.global_position = global_position
		level.call_deferred("add_child", key)
		
	# 65% chance for 1 to 3 Star Credits
	if roll < 0.65:
		var count = randi_range(1, 3)
		for i in range(count):
			var coin = coin_scene.instantiate()
			coin.type = coin.CollectibleType.COIN
			coin.global_position = global_position + Vector2(randf_range(-16.0, 16.0), randf_range(-16.0, 16.0))
			level.call_deferred("add_child", coin)

func _spawn_shrapnel():
	var rng = RandomNumberGenerator.new()
	var num_pieces = rng.randi_range(3, 5)
	for i in range(num_pieces):
		var piece = load("res://Scenes/meteor.tscn").instantiate()
		piece.set_meta("is_shrapnel", true)
		piece.global_position = global_position
		piece.scale = scale * 0.4
		piece.direction_x = rng.randf_range(-2.0, 2.0)
		piece.speed = speed * rng.randf_range(1.2, 2.0)
		get_tree().current_scene.call_deferred("add_child", piece)

func _spawn_black_residue():
	var residue = CPUParticles2D.new()
	residue.emitting = false
	residue.one_shot = true
	residue.amount = 20
	residue.lifetime = 1.5
	residue.explosiveness = 0.8
	residue.spread = 180
	residue.initial_velocity_min = 50
	residue.initial_velocity_max = 150
	residue.gravity = Vector2(0, 0)
	residue.scale_amount_min = 6.0
	residue.scale_amount_max = 10.0
	var curve = Curve.new()
	curve.add_point(Vector2(0, 1))
	curve.add_point(Vector2(1, 0))
	residue.scale_amount_curve = curve
	residue.color = Color.BLACK
	residue.z_index = -5
	add_child(residue)
	residue.emitting = true

func _spawn_powerup():
	var level = get_tree().current_scene
	if not level or not "powerup_scenes" in level:
		return
	var random_powerup_scene = level.powerup_scenes.pick_random()
	var powerup = random_powerup_scene.instantiate()
	powerup.global_position = global_position
	level.call_deferred("add_child", powerup)
