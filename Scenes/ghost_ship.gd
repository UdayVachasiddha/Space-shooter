extends CharacterBody2D

@export var speed: float = 650.0

var can_control: bool = true
var sfx_powerup: AudioStream = preload("res://Audio/sfx_twoTone.ogg")
var sfx_laser: AudioStream = preload("res://Audio/sfx_laser2.ogg")

var main_player_ref: Node = null

var has_rapid_fire = false
var has_spread_fire = false

func _ready():
	add_to_group("player")
	
func setup(player_node: Node, tex: Texture2D):
	main_player_ref = player_node
	$Sprite2D.texture = tex
	$Sprite2D.modulate = Color(0.2, 1.0, 0.5, 0.7) # Spectral green

func _physics_process(_delta):
	if not can_control:
		return
		
	var input_vector = Vector2.ZERO
	if Input.is_action_pressed("Up") or Input.is_action_pressed("ui_up") or Input.is_action_pressed("move_up"):
		input_vector.y -= 1
	if Input.is_action_pressed("Down") or Input.is_action_pressed("ui_down") or Input.is_action_pressed("move_down"):
		input_vector.y += 1
	if Input.is_action_pressed("Left") or Input.is_action_pressed("ui_left") or Input.is_action_pressed("move_left"):
		input_vector.x -= 1
	if Input.is_action_pressed("Right") or Input.is_action_pressed("ui_right") or Input.is_action_pressed("move_right"):
		input_vector.x += 1
		
	input_vector = input_vector.normalized()
	velocity = input_vector * speed
	
	# Banking animation
	if input_vector.x < 0:
		$Sprite2D.rotation_degrees = lerp($Sprite2D.rotation_degrees, -15.0, 0.1)
	elif input_vector.x > 0:
		$Sprite2D.rotation_degrees = lerp($Sprite2D.rotation_degrees, 15.0, 0.1)
	else:
		$Sprite2D.rotation_degrees = lerp($Sprite2D.rotation_degrees, 0.0, 0.1)
		
	move_and_slide()
	
	# Clamp to screen
	var view_size = get_viewport_rect().size
	position.x = clamp(position.x, 30.0, view_size.x - 30.0)
	position.y = clamp(position.y, 100.0, view_size.y - 30.0)

func _process(_delta):
	if can_control and Input.is_action_pressed("shoot") and $LaserTimer.is_stopped():
		shoot()
		$LaserTimer.start()

func shoot():
	var level = get_tree().current_scene
	if not level or not level.has_method("_on_player_laser"):
		return
		
	$AudioStreamPlayer.stream = sfx_laser
	$AudioStreamPlayer.pitch_scale = randf_range(0.9, 1.1)
	$AudioStreamPlayer.play()
	
	var laser_color = Color(0.2, 1.0, 0.5, 0.8)
	
	if has_spread_fire:
		level._on_player_laser($LaserPos.global_position, laser_color, Vector2(-0.2, -1.0).normalized())
		level._on_player_laser($LaserPos.global_position, laser_color, Vector2(0.2, -1.0).normalized())
		level._on_player_laser($LaserPos.global_position, laser_color, Vector2.UP)
	else:
		level._on_player_laser($LaserPos.global_position, laser_color, Vector2.UP)

func collect_powerup(type: int):
	# Relay powerup to the main player!
	if is_instance_valid(main_player_ref) and main_player_ref.has_method("collect_powerup"):
		main_player_ref.collect_powerup(type)
	
	# The ghost ship itself can benefit from rapid/spread to shoot them!
	if type == 3: # RAPID FIRE
		has_rapid_fire = true
		$LaserTimer.wait_time = 0.15
		await get_tree().create_timer(12.0).timeout
		has_rapid_fire = false
		$LaserTimer.wait_time = 0.35
	elif type == 4: # SPREAD FIRE
		has_spread_fire = true
		await get_tree().create_timer(12.0).timeout
		has_spread_fire = false
