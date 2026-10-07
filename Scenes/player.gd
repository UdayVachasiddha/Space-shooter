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
var ghost_state_active: bool = false
var ghost_ship_scene = preload("res://Scenes/ghost_ship.tscn")
var active_ghost_instance: Node = null

# Illusion History (Map 4)
var movement_history: Array = []
var is_detached: bool = false

var sfx_shield_up: AudioStream = preload("res://Audio/sfx_shieldUp.ogg")
var sfx_powerup: AudioStream = preload("res://Audio/sfx_twoTone.ogg")

signal laser(pos, color, dir)
signal health_collected
signal bomb_collected
signal bomb_used
signal powerup_collected(powerup_type: int)
signal drift_updated(is_drifting: bool, multiplier: float, streak_progress: float, speed_val: float)
signal decoy_deployed(cooldown_time: float)
signal decoy_cooldown_updated(time_left: float, total_cooldown: float)
signal rewind_triggered   # RRR: fired when Temporal Rewind executes

# Holographic Decoy Illusion Ability (Theme: Illusion - Story Mode Only)
var decoy_scene: PackedScene = preload("res://Scenes/Story/holographic_decoy.tscn")
var decoy_cooldown: float = 7.0
var decoy_timer: float = 0.0
var is_decoy_ready: bool = false
var has_decoy: bool = false

@export var is_slippery: bool = false
@export var drift_friction: float = 0.55 # Low zero-G coasting friction (ultra-slippery glide)
@export var thrust_accel_mult: float = 2.8 # Active thruster propulsion power
@export var lateral_drift_damping: float = 0.95 # Allows lateral drift to carry smoothly through turns
@export var wall_bounce: float = 0.35 # Soft elastic ricochet off screen boundaries
@export var drift_accel: float = 2.8 # Alias for tests

# ── RRR: Temporal Rewind ────────────────────────────────────────────────────────────
var rewind_buffer: Array = []          # ring buffer: [{pos, vel}]
const REWIND_BUFFER_SIZE: int = 300    # 5 seconds @ ~60 fps
var rewind_active: bool = false
var rewind_used_this_run: bool = false # single-use per run

# Map 1 Drift & Handbrake systems
var is_drifting: bool = false
var drift_multiplier: float = 1.0
var drift_time: float = 0.0
var drift_score_timer: float = 0.0
var bounce_grace_timer: float = 0.0
var is_space_braking: bool = false

var rcs_left: CPUParticles2D = null
var rcs_right: CPUParticles2D = null
var retro_left: CPUParticles2D = null
var retro_right: CPUParticles2D = null
var skid_trail_left: Line2D = null
var skid_trail_right: Line2D = null
var brake_sound_player: AudioStreamPlayer2D = null

# Called when the node enters the scene tree for the first time.
func _ready():
	add_to_group("player")
	_evaluate_slippery()
	if not Global.sector_changed.is_connected(_on_sector_changed):
		Global.sector_changed.connect(_on_sector_changed)

func _evaluate_slippery():
	if Global.current_sector_id == "ghost" or (Global.is_runner_mode and Global.selected_runner_map == 5):
		set_slippery(false)
	elif Global.is_runner_mode and Global.selected_runner_map == 1:
		set_slippery(true)
	else:
		set_slippery(false)

func _on_sector_changed(_id, _data):
	_evaluate_slippery()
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

func set_slippery(enabled: bool) -> void:
	if (Global.current_sector_id == "ghost" or (Global.is_runner_mode and Global.selected_runner_map == 5)) and enabled:
		enabled = false
	is_slippery = enabled
	if not enabled:
		velocity = Vector2.ZERO
		is_drifting = false
		drift_multiplier = 1.0
		drift_time = 0.0
		_cleanup_drift_vfx()
	else:
		_setup_drift_vfx()

func apply_bumper_impulse(impulse_vel: Vector2) -> void:
	velocity = impulse_vel
	bounce_grace_timer = 0.35
	if has_node("PlayerImage"):
		var tw = create_tween()
		tw.tween_property($PlayerImage, "scale", Vector2(1.22, 1.22), 0.08)
		tw.tween_property($PlayerImage, "scale", Vector2(1.0, 1.0), 0.14)

