extends CharacterBody2D

const LASER_SCENE = preload("res://Scenes/Multiplayer/multiplayer_laser.tscn")
const EXPLOSION_SCENE = preload("res://Scenes/explosion.tscn")

@export var peer_id: int = 1
var callsign: String = "Pilot"
var ship_id: String = "vanguard"
var skin_id: String = "red"
var team: String = "red" # "red", "blue", "spectator"

var hull: float = 100.0
var max_hull: float = 100.0
var is_alive: bool = true
var is_vulnerable: bool = true
var is_carrying_flag: bool = false
var respawn_timer: float = 0.0

var base_speed: float = 500.0
var fire_cooldown: float = 0.25
var fire_timer: float = 0.0

# Interpolation target for remote peers
var target_pos: Vector2 = Vector2.ZERO
var target_rot: float = 0.0

# Illusion Mechanic (Game Jam Twist)
var illusion_timer: float = 0.0
var illusion_active: bool = false
var clone_sprite: Sprite2D = null
var clone_target_pos: Vector2 = Vector2.ZERO
var clone_random_dir: Vector2 = Vector2.ZERO
var last_rotation: float = 0.0
var player_shadow: Sprite2D = null

@onready var ship_sprite: Sprite2D = $ShipSprite
@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var hud_node: Node2D = $HUD
@onready var callsign_label: Label = $HUD/CallsignLabel
@onready var health_bar: ProgressBar = $HUD/HealthBar
@onready var carrier_booster: Node2D = $CarrierBooster
@onready var shoot_sound: AudioStreamPlayer2D = $ShootSound

var desired_rot: float = 0.0
var mouse_sensitivity: float = 0.0055

# Option B: Virtual Reticle for captured mouse aiming
var virtual_reticle_pos: Vector2 = Vector2.ZERO
var reticle_node: Node2D = null

func _ready():
	add_to_group("multiplayer_players")
	target_pos = position
	target_rot = rotation
	desired_rot = rotation
	
	if multiplayer != null and multiplayer.multiplayer_peer != null:
		set_multiplayer_authority(peer_id)
	
	# Load ship texture & stats
	_apply_pilot_setup()
	
	if _is_local_authority():
		_init_virtual_reticle()
	
	MultiplayerManager.flag_status_changed.connect(_on_flag_status_changed)
	MultiplayerManager.player_eliminated.connect(_on_player_eliminated)

func _init_virtual_reticle():
	if virtual_reticle_pos == Vector2.ZERO:
		var forward = Vector2.UP.rotated(rotation)
		virtual_reticle_pos = global_position + forward * 160.0
	_setup_virtual_reticle_node()

func _setup_virtual_reticle_node():
	if reticle_node != null and is_instance_valid(reticle_node):
		return
	reticle_node = Node2D.new()
	reticle_node.name = "VirtualReticle"
	reticle_node.top_level = true
	reticle_node.z_index = 60
	
	var sprite = Sprite2D.new()
	sprite.name = "CrosshairSprite"
	if ResourceLoader.exists("res://Graphics/UI/crosshair.png"):
		sprite.texture = load("res://Graphics/UI/crosshair.png")
		sprite.scale = Vector2(0.08, 0.08) # 512 * 0.08 = ~41px crisp cyan crosshair
	elif ResourceLoader.exists("res://Graphics/UI/reticle.svg"):
		sprite.texture = load("res://Graphics/UI/reticle.svg")
	reticle_node.add_child(sprite)
	add_child(reticle_node)

func setup(p_id: int, p_info: Dictionary):
	peer_id = p_id
	callsign = p_info.get("callsign", "Pilot")
	ship_id = p_info.get("ship_id", "vanguard")
	skin_id = p_info.get("skin_id", "red")
	team = p_info.get("team", "red")
	name = "Player_%d" % peer_id
	if is_inside_tree() and multiplayer != null and multiplayer.multiplayer_peer != null:
		set_multiplayer_authority(peer_id)
	if _is_local_authority():
		_init_virtual_reticle()
	if is_inside_tree():
		_apply_pilot_setup()

func _is_local_authority() -> bool:
	if not is_inside_tree() or multiplayer == null or multiplayer.multiplayer_peer == null:
		return (peer_id == 1)
	return is_multiplayer_authority()

