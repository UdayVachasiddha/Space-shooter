extends CharacterBody2D

signal laser(pos, color, dir)
signal ghost_damaged(amount: float)
signal ghost_destroyed()
signal powerup_displaced(powerup_type: int)

var speed: float = 540.0
var can_control: bool = true
var default_fire_rate: float = 0.22
var health: float = 100.0
var max_health: float = 100.0

@onready var laser_timer = $LaserTimer
@onready var sprite = $Sprite2D
@onready var laser_sound = $LaserSound

func _ready():
	add_to_group("ghost_ship")
	laser_timer.wait_time = default_fire_rate

func _process(delta):
	if can_control:
		var direction = Input.get_vector("Left", "Right", "Up", "Down")
		velocity = speed * direction
		move_and_slide()
		
		# Clamp within viewport
		var view_size = get_viewport_rect().size
		position.x = clampf(position.x, 48.0, view_size.x - 48.0)
		position.y = clampf(position.y, 40.0, view_size.y - 40.0)
		
		# Banking tilt
		if sprite:
			sprite.rotation = lerpf(sprite.rotation, direction.x * 0.25, delta * 12.0)
			
		# Shoot input
		if Input.is_action_pressed("shoot") and laser_timer.is_stopped():
			_fire_laser()

func _fire_laser():
	var spectral_color = Color(1.8, 0.4, 3.2)
	laser.emit(global_position + Vector2(0, -28), spectral_color, Vector2.UP)
	if laser_sound:
		laser_sound.pitch_scale = randf_range(1.15, 1.35)
		laser_sound.play()
	laser_timer.start()

func collect_powerup(powerup_type: int):
	# Power-up displacement: collected by Ghost, channeled to Original craft!
	powerup_displaced.emit(powerup_type)
	if has_node("DisplaceSound"):
		$DisplaceSound.play()

func take_damage(amount: float):
	health = maxf(0.0, health - amount)
	ghost_damaged.emit(amount)
	
	# Spectral damage flicker
	if sprite:
		sprite.modulate = Color(4.0, 1.0, 4.0, 1.0)
		var t = create_tween()
		t.tween_property(sprite, "modulate", Color(1.6, 0.5, 3.2, 0.88), 0.15)
		
	if health <= 0.0:
		_destroy_ghost()

func _destroy_ghost():
	can_control = false
	set_physics_process(false)
	ghost_destroyed.emit()
	if has_node("DeathParticles"):
		$DeathParticles.emitting = true
	if sprite:
		sprite.hide()
	await get_tree().create_timer(0.5).timeout
	queue_free()
