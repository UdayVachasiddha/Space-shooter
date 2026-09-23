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
		chaos_time_passed += delta
		position.x += sin(chaos_time_passed * 2.0) * 150.0 * delta # side-to-side
		position.y += speed * delta
		rotation_degrees += rotation_speed * delta
		
		# Blast when close to player
		var level = get_tree().current_scene
		if level and level.has_node("Player"):
			var dist = global_position.distance_to(level.get_node("Player").global_position)
			if dist < 180.0 and global_position.y < level.get_node("Player").global_position.y:
				explode() # self destruct damages player via AoE or just acts as hit if close enough
	else:
		var move_dir = Vector2(direction_x, 1.0).normalized()
		position += move_dir * speed * delta
		rotation_degrees += rotation_speed * delta
	
	# Despawn when far off-screen to avoid leaking memory
	var view_size = get_viewport_rect().size
	if position.y > view_size.y + 100 or position.x < -200 or position.x > view_size.x + 200:
		queue_free()

func _on_body_entered(_body):
	if not can_collide:
		return
	if is_illusion:
		return # pass through without damage
		
	if _body.name == "GhostShip":
		return # ghost ship is invincible to meteors
	
	if is_special_ghost:
		if _body.name == "Player" and _body.has_method("activate_ghost_state"):
			_body.activate_ghost_state()
		queue_free()
		return

	if can_collide:
		collision.emit()
		explode()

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
	
	if has_node("DebrisParticles"):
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