func _apply_pilot_setup():
	if not is_inside_tree() or ship_sprite == null:
		return
	var ship_data = Global.SHIPS.get(ship_id, Global.SHIPS["vanguard"])
	var is_equalized = MultiplayerManager.match_settings.get("competitive_equalizer", false)
	if is_equalized:
		base_speed = ship_data.get("base_speed", 500.0)
		fire_cooldown = ship_data.get("base_fire_rate", 0.25)
	else:
		base_speed = Global.get_effective_speed(ship_id)
		fire_cooldown = Global.get_effective_fire_rate(ship_id)
	
	var skin_path = ship_data["skins"].get(skin_id, ship_data["skins"].values()[0])
	if ResourceLoader.exists(skin_path):
		ship_sprite.texture = load(skin_path)
	
	callsign_label.text = callsign
	if team == "red":
		callsign_label.add_theme_color_override("font_color", Color(1.0, 0.4, 0.4))
	elif team == "blue":
		callsign_label.add_theme_color_override("font_color", Color(0.4, 0.7, 1.0))
	elif team == "solo":
		var pids = MultiplayerManager.players.keys()
		var p_idx = pids.find(peer_id)
		if p_idx == -1: p_idx = 0
		var palette = [Color(0.85, 0.35, 0.85), Color(0.25, 0.85, 0.95), Color(1.0, 0.82, 0.25), Color(0.3, 0.95, 0.5), Color(0.98, 0.55, 0.2), Color(0.98, 0.4, 0.55)]
		callsign_label.add_theme_color_override("font_color", palette[p_idx % palette.size()])
	else:
		callsign_label.add_theme_color_override("font_color", Color(0.8, 0.8, 0.8))
	
	hull = 100.0
	max_hull = 100.0
	health_bar.max_value = 100.0
	health_bar.value = 100.0
	if carrier_booster:
		carrier_booster.visible = false
		
	if not player_shadow and ship_sprite and Global.current_sector_id in ["illusion_depth", "illusion_horizon"]:
		player_shadow = Sprite2D.new()
		player_shadow.name = "PlayerAltitudeShadow"
		player_shadow.texture = ship_sprite.texture
		player_shadow.modulate = Color(0.01, 0.01, 0.04, 0.45)
		player_shadow.scale = Vector2(0.88, 0.55)
		player_shadow.position = Vector2(-16.0, 28.0)
		player_shadow.z_index = -2
		add_child(player_shadow)
		move_child(player_shadow, 0)

func _physics_process(delta: float):
	if not is_alive:
		_process_respawn(delta)
		return
	
	if fire_timer > 0.0:
		fire_timer -= delta
	
	if _is_local_authority():
		if not MultiplayerManager.is_countdown_active:
			_handle_local_movement(delta)
			_handle_local_shooting()
		else:
			velocity = Vector2.ZERO
			move_and_slide()
		
		# Broadcast state to other peers
		if multiplayer != null and multiplayer.multiplayer_peer != null:
			rpc("rpc_sync_state", position, rotation, velocity, hull, is_carrying_flag)
	else:
		# Remote peer interpolation
		position = position.lerp(target_pos, delta * 20.0)
		rotation = lerp_angle(rotation, target_rot, delta * 20.0)

