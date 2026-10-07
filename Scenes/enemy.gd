extends Area2D

@export var speed: float = 110.0
@export var amplitude: float = 180.0
@export var frequency: float = 2.0

var center_x: float = 640.0
var time_passed: float = 0.0
var can_collide: bool = true

var laser_scene: PackedScene = preload("res://Scenes/enemy_laser.tscn")
var death_effect_scene: PackedScene = preload("res://Scenes/enemy_death_effect.tscn")

var is_illusion := false
var is_chaos_enemy := false

# ── RRR: Galaga Formation Wave Trigger ───────────────────────────────────────
@export var is_formation: bool = false
var formation_entry_done: bool = false
var formation_target_y: float = 220.0   # Y at which formation breaks into weave

# ── RRR: Capture Pulse Boss (Dreadnought) ────────────────────────────────────
@export var is_dreadnought: bool = false
var dreadnought_hp: float = 5.0          # Takes 5 laser hits
var pulse_timer: float = 5.0             # Seconds until first capture pulse
var pulse_beam: Line2D = null            # Visual beam Line2D
var pulse_beam_timer: float = 0.0        # How long beam stays visible

func _ready():
	add_to_group("enemies")
	var rng = RandomNumberGenerator.new()
	rng.randomize()
	
	# Start at top with random horizontal center
	var view_width = get_viewport_rect().size.x
	center_x = rng.randf_range(amplitude + 40.0, view_width - amplitude - 40.0)
	position = Vector2(center_x, -50.0)
	time_passed = rng.randf_range(0.0, PI * 2.0)
	
	# RRR: Dreadnought Capture Pulse Boss setup
	if is_dreadnought:
		scale = Vector2(2.0, 2.0)
		speed = 55.0
		modulate = Color(1.6, 0.25, 0.25, 1.0)
		$ShootTimer.wait_time = 5.0
		$ShootTimer.start()
		return
	
	# Check sector for Ghost/Chaos behavior
	if Global.current_sector_id == "ghost":
		if rng.randf() < 0.3:
			is_illusion = true
			modulate = Color(1.0, 1.0, 1.0, 0.4)
		speed *= 2.0
		$ShootTimer.wait_time = rng.randf_range(0.4, 0.8)
	elif Global.current_sector_id == "chaos":
		is_chaos_enemy = true
		if has_node("EnemyRed1"):
			$EnemyRed1.texture = load("res://Graphics/PNG/Meteors/" + str(rng.randi_range(1,4)) + ".png")
		$ShootTimer.wait_time = rng.randf_range(0.8, 1.5)
	else:
		$ShootTimer.wait_time = rng.randf_range(1.5, 2.4)
		
	$ShootTimer.start()

# RRR: Call after add_child to lock a formation enemy to its V-position
func setup_as_formation(cx: float, ty: float) -> void:
	center_x = cx
	formation_target_y = ty
	position = Vector2(cx, -55.0)

func _process(delta):
	time_passed += delta
	
	# RRR: Dreadnought pulse beam timeout
	if is_dreadnought:
		pulse_timer -= delta
		if pulse_beam_timer > 0.0:
			pulse_beam_timer -= delta
			if pulse_beam and is_instance_valid(pulse_beam):
				var pl = get_tree().get_first_node_in_group("player")
				if pl and is_instance_valid(pl):
					if pulse_beam.get_point_count() >= 2:
						pulse_beam.set_point_position(1, to_local(pl.global_position))
				pulse_beam.modulate.a = maxf(0.0, pulse_beam_timer / 0.8)
			else:
				pulse_beam = null
			if pulse_beam_timer <= 0.0 and pulse_beam and is_instance_valid(pulse_beam):
				pulse_beam.queue_free()
				pulse_beam = null
	
	if is_chaos_enemy:
		# Behaves like a meteor (straight down)
		position.y += (speed + 80.0) * delta
	elif is_formation and not formation_entry_done:
		# RRR: Formation entry — fly straight down to target Y, then begin weave
		position.y += speed * 0.65 * delta
		if position.y >= formation_target_y:
			formation_entry_done = true
			time_passed = randf() * TAU  # randomise phase so they don't weave in sync
	else:
		position.x = center_x + sin(time_passed * frequency) * amplitude
		position.y += speed * delta
	
	if position.y > 780.0:
		# Formation enemy escaped without being killed — decrement counter
		if is_formation:
			var level = get_tree().current_scene
			if level and level.has_method("on_formation_escape"):
				level.on_formation_escape()
		queue_free()

