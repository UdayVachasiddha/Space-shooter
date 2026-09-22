extends CharacterBody2D
@export var speed := 500
var can_shoot: bool = true
var has_shield: bool = false
var has_bomb: bool = false
var default_fire_rate = 0.25
var rapid_fire_rate = 0.1
var has_rapid_fire = false
var has_spread_fire = false
var can_control: bool = true
var is_invulnerable: bool = false

var sfx_shield_up: AudioStream = preload("res://Audio/sfx_shieldUp.ogg")
var sfx_powerup: AudioStream = preload("res://Audio/sfx_twoTone.ogg")

signal laser(pos, color, dir)
signal health_collected
signal bomb_collected
signal bomb_used
signal powerup_collected(powerup_type: int)

@export var matrix_lag_enabled: bool = false
var lag_projection: Sprite2D = null
var pos_history: Array[Vector2] = []
var rot_history: Array[float] = []
const LAG_FRAMES: int = 7

# Called when the node enters the scene tree for the first time.
func _ready():
	add_to_group("player")
	var tex_path = Global.get_equipped_ship_texture()
	if Global.is_story_mode:
		tex_path = "res://Graphics/PNG/playerShip1_red.png"
		speed = 500
		default_fire_rate = 0.25
	else:
		speed = int(Global.get_effective_speed())
		default_fire_rate = Global.get_effective_fire_rate()
	if has_node("PlayerImage") and ResourceLoader.exists(tex_path):
		$PlayerImage.texture = load(tex_path)
	if has_node("LaserTimer"):
		$LaserTimer.wait_time = default_fire_rate
	
	if Global.is_story_mode or matrix_lag_enabled:
		enable_matrix_lag(true)

func enable_matrix_lag(enable: bool) -> void:
	matrix_lag_enabled = enable
	if enable:
		if not lag_projection:
			lag_projection = Sprite2D.new()
			lag_projection.name = "MatrixLagProjection"
			lag_projection.top_level = true
			lag_projection.z_index = max(0, z_index - 1)
			if has_node("PlayerImage"):
				lag_projection.texture = $PlayerImage.texture
			lag_projection.modulate = Color(0.2, 1.8, 1.1, 0.42)
			add_child(lag_projection)
		lag_projection.show()
	else:
		if lag_projection:
			lag_projection.hide()