func _process(delta: float):
	# Visual Banking Effect (Game Jam Twist)
	if ship_sprite:
		var local_vel = velocity.rotated(-rotation)
		var bank_amount = clampf(local_vel.x * 0.0005, -0.3, 0.3)
		# Scale X squashes to simulate banking on Y axis
		ship_sprite.scale.x = lerpf(ship_sprite.scale.x, 1.0 - abs(bank_amount), delta * 8.0)
		ship_sprite.rotation = lerp_angle(ship_sprite.rotation, bank_amount * 0.4, delta * 8.0)
		
	# Altitude Drop Shadow Tracking
	if player_shadow and is_instance_valid(player_shadow) and ship_sprite:
		player_shadow.rotation = ship_sprite.rotation * 0.45
		var local_vel_shadow = velocity.rotated(-rotation)
		var vel_shift = clampf(local_vel_shadow.x * 0.015, -14.0, 14.0)
		player_shadow.position = Vector2(-16.0 - vel_shift, 28.0)
		player_shadow.scale = Vector2(ship_sprite.scale.x * 0.88, 0.55)
		player_shadow.visible = is_alive and ship_sprite.visible and (ship_sprite.modulate.a > 0.1)
		
	# Illusion Fake Spaceship (Game Jam Twist)
	if illusion_active:
		illusion_timer -= delta
		if clone_sprite and is_instance_valid(clone_sprite):
			clone_target_pos += clone_random_dir * 500.0 * delta
			clone_sprite.global_position = clone_sprite.global_position.lerp(clone_target_pos, delta * 3.0)
			clone_sprite.global_rotation += clone_random_dir.x * 3.0 * delta
			# Bounce clone off walls to keep it in arena
			if clone_sprite.global_position.x < 32 or clone_sprite.global_position.x > 1248:
				clone_random_dir.x *= -1
			if clone_sprite.global_position.y < 32 or clone_sprite.global_position.y > 688:
				clone_random_dir.y *= -1
				
		if illusion_timer <= 0.0:
			illusion_active = false
			if ship_sprite:
				var tween = create_tween()
				tween.tween_property(ship_sprite, "modulate:a", 1.0, 0.5)
			if clone_sprite and is_instance_valid(clone_sprite):
				var tween = create_tween()
				tween.tween_property(clone_sprite, "modulate:a", 0.0, 0.5)
				tween.tween_callback(clone_sprite.queue_free)

	# Update visual carrier rocket booster glow
	if carrier_booster:
		carrier_booster.visible = is_carrying_flag
		if is_carrying_flag:
			var pulse = 0.85 + 0.15 * sin(Time.get_ticks_msec() * 0.015)
			carrier_booster.scale = Vector2(pulse, pulse)
	
	# Update ceasefire visual modulate
	_update_ceasefire_modulate()
	
	# Keep overhead HUD strictly horizontal and centered directly above the ship
	if hud_node:
		hud_node.global_rotation = 0.0
		hud_node.global_position = global_position
	
	# Update overhead HUD
	health_bar.value = hull

func _update_ceasefire_modulate():
	var is_keep_the_flag = (MultiplayerManager.match_settings.get("game_mode", "") == "keep_the_flag")
	
	if is_keep_the_flag and MultiplayerManager.is_ceasefire_active:
		var flag_center = Vector2(640, 360)
		var dist = global_position.distance_to(flag_center)
		if dist > MultiplayerManager.flag_damage_radius:
			# Outside combat zone: semi-transparent & grayed-out!
			modulate = Color(0.65, 0.72, 0.82, 0.5)
			is_vulnerable = false
		else:
			# Inside combat zone: full vivid color & vulnerable!
			modulate = Color(1.0, 1.0, 1.0, 1.0)
			is_vulnerable = true
	else:
		# Flag scooped or other mode: normal vivid colors everywhere!
		modulate = Color(1.0, 1.0, 1.0, 1.0)
		is_vulnerable = true

func _handle_local_movement(delta: float):
	var move_input = Vector2.ZERO
	if Input.is_action_pressed("Left") or Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		move_input.x -= 1
	if Input.is_action_pressed("Right") or Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		move_input.x += 1
	if Input.is_action_pressed("Up") or Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		move_input.y -= 1
	if Input.is_action_pressed("Down") or Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		move_input.y += 1
	
	move_input = move_input.normalized()
	
	# Calculate speed with carrier -15% penalty
	var effective_speed = base_speed
	if is_carrying_flag:
		effective_speed *= MultiplayerManager.flag_carrier_speed_penalty # 0.85 (-15%)
	
	velocity = velocity.lerp(move_input * effective_speed, delta * 12.0)
	move_and_slide()
	
	# Clamp inside arena
	position.x = clampf(position.x, 32.0, 1248.0)
	position.y = clampf(position.y, 32.0, 688.0)
	
	# Aim and steering with Virtual Reticle / Mouse Crosshair
	var is_captured = (Input.mouse_mode == Input.MOUSE_MODE_CAPTURED) or (DisplayServer.get_name() == "headless")
	if is_captured:
		if virtual_reticle_pos == Vector2.ZERO:
			virtual_reticle_pos = global_position + Vector2.UP.rotated(rotation) * 160.0
		var diff = virtual_reticle_pos - global_position
		if diff.length_squared() > 16.0:
			desired_rot = diff.angle() + PI / 2.0
		rotation = lerp_angle(rotation, desired_rot, delta * 24.0)
		if reticle_node:
			reticle_node.global_position = virtual_reticle_pos
			reticle_node.visible = is_alive and _is_local_authority()
	else:
		var mouse_pos = get_global_mouse_position()
		var diff = mouse_pos - global_position
		if diff.length_squared() > 16.0:
			desired_rot = diff.angle() + PI / 2.0
		rotation = lerp_angle(rotation, desired_rot, delta * 18.0)
		if reticle_node:
			reticle_node.global_position = mouse_pos
			reticle_node.visible = is_alive and _is_local_authority()