func _setup_drift_vfx() -> void:
	if rcs_left != null:
		return
	
	# RCS Port (Left)
	rcs_left = CPUParticles2D.new()
	rcs_left.name = "RCSLeft"
	rcs_left.position = Vector2(-46, 10)
	rcs_left.direction = Vector2(-1, 0)
	rcs_left.spread = 22.0
	rcs_left.gravity = Vector2.ZERO
	rcs_left.initial_velocity_min = 90.0
	rcs_left.initial_velocity_max = 160.0
	rcs_left.lifetime = 0.18
	rcs_left.amount = 14
	rcs_left.scale_amount_min = 2.0
	rcs_left.scale_amount_max = 3.5
	rcs_left.color = Color(0.7, 0.95, 1.0, 0.75)
	rcs_left.emitting = false
	add_child(rcs_left)
	
	# RCS Starboard (Right)
	rcs_right = CPUParticles2D.new()
	rcs_right.name = "RCSRight"
	rcs_right.position = Vector2(46, 10)
	rcs_right.direction = Vector2(1, 0)
	rcs_right.spread = 22.0
	rcs_right.gravity = Vector2.ZERO
	rcs_right.initial_velocity_min = 90.0
	rcs_right.initial_velocity_max = 160.0
	rcs_right.lifetime = 0.18
	rcs_right.amount = 14
	rcs_right.scale_amount_min = 2.0
	rcs_right.scale_amount_max = 3.5
	rcs_right.color = Color(0.7, 0.95, 1.0, 0.75)
	rcs_right.emitting = false
	add_child(rcs_right)
	
	# Forward Retro Thrusters (Brake)
	retro_left = CPUParticles2D.new()
	retro_left.name = "RetroLeft"
	retro_left.position = Vector2(-16, -26)
	retro_left.direction = Vector2(0, -1)
	retro_left.spread = 16.0
	retro_left.gravity = Vector2.ZERO
	retro_left.initial_velocity_min = 180.0
	retro_left.initial_velocity_max = 320.0
	retro_left.lifetime = 0.22
	retro_left.amount = 18
	retro_left.scale_amount_min = 2.2
	retro_left.scale_amount_max = 4.2
	retro_left.color = Color(0.3, 0.9, 1.0, 0.9)
	retro_left.emitting = false
	add_child(retro_left)
	
	retro_right = CPUParticles2D.new()
	retro_right.name = "RetroRight"
	retro_right.position = Vector2(16, -26)
	retro_right.direction = Vector2(0, -1)
	retro_right.spread = 16.0
	retro_right.gravity = Vector2.ZERO
	retro_right.initial_velocity_min = 180.0
	retro_right.initial_velocity_max = 320.0
	retro_right.lifetime = 0.22
	retro_right.amount = 18
	retro_right.scale_amount_min = 2.2
	retro_right.scale_amount_max = 4.2
	retro_right.color = Color(0.3, 0.9, 1.0, 0.9)
	retro_right.emitting = false
	add_child(retro_right)
	
	# Dual Wingtip Skid Ribbon Trails
	skid_trail_left = Line2D.new()
	skid_trail_left.name = "SkidTrailLeft"
	skid_trail_left.top_level = true
	skid_trail_left.width = 4.0
	var grad_l = Gradient.new()
	grad_l.set_color(0, Color(0.1, 0.3, 0.8, 0.0))
	grad_l.add_point(1.0, Color(0.3, 0.95, 1.0, 0.75))
	skid_trail_left.gradient = grad_l
	add_child(skid_trail_left)
	
	skid_trail_right = Line2D.new()
	skid_trail_right.name = "SkidTrailRight"
	skid_trail_right.top_level = true
	skid_trail_right.width = 4.0
	var grad_r = Gradient.new()
	grad_r.set_color(0, Color(0.1, 0.3, 0.8, 0.0))
	grad_r.add_point(1.0, Color(0.3, 0.95, 1.0, 0.75))
	skid_trail_right.gradient = grad_r
	add_child(skid_trail_right)
	
	# Brake Sound Player
	brake_sound_player = AudioStreamPlayer2D.new()
	brake_sound_player.name = "BrakeSound"
	brake_sound_player.stream = load("res://Audio/sfx_shieldDown.ogg")
	brake_sound_player.pitch_scale = 0.65
	add_child(brake_sound_player)

func _cleanup_drift_vfx() -> void:
	if rcs_left and is_instance_valid(rcs_left):
		rcs_left.queue_free()
		rcs_left = null
	if rcs_right and is_instance_valid(rcs_right):
		rcs_right.queue_free()
		rcs_right = null
	if retro_left and is_instance_valid(retro_left):
		retro_left.queue_free()
		retro_left = null
	if retro_right and is_instance_valid(retro_right):
		retro_right.queue_free()
		retro_right = null
	if skid_trail_left and is_instance_valid(skid_trail_left):
		skid_trail_left.queue_free()
		skid_trail_left = null
	if skid_trail_right and is_instance_valid(skid_trail_right):
		skid_trail_right.queue_free()
		skid_trail_right = null
	if brake_sound_player and is_instance_valid(brake_sound_player):
		brake_sound_player.queue_free()
		brake_sound_player = null