func _on_shoot_timer_timeout():
	if not can_collide or is_illusion:
		return
	
	# RRR: Dreadnought fires Capture Pulse
	if is_dreadnought:
		_fire_capture_pulse()
		$ShootTimer.wait_time = 6.0
		$ShootTimer.start()
		return
	
	if is_chaos_enemy:
		var level = get_tree().current_scene
		if level and level.has_method("request_chaos_fire"):
			if not level.request_chaos_fire():
				return # Denied by global limit
		
		# Omnidirectional fire (8 ways)
		for i in range(8):
			var laser = laser_scene.instantiate()
			laser.global_position = $LaserPos.global_position
			var angle = i * (PI / 4.0)
			# Enemy laser currently just moves down, we'd need to modify enemy_laser.gd to accept a direction or velocity.
			# Let's assume we can rotate it and enemy_laser.gd uses its rotation/direction.
			laser.rotation = angle
			if "direction" in laser:
				laser.direction = Vector2(sin(angle), cos(angle))
			elif "velocity" in laser:
				laser.velocity = Vector2(sin(angle), cos(angle)) * laser.speed
			get_parent().add_child(laser)
	else:
		var laser = laser_scene.instantiate()
		laser.global_position = $LaserPos.global_position
		
		# If a player holographic decoy is active, redirect aim towards the decoy!
		var decoy = get_tree().get_first_node_in_group("decoy")
		if decoy and is_instance_valid(decoy):
			var aim_dir = (decoy.global_position - $LaserPos.global_position).normalized()
			laser.rotation = Vector2.DOWN.angle_to(aim_dir)
		get_parent().add_child(laser)
	
	$LaserSound.pitch_scale = randf_range(0.88, 1.08)
	$LaserSound.play()

func _on_area_entered(area):
	if not can_collide or is_illusion:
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
	
	# RRR: Dreadnought takes multiple hits before dying
	if is_dreadnought:
		dreadnought_hp -= 1.0
		var tw = create_tween()
		tw.tween_property(self, "modulate", Color(3.5, 3.5, 3.5, 1.0), 0.05)
		tw.tween_property(self, "modulate", Color(1.6, 0.25, 0.25, 1.0), 0.12)
		if dreadnought_hp <= 0:
			explode()
		return
	
	explode()

func _on_body_entered(body):
	if not can_collide or is_illusion:
		return
	if body.name == "GhostShip":
		return # ignore ghost ship collision
	if body.name == "Player" or body.has_method("play_collision_sound"):
		var level = get_tree().current_scene
		if level and level.has_method("_on_meteor_collision"):
			level._on_meteor_collision()
		explode()

func explode():
	if not can_collide:
		return
	can_collide = false
	$CollisionShape2D.set_deferred("disabled", true)
	$ShootTimer.stop()
	if pulse_beam and is_instance_valid(pulse_beam):
		pulse_beam.queue_free()
		pulse_beam = null
	
	# Report kill to Level for score and popup
	var level = get_tree().current_scene
	if level and level.has_method("register_kill"):
		var base_pts = 500 if is_dreadnought else 100
		level.register_kill(global_position, base_pts, "ENEMY")
	
	# RRR: Notify level when a formation enemy is killed
	if is_formation and level and level.has_method("on_formation_kill"):
		level.on_formation_kill()
	
	# Spawn dynamic destroyed ship debris animation
	if is_dreadnought:
		var explosion_scene = load("res://Scenes/explosion.tscn")
		var explosion = explosion_scene.instantiate()
		explosion.global_position = global_position
		explosion.scale = Vector2(2.5, 2.5)
		get_parent().add_child(explosion)
	elif is_chaos_enemy:
		var explosion_scene = load("res://Scenes/explosion.tscn")
		var explosion = explosion_scene.instantiate()
		explosion.global_position = global_position
		get_parent().add_child(explosion)
	else:
		var effect = death_effect_scene.instantiate()
		effect.global_position = global_position
		get_parent().add_child(effect)
	
	_spawn_drops()
	queue_free()

# RRR: Dreadnought fires a Capture Pulse (tractor beam echo)
func _fire_capture_pulse() -> void:
	var player = get_tree().get_first_node_in_group("player")
	if not player or not is_instance_valid(player):
		return
	
	# Build visual Line2D beam
	if pulse_beam and is_instance_valid(pulse_beam):
		pulse_beam.queue_free()
	pulse_beam = Line2D.new()
	pulse_beam.z_index = 20
	pulse_beam.width = 14.0
	var grad = Gradient.new()
	grad.set_color(0, Color(0.0, 1.0, 1.0, 1.0))
	grad.add_point(1.0, Color(0.6, 0.15, 1.0, 0.0))
	pulse_beam.gradient = grad
	pulse_beam.add_point(Vector2.ZERO)
	pulse_beam.add_point(to_local(player.global_position))
	add_child(pulse_beam)
	pulse_beam_timer = 0.8
	
	# Distance check — beam only disables player if they are close enough to be 'in the path'
	var dist = global_position.distance_to(player.global_position)
	if dist < 600.0:
		var level = get_tree().current_scene
		if level and level.has_method("_on_capture_pulse_hit"):
			level._on_capture_pulse_hit()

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
	if roll < 0.05:
		var key = coin_scene.instantiate()
		key.type = key.CollectibleType.KEY
		key.global_position = global_position
		level.call_deferred("add_child", key)
	var count = randi_range(2, 5)
	for i in range(count):
		var coin = coin_scene.instantiate()
		coin.type = coin.CollectibleType.COIN
		coin.global_position = global_position + Vector2(randf_range(-18.0, 18.0), randf_range(-18.0, 18.0))
		level.call_deferred("add_child", coin)