func _handle_local_shooting():
	if Input.is_action_pressed("shoot") and fire_timer <= 0.0:
		fire_timer = fire_cooldown
		var shoot_dir = Vector2.UP.rotated(rotation)
		var spawn_pos = global_position + shoot_dir * 28.0
		
		_spawn_laser_instance(spawn_pos, shoot_dir)
		if multiplayer != null and multiplayer.multiplayer_peer != null:
			rpc("rpc_spawn_laser", spawn_pos, shoot_dir)
		
		if shoot_sound:
			shoot_sound.play()

func _unhandled_input(event: InputEvent):
	if not _is_local_authority() or not is_alive:
		return
	
	# 2D Virtual Reticle motion when mouse is captured
	var is_captured = (Input.mouse_mode == Input.MOUSE_MODE_CAPTURED) or (DisplayServer.get_name() == "headless")
	if event is InputEventMouseMotion and is_captured:
		if virtual_reticle_pos == Vector2.ZERO:
			virtual_reticle_pos = global_position + Vector2.UP.rotated(rotation) * 160.0
		virtual_reticle_pos += event.relative
		virtual_reticle_pos.x = clampf(virtual_reticle_pos.x, 24.0, 1256.0)
		virtual_reticle_pos.y = clampf(virtual_reticle_pos.y, 24.0, 696.0)
		
		var diff = virtual_reticle_pos - global_position
		if diff.length_squared() > 16.0:
			desired_rot = diff.angle() + PI / 2.0
	
	# Manual Flag Release Key (Default: Shift)
	if event.is_action_pressed("drop_flag") or (event is InputEventKey and event.pressed and event.keycode == KEY_SHIFT):
		if is_carrying_flag:
			MultiplayerManager.request_manual_drop_flag()

func _spawn_laser_instance(spawn_pos: Vector2, shoot_dir: Vector2):
	var laser = LASER_SCENE.instantiate()
	laser.global_position = spawn_pos
	laser.direction = shoot_dir
	laser.shooter_peer_id = peer_id
	laser.shooter_team = team
	
	# Base laser damage
	laser.damage = 18.0
	get_parent().add_child(laser)

@rpc("any_peer", "call_remote", "unreliable")
func rpc_spawn_laser(spawn_pos: Vector2, shoot_dir: Vector2):
	_spawn_laser_instance(spawn_pos, shoot_dir)

@rpc("any_peer", "call_remote", "unreliable")
func rpc_sync_state(pos: Vector2, rot: float, vel: Vector2, p_hull: float, p_carrying: bool):
	target_pos = pos
	target_rot = rot
	velocity = vel
	hull = p_hull
	is_carrying_flag = p_carrying

func take_multiplayer_damage(amount: float, attacker_peer_id: int):
	# Only local authority applies damage to their own ship
	if not _is_local_authority():
		return
	if not is_alive or not is_vulnerable:
		return
	
	# Apply armor dampening overclock unless competitive equalizer is active
	var is_equalized = MultiplayerManager.match_settings.get("competitive_equalizer", false)
	var damp = 1.0 if is_equalized else Global.get_effective_damage_taken_mult(ship_id)
	var final_damage = amount * damp
	hull = maxf(0.0, hull - final_damage)
	
	_play_hit_flash()
	rpc("rpc_play_hit_flash")
	
	if hull <= 0.0:
		_die(attacker_peer_id)

func _play_hit_flash():
	if ship_sprite:
		var flash_tween = create_tween()
		flash_tween.tween_property(ship_sprite, "modulate", Color(2.5, 0.4, 0.4), 0.08)
		flash_tween.tween_property(ship_sprite, "modulate", Color.WHITE, 0.12)