func set_control_enabled(enabled: bool) -> void:
	can_control = enabled
	if not enabled:
		velocity = Vector2.ZERO
		if has_node("PlayerImage"):
			$PlayerImage.rotation = 0.0

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta):

	# Record history for Sector 4
	if Global.current_sector_id == "void" and not is_detached:
		var current_rot = $PlayerImage.rotation if has_node("PlayerImage") else 0.0
		movement_history.push_back({"pos": global_position, "rot": current_rot})
		if movement_history.size() > 300: # 5 seconds at 60 FPS
			movement_history.pop_front()
	# Decoy Mechanics
	if has_decoy:
		if decoy_timer > 0.0:
			decoy_timer -= _delta
			decoy_cooldown_updated.emit(decoy_timer, decoy_cooldown)
			if decoy_timer <= 0.0:
				is_decoy_ready = true
				if is_inside_tree():
					get_tree().call_group('ui', '_on_decoy_ready')
		
		# Trigger with [Q] or Right Mouse Button
		if can_control and is_decoy_ready:
			if Input.is_key_pressed(KEY_Q) or Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
				deploy_holographic_decoy()
	
	# RRR: Record rewind snapshot every frame (ring buffer, 5 s window)
	if not rewind_active and not Global.is_story_mode and not rewind_used_this_run:
		rewind_buffer.push_back({"pos": position, "vel": velocity})
		if rewind_buffer.size() > REWIND_BUFFER_SIZE:
			rewind_buffer.pop_front()
	
	# RRR: Rewind trigger — [R] key while holding a bomb charge, once per run
	if can_control and has_bomb and not rewind_active and not rewind_used_this_run:
		if Input.is_key_pressed(KEY_R):
			_execute_rewind()

	var direction = Vector2.ZERO
	if can_control:
		direction = Input.get_vector("Left", "Right", "Up", "Down")
		
	# Space Handbrake (Retro-Thruster Emergency Brake)
	is_space_braking = false
	if is_slippery and can_control:
		if Input.is_action_pressed("skip") or Input.is_key_pressed(KEY_SHIFT) or Input.is_key_pressed(KEY_SPACE):
			is_space_braking = true
			
	if is_slippery:
		if is_space_braking:
			velocity = velocity.lerp(Vector2.ZERO, _delta * 14.0)
			if velocity.length() < 16.0:
				velocity = Vector2.ZERO
			if retro_left:
				retro_left.emitting = true
			if retro_right:
				retro_right.emitting = true
			if brake_sound_player and not brake_sound_player.playing:
				brake_sound_player.play()
		else:
			if retro_left:
				retro_left.emitting = false
			if retro_right:
				retro_right.emitting = false
				
			if direction != Vector2.ZERO:
				# Active thruster propulsion adds momentum in the direction of input
				velocity += direction * (speed * thrust_accel_mult) * _delta
				
				# Softly cap velocity magnitude to max speed while allowing directional steering
				if velocity.length() > speed:
					velocity = velocity.lerp(velocity.normalized() * speed, _delta * 4.5)
					
				# Gentle lateral drift decay allowing sweeping turns without abruptly killing inertia
				var forward_proj = velocity.project(direction)
				var lateral_proj = velocity - forward_proj
				var ld_damping = 0.12 if Global.current_sector_id == "ghost" else lateral_drift_damping
				velocity -= lateral_proj * (ld_damping * _delta)
			else:
				# Zero-G vacuum coasting: low friction allows long, graceful ice-like slides
				var dfric = 0.06 if Global.current_sector_id == "ghost" else drift_friction
				velocity = velocity.lerp(Vector2.ZERO, _delta * dfric)
	else:
		velocity = speed * direction
		
	# RCS Cold-Gas Thrusters
	if is_slippery and rcs_left and rcs_right:
		var firing_left = (direction.x > 0.15 and velocity.x < 80.0) or (velocity.x < -200.0)
		var firing_right = (direction.x < -0.15 and velocity.x > -80.0) or (velocity.x > 200.0)
		rcs_left.emitting = firing_left and not is_space_braking
		rcs_right.emitting = firing_right and not is_space_braking
		
	# Drift Angle & Scoring Mechanics
	var speed_mag = velocity.length()
	is_drifting = false
	if is_slippery and speed_mag > 160.0 and not is_space_braking:
		var ship_rot = $PlayerImage.rotation if has_node("PlayerImage") else 0.0
		var heading = Vector2.UP.rotated(ship_rot)
		var vel_norm = velocity.normalized()
		var dot = abs(heading.dot(vel_norm))
		if dot < 0.88: # roughly >= 28 degrees lateral drift
			is_drifting = true
			drift_time += _delta
			drift_multiplier = clampf(1.0 + drift_time * 0.85, 1.0, 5.0)
			
			drift_score_timer += _delta
			if drift_score_timer >= 0.12:
				drift_score_timer = 0.0
				var pts = int(12 * drift_multiplier)
				Global.score += pts
				get_tree().call_group('ui', '_update_score', Global.score)
				
	if not is_drifting:
		drift_time = maxf(0.0, drift_time - _delta * 2.5)
		if drift_time <= 0.0:
			drift_multiplier = 1.0
			
	var streak_prog = clampf(drift_time / 3.5, 0.0, 1.0)
	drift_updated.emit(is_drifting, drift_multiplier, streak_prog, speed_mag)
	
	# Dual Wingtip Skid Ribbon Trails
	if is_slippery:
		if skid_trail_left and is_instance_valid(skid_trail_left):
			if is_drifting and speed_mag > 170.0:
				var left_wing_pos = to_global(Vector2(-44, 18))
				skid_trail_left.add_point(left_wing_pos)
			if skid_trail_left.get_point_count() > (32 if is_drifting else 0):
				skid_trail_left.remove_point(0)
				
		if skid_trail_right and is_instance_valid(skid_trail_right):
			if is_drifting and speed_mag > 170.0:
				var right_wing_pos = to_global(Vector2(44, 18))
				skid_trail_right.add_point(right_wing_pos)
			if skid_trail_right.get_point_count() > (32 if is_drifting else 0):
				skid_trail_right.remove_point(0)
				
	if bounce_grace_timer > 0.0:
		bounce_grace_timer -= _delta
		
	move_and_slide()
	
	# Clamp ship inside viewport bounds
	var view_size = get_viewport_rect().size
	var half_w: float = 48.0
	var half_h: float = 40.0
	var clamped_x = clampf(position.x, half_w, view_size.x - half_w)
	var clamped_y = clampf(position.y, half_h, view_size.y - half_h)
	if is_slippery:
		# Soft elastic bounce deflection off boundary instead of dead stopping
		if clamped_x != position.x:
			velocity.x = -velocity.x * wall_bounce
		if clamped_y != position.y:
			velocity.y = -velocity.y * wall_bounce
	position.x = clamped_x
	
	if Global.current_sector_id == "mode7":
		position.y = 600.0
		velocity.y = 0.0
	else:
		position.y = clamped_y
	
	# Dynamic banking tilt & 3D rolling foreshortening
	if has_node("PlayerImage"):
		var bank_factor = (velocity.x / speed) if is_slippery else direction.x
		var p_img = $PlayerImage
		p_img.rotation = lerpf(p_img.rotation, bank_factor * 0.32, _delta * 10.0)
		var bank_mag = clampf(abs(bank_factor), 0.0, 1.0)
		var target_scale_x = 1.0 - bank_mag * 0.16
		
		if Global.current_sector_id == "mode7":
			p_img.scale = p_img.scale.lerp(Vector2(target_scale_x, 0.45), _delta * 12.0)
		else:
			var pitch_offset = (velocity.y / speed) * -0.06
			p_img.scale = p_img.scale.lerp(Vector2(target_scale_x, 1.0 + pitch_offset), _delta * 8.0)
	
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
		
		# Shield stays on the main player body to protect it
		$ShieldSprite.position = Vector2.ZERO
	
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
	
	if (can_control or ghost_state_active) and Input.is_action_just_pressed("bomb") and has_bomb:
		has_bomb = false
		get_tree().call_group('ui', '_on_bomb_updated', false)
		bomb_used.emit()

