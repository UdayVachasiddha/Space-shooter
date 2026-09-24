extends Area2D

var speed: int
var rotation_speed: int
var direction_x: float

signal collision 
var can_collide := true
var is_special_ghost := false
var is_illusion := false
var is_chaos_meteor := false
var chaos_time_passed: float = 0.0

# Story Mode Matrix Glitch properties
var is_story_glitched: bool = false
var glitch_jitter_timer: float = 0.0

# Map 1 Inertial Drift Zone Bumper Asteroid & Grazing properties
var is_bumper: bool = false
var is_grazed: bool = false
var bumper_pulse_timer: float = 0.0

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
	
	# texture & behavior flags
	is_special_ghost = false
	is_illusion = false
	is_chaos_meteor = false
	
	var path: String = "res://Graphics/PNG/Meteors/" + str(rng.randi_range(1,4)) + ".png"
	
	if Global.current_sector_id == "ghost":
		if rng.randf() < 0.1: # 10% chance to be the special ghost meteor
			is_special_ghost = true
			modulate = Color(0.2, 1.0, 0.5, 0.9)
		elif rng.randf() < 0.4: # 40% chance to be illusion
			is_illusion = true
			modulate = Color(1.0, 1.0, 1.0, 0.3)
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
	position = Vector2(random_x, random_y)
	
	#speed / rotation / direction with sector speed scaling
	var speed_mult = Global.get_sector_speed_multiplier()
	speed = int(rng.randi_range(200, 500) * speed_mult)
	direction_x = rng.randf_range(-1, 1)
	rotation_speed = rng.randi_range(40,100)
	
	# Story Mode Glitched Meteoroids
	if Global.is_story_mode:
		is_story_glitched = true
		var shader_res = load("res://Scenes/Story/glitched_meteor.gdshader")
		if shader_res:
			var mat = ShaderMaterial.new()
			mat.shader = shader_res
			mat.set_shader_parameter("glitch_intensity", 0.4)
			mat.set_shader_parameter("matrix_tint", Color(0.25, 1.0, 0.65, 1.0))
			$MeteorBrownBig1.material = mat
		if has_node("DebrisParticles"):
			$DebrisParticles.color = Color(0.25, 1.0, 0.65, 1.0) # Matrix green data voxels
			$DebrisParticles.scale_amount_min = 4.0
			$DebrisParticles.scale_amount_max = 8.0
	else:
		# Sector-thematic meteor visual adaptation
		var sec = Global.current_sector_id
		if sec == "corona":
			modulate = Color(1.25, 0.75, 0.45) # Solar baked glowing rock
		elif sec == "void":
			modulate = Color(0.85, 0.65, 1.25) # Cyber void crystallized obsidian
		elif sec == "cygnus":
			modulate = Color(0.85, 1.1, 1.25) # Radiant ionized dust
		elif not is_special_ghost and not is_illusion and not is_chaos_meteor:
			modulate = Color(1.0, 1.0, 1.0)
	
func _process(delta):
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
	if not can_collide:
		return
	if is_illusion:
		return # pass through without damage
	if is_bumper and _body.is_in_group("player"):
		_handle_bumper_ricochet(_body)
		return
	if _body.name == "GhostShip":
		return # ghost ship is invincible to meteors
	
	if is_special_ghost:
		if _body.name == "Player" and _body.has_method("activate_ghost_state"):
			_body.call_deferred("activate_ghost_state")
		queue_free()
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
	if area.is_in_group("wormholes") or "destination_sector" in area:
		return
	if not (area.is_in_group("lasers") or "laser_modulate" in area or area.name.to_lower().begins_with("laser")):
		return
	var hit_color = Color(0.4, 1.8, 3.2)
	if "laser_modulate" in area:
		hit_color = area.laser_modulate
	var hit_scene = preload("res://Scenes/laser_hit_effect.tscn")
	var spark = hit_scene.instantiate()
	spark.global_position = area.global_position
	get_parent().add_child(spark)
	spark.setup(hit_color, Vector2.DOWN)
	
	area.queue_free()
	explode()

func explode():
	if not can_collide:
		return
	can_collide = false
	$CollisionShape2D.set_deferred("disabled", true)
	$ExplosionSound.pitch_scale = randf_range(0.85, 1.2)
	$ExplosionSound.play()
	$MeteorBrownBig1.hide()
	
	if is_chaos_meteor:
		var death_effect_scene = load("res://Scenes/enemy_death_effect.tscn")
		var effect = death_effect_scene.instantiate()
		effect.global_position = global_position
		get_parent().add_child(effect)
	elif has_node("DebrisParticles"):
		$DebrisParticles.emitting = true
		
	# Report kill to Level for score and popup
	var level = get_tree().current_scene
	if level and level.has_method("register_kill"):
		level.register_kill(global_position, 20, "METEOR")
		
	# Camera shake punch on each meteor explosion
	get_tree().call_group("camera", "add_trauma", 0.18)
	
	# Drop Star Credits and rare Quantum Keys
	_spawn_drops()
	
	await get_tree().create_timer(0.5).timeout
	queue_free()

func _spawn_drops():
	if Global.is_story_mode:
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