func set_control_enabled(enabled: bool) -> void:
	can_control = enabled
	if not enabled:
		velocity = Vector2.ZERO
		if has_node("PlayerImage"):
			$PlayerImage.rotation = 0.0

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta):
	var direction = Vector2.ZERO
	if can_control:
		direction = Input.get_vector("Left", "Right", "Up", "Down")
	velocity = speed * direction
	move_and_slide()
	
	# Clamp ship inside viewport bounds
	var view_size = get_viewport_rect().size
	var half_w: float = 48.0
	var half_h: float = 40.0
	position.x = clampf(position.x, half_w, view_size.x - half_w)
	position.y = clampf(position.y, half_h, view_size.y - half_h)
	
	# Update Matrix Lag visual projection
	if lag_projection and matrix_lag_enabled:
		if visible:
			pos_history.push_back(global_position)
			var img_rot = $PlayerImage.rotation if has_node("PlayerImage") else 0.0
			rot_history.push_back(img_rot)
			if pos_history.size() > LAG_FRAMES:
				pos_history.pop_front()
				rot_history.pop_front()
			if pos_history.size() >= 3:
				lag_projection.global_position = pos_history[0]
				lag_projection.rotation = rot_history[0]
				lag_projection.modulate.a = 0.38 + sin(Time.get_ticks_msec() * 0.012) * 0.1
				lag_projection.show()
		else:
			lag_projection.hide()
	
	# Dynamic banking tilt when moving laterally
	if has_node("PlayerImage"):
		$PlayerImage.rotation = lerpf($PlayerImage.rotation, direction.x * 0.2, _delta * 12.0)
	
	# Dynamic rocket booster response
	if has_node("BoosterContainer"):
		var booster = $BoosterContainer
		var plume: CPUParticles2D = booster.get_node_or_null("ThrusterPlume")
		var sparks: CPUParticles2D = booster.get_node_or_null("ThrusterSparks")
		var nozzle_glow: Sprite2D = booster.get_node_or_null("NozzleGlow")
		
		# Slight lateral deflection opposite to banking motion
		var exhaust_dir = Vector2(-direction.x * 0.25, 1.0).normalized()
		if plume:
			plume.direction = exhaust_dir
		if sparks:
			sparks.direction = exhaust_dir
			
		if direction.y < 0.0:
			# Accelerating forward (W / Up): Afterburner Surge!
			if plume:
				plume.speed_scale = 2.2
				plume.scale_amount_max = 0.52
			if sparks:
				sparks.speed_scale = 2.0
			if nozzle_glow:
				nozzle_glow.scale = Vector2(0.48, 0.48)
				nozzle_glow.modulate = Color(3.0, 2.4, 1.4, 1.0)
		elif direction.y > 0.0:
			# Decelerating / Moving down (S / Down): Low throttle idle
			if plume:
				plume.speed_scale = 0.55
				plume.scale_amount_max = 0.3
			if sparks:
				sparks.speed_scale = 0.5
			if nozzle_glow:
				nozzle_glow.scale = Vector2(0.22, 0.22)
				nozzle_glow.modulate = Color(1.4, 0.9, 0.4, 0.6)
		else:
			# Cruising forward in space: subtle white-hot nozzle glow
			if plume:
				plume.speed_scale = 1.0
				plume.scale_amount_max = 0.42
			if sparks:
				sparks.speed_scale = 1.0
			if nozzle_glow:
				var pulse = 0.32 + sin(Time.get_ticks_msec() * 0.008) * 0.04
				nozzle_glow.scale = Vector2(pulse, pulse)
				nozzle_glow.modulate = Color(2.4, 1.9, 1.1, 0.95)
	
	# Dynamic aerodynamic wind stream response (speed.png)
	if has_node("WindLeft") and has_node("WindRight"):
		var wind_l = $WindLeft
		var wind_r = $WindRight
		
		# Deflect wind stream slightly opposite to lateral motion
		var wind_dir = Vector2(-direction.x * 0.35, 1.0).normalized()
		wind_l.direction = wind_dir
		wind_r.direction = wind_dir
		
		if direction.y < 0.0:
			# Accelerating forward: high-velocity slipstream streaks
			wind_l.speed_scale = 2.2
			wind_r.speed_scale = 2.2
		elif direction.y > 0.0:
			# Decelerating / moving down
			wind_l.speed_scale = 0.6
			wind_r.speed_scale = 0.6
		elif direction.x != 0.0:
			# Strafing / banking
			wind_l.speed_scale = 1.4
			wind_r.speed_scale = 1.4
		else:
			# Cruising forward in space
			wind_l.speed_scale = 1.0
			wind_r.speed_scale = 1.0
	
	# Dynamic energy shield rotation and breathing
	if has_shield and has_node("ShieldSprite"):
		$ShieldSprite.rotation += _delta * 1.5
		if $ShieldSprite.has_node("ShieldInner"):
			$ShieldSprite/ShieldInner.rotation -= _delta * 2.8
		var breath = 1.2 + sin(Time.get_ticks_msec() * 0.006) * 0.05
		$ShieldSprite.scale = Vector2(breath, breath)
	
	# Shoot input 
	if can_control and Input.is_action_pressed("shoot") and $LaserTimer.is_stopped():
		# 1. Default laser color is HDR cyan/blue glow
		var current_color = Color(0.4, 1.8, 3.2) 
		
		# 2. If Rapid Fire is active, change to HDR neon red
		if has_rapid_fire:
			current_color = Color(3.2, 0.45, 0.45) 
			
		# 3. If Spread Fire is active, change to HDR neon green
		if has_spread_fire:
			current_color = Color(0.45, 3.2, 0.7)
			
			# Left wing laser shoots slightly left (-0.22 rad)
			laser.emit($LaserStartPosLeft.global_position, current_color, Vector2.UP.rotated(-0.22))
			# Right wing laser shoots slightly right (+0.22 rad)
			laser.emit($LaserStartPosRight.global_position, current_color, Vector2.UP.rotated(0.22))
		
		# Always fire the center laser straight up
		laser.emit($LaserStartPos.global_position, current_color, Vector2.UP)
		
		$LaserSound.pitch_scale = randf_range(0.92, 1.12)
		$LaserSound.play()
		$LaserTimer.start()
	
	if can_control and Input.is_action_just_pressed("bomb") and has_bomb:
		has_bomb = false
		get_tree().call_group('ui', '_on_bomb_updated', false)
		bomb_used.emit()