func play_collision_sound():
	$DamagedSound.pitch_scale = randf_range(0.88, 1.06)
	$DamagedSound.play()

func _on_laser_timer_timeout():
	can_shoot = true

# ── RRR: Temporal Rewind ────────────────────────────────────────────────────────────
func _execute_rewind() -> void:
	if rewind_buffer.is_empty() or rewind_active or rewind_used_this_run:
		return
	rewind_active = true
	rewind_used_this_run = true
	
	# Consume the EMP bomb charge as the cost
	has_bomb = false
	get_tree().call_group('ui', '_on_bomb_updated', false)
	bomb_used.emit()  # trigger the level’s EMP clear as an added bonus
	
	# Grab the oldest snapshot (furthest back in time)
	var snap = rewind_buffer[0]
	rewind_buffer.clear()
	
	# Disable control during the warp
	set_control_enabled(false)
	
	# ─ Visual: cyan flash ─────────────────────────────────────────────────────
	if has_node("PlayerImage"):
		var flash = create_tween()
		flash.tween_property($PlayerImage, "modulate", Color(0.2, 1.4, 3.0, 1.0), 0.08)
		flash.tween_property($PlayerImage, "modulate", Color(1.0, 1.0, 1.0, 0.0), 0.18)
		flash.tween_property($PlayerImage, "modulate:a", 1.0, 0.22)
	
	# Leave a ghost trail at old position
	var ghost = Sprite2D.new()
	if has_node("PlayerImage") and $PlayerImage.texture:
		ghost.texture = $PlayerImage.texture
	ghost.global_position = global_position
	ghost.modulate = Color(0.2, 1.0, 1.0, 0.6)
	ghost.z_index = -1
	get_parent().add_child(ghost)
	var ghost_tw = create_tween()
	ghost_tw.tween_property(ghost, "modulate:a", 0.0, 0.6)
	ghost_tw.tween_callback(ghost.queue_free)
	
	# ─ Warp to snapshot position ──────────────────────────────────────────────
	position = snap.pos
	velocity = snap.vel
	
	# Notify the level (restores health + EMP screen clear)
	rewind_triggered.emit()
	
	await get_tree().create_timer(0.45).timeout
	set_control_enabled(true)
	rewind_active = false
	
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
		5: # HOLOGRAPHIC DECOY
			equip_holographic_decoy()
			