@rpc("any_peer", "call_remote", "unreliable")
func rpc_play_hit_flash():
	_play_hit_flash()

func _die(killer_peer_id: int):
	is_alive = false
	visible = false
	collision_shape.set_deferred("disabled", true)
	if reticle_node:
		reticle_node.visible = false
	
	# Spawn explosion effect safely (CanvasLayer uses explosion_position)
	var exp_inst = EXPLOSION_SCENE.instantiate()
	exp_inst.explosion_position = global_position
	get_parent().add_child(exp_inst)
	
	if _is_local_authority():
		MultiplayerManager.request_register_elimination(peer_id, killer_peer_id)
		var delay = float(MultiplayerManager.match_settings.get("respawn_delay", 3))
		respawn_timer = delay

func _process_respawn(delta: float):
	if not _is_local_authority():
		return
	if respawn_timer > 0.0:
		respawn_timer -= delta
		if respawn_timer <= 0.0:
			_respawn()

func _respawn():
	if not _is_local_authority():
		return
	is_alive = true
	visible = true
	hull = 100.0
	collision_shape.set_deferred("disabled", false)
	
	# Spawn at team home zone or FFA perimeter waypoint
	if team == "red":
		position = Vector2(160.0, randf_range(200.0, 520.0))
		rotation = PI / 2.0
	elif team == "blue":
		position = Vector2(1120.0, randf_range(200.0, 520.0))
		rotation = -PI / 2.0
	else:
		var angles = [0.0, PI / 3.0, 2.0 * PI / 3.0, PI, 4.0 * PI / 3.0, 5.0 * PI / 3.0]
		var ang = angles[randi() % angles.size()]
		var center = Vector2(640.0, 360.0)
		position = center + Vector2(460.0, 0.0).rotated(ang)
		rotation = (center - position).angle() + PI / 2.0
	
	velocity = Vector2.ZERO
	target_pos = position
	target_rot = rotation
	
	virtual_reticle_pos = global_position + Vector2.UP.rotated(rotation) * 160.0
	if reticle_node:
		reticle_node.global_position = virtual_reticle_pos
		reticle_node.visible = true
	
	rpc("rpc_sync_respawn", position, rotation)

@rpc("any_peer", "call_remote", "reliable")
func rpc_sync_respawn(new_pos: Vector2, new_rot: float):
	is_alive = true
	visible = true
	hull = 100.0
	collision_shape.set_deferred("disabled", false)
	position = new_pos
	rotation = new_rot
	target_pos = new_pos
	target_rot = new_rot
	velocity = Vector2.ZERO
	respawn_timer = 0.0

func _on_flag_status_changed(data: Dictionary):
	var carrier = data.get("carrier_peer", 0)
	is_carrying_flag = (carrier == peer_id)

func _on_player_eliminated(victim_id: int, _killer_id: int):
	if victim_id == peer_id:
		is_alive = false
		visible = false
		collision_shape.set_deferred("disabled", true)
		if reticle_node:
			reticle_node.visible = false
		if _is_local_authority() and respawn_timer <= 0.0:
			respawn_timer = float(MultiplayerManager.match_settings.get("respawn_delay", 3))

@rpc("any_peer", "call_remote", "reliable")
func rpc_trigger_illusion(duration: float):
	trigger_illusion(duration)

func trigger_illusion(duration: float = 5.0):
	if illusion_active:
		illusion_timer = duration
		return
		
	illusion_active = true
	illusion_timer = duration
	
	if clone_sprite != null and is_instance_valid(clone_sprite):
		clone_sprite.queue_free()
		
	clone_sprite = Sprite2D.new()
	clone_sprite.texture = ship_sprite.texture
	clone_sprite.top_level = true
	clone_sprite.global_position = global_position
	clone_sprite.global_rotation = global_rotation
	add_child(clone_sprite)
	
	clone_target_pos = global_position
	var random_angle = randf() * TAU
	clone_random_dir = Vector2(cos(random_angle), sin(random_angle))
	
	if ship_sprite:
		var tween = create_tween()
		tween.tween_property(ship_sprite, "modulate:a", 0.0, 0.3)