func play_collision_sound():
	$DamagedSound.pitch_scale = randf_range(0.88, 1.06)
	$DamagedSound.play()

func _on_laser_timer_timeout():
	can_shoot = true
	
func collect_powerup(powerup_type: int):
	powerup_collected.emit(powerup_type)
	# Audio feedback on powerup collection
	if has_node("PowerupSound"):
		if powerup_type == 0:
			$PowerupSound.stream = sfx_shield_up
			$PowerupSound.pitch_scale = randf_range(0.96, 1.04)
		else:
			$PowerupSound.stream = sfx_powerup
			$PowerupSound.pitch_scale = randf_range(0.94, 1.12)
		$PowerupSound.play()
		
	match powerup_type:
		0: # SHIELD
			activate_shield()
		1: # HEALTH
			health_collected.emit()
		2: # BOMB
			has_bomb = true
			get_tree().call_group('ui', '_on_bomb_updated', true)
			bomb_collected.emit()
		3: # RAPID FIRE
			$LaserTimer.wait_time = rapid_fire_rate
			$RapidFireTimer.start()
			has_rapid_fire = true
			get_tree().call_group('ui', '_on_powerup_activated', 3, $RapidFireTimer.wait_time)
		4: # MULTIFIRE / SPREAD
			has_spread_fire = true
			$SpreadTimer.start()
			get_tree().call_group('ui', '_on_powerup_activated', 4, $SpreadTimer.wait_time)
			
func activate_shield():
	has_shield = true
	if has_node("ShieldSprite"):
		$ShieldSprite.modulate = Color(0.8, 1.8, 3.0, 0.8)
		$ShieldSprite.show()
	if is_inside_tree():
		get_tree().call_group('ui', '_on_shield_updated', true)

func deflect_shield():
	# Visual flare when shield absorbs an impact
	if has_node("ShieldSprite"):
		var orig_mod = Color(0.8, 1.8, 3.0, 0.8)
		$ShieldSprite.modulate = Color(3.5, 3.5, 3.5, 1.0)
		var t = create_tween()
		t.tween_property($ShieldSprite, "modulate", orig_mod, 0.22)
	
func break_shield():
	has_shield = false
	if has_node("ShieldSprite"):
		$ShieldSprite.hide()
	if is_inside_tree():
		get_tree().call_group('ui', '_on_shield_updated', false)
	if has_node("ShieldBreakParticles"):
		$ShieldBreakParticles.restart()
	$DamagedSound.pitch_scale = randf_range(0.95, 1.15)
	$DamagedSound.play() 

func _on_rapid_fire_timer_timeout():
	$LaserTimer.wait_time = default_fire_rate
	has_rapid_fire = false

func _on_spread_timer_timeout():
	has_spread_fire = false

func grant_revive_shield(duration: float = 3.5):
	is_invulnerable = true
	activate_shield()
	show()
	set_physics_process(true)
	set_control_enabled(true)
	
	# Shimmer blink effect during invulnerability
	if has_node("PlayerImage"):
		var blink_tween = create_tween().set_loops(int(duration * 4))
		blink_tween.tween_property($PlayerImage, "modulate:a", 0.35, 0.12)
		blink_tween.tween_property($PlayerImage, "modulate:a", 1.0, 0.12)
	
	await get_tree().create_timer(duration).timeout
	is_invulnerable = false
	if has_node("PlayerImage"):
		$PlayerImage.modulate.a = 1.0