func equip_holographic_decoy():
	has_decoy = true
	decoy_timer = 0.0
	is_decoy_ready = true
	decoy_cooldown_updated.emit(0.0, decoy_cooldown)
	if is_inside_tree():
		get_tree().call_group('ui', '_on_decoy_ready')

func deploy_holographic_decoy():
	if not Global.is_story_mode or not has_decoy or not is_decoy_ready:
		return
	is_decoy_ready = false
	decoy_timer = decoy_cooldown
	
	# Spawn Decoy
	if decoy_scene:
		var decoy = decoy_scene.instantiate()
		decoy.global_position = global_position + Vector2(0, -75)
		if has_node("PlayerImage") and $PlayerImage.texture:
			decoy.setup($PlayerImage.texture)
		get_parent().add_child(decoy)
		decoy_deployed.emit(decoy_cooldown)
		if is_inside_tree():
			get_tree().call_group('ui', '_on_decoy_deployed', decoy_cooldown)
			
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

func activate_ghost_state():
	if ghost_state_active:
		return
	ghost_state_active = true
	
	if ghost_ship_scene:
		active_ghost_instance = ghost_ship_scene.instantiate()
		get_parent().add_child(active_ghost_instance)
		active_ghost_instance.global_position = global_position + Vector2(60, 0)
		if has_node("PlayerImage"):
			active_ghost_instance.setup(self, $PlayerImage.texture)
		
	# Play ghost sound
	var ghost_sfx = AudioStreamPlayer.new()
	ghost_sfx.stream = preload("res://Audio/sfx_twoTone.ogg")
	ghost_sfx.pitch_scale = 0.5
	add_child(ghost_sfx)
	ghost_sfx.play()
	ghost_sfx.finished.connect(ghost_sfx.queue_free)

func deactivate_ghost_state():
	if not ghost_state_active:
		return
	ghost_state_active = false
	if is_instance_valid(active_ghost_instance):
		active_ghost_instance.queue_free()
	active_ghost_instance = null

func is_in_shadow_state() -> bool:
	return ghost_state_active

func trigger_detachment_illusion():
	if not has_node("PlayerImage"): return
	is_detached = true
	var dummy = Sprite2D.new()
	dummy.texture = $PlayerImage.texture
	dummy.scale = $PlayerImage.scale
	dummy.modulate = Color(0.9, 0.4, 1.0, 0.75) # Cyber Void themed hue
	dummy.z_index = 5
	get_parent().add_child(dummy)
	
	var script = GDScript.new()
	script.source_code = """
extends Sprite2D
var history = []
var index = 0
func _physics_process(_delta):
	if index < history.size():
		global_position = history[index].pos
		rotation = history[index].rot
		index += 1
		modulate.a -= 0.002
	else:
		queue_free()
"""
	script.reload()
	dummy.set_script(script)
	dummy.set("history", movement_history.duplicate())
	
	# Temporarily hide player body
	$PlayerImage.visible = false
	var tw = create_tween()
	tw.tween_interval(4.0)
	tw.tween_callback(func():
		if is_instance_valid(self) and has_node("PlayerImage"):
			$PlayerImage.visible = true
			is_detached = false
	)
