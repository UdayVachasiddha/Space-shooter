extends Area2D

@export var speed = 800
var direction: Vector2 = Vector2.UP
var laser_modulate: Color = Color(1, 1, 1)

# True 2.5D Radial Projection Properties (Map 9)
var is_radial_3d: bool = false
var virtual_pos: Vector3 = Vector3.ZERO
var virtual_speed: float = 1500.0

func setup_radial_3d(start_screen_pos: Vector2, initial_dir: Vector2 = Vector2.UP) -> void:
	is_radial_3d = true
	virtual_pos = RadialProjection25D.screen_to_virtual(start_screen_pos, 0.0)
	position = start_screen_pos
	scale = Vector2(1.0, 1.0)
	direction = initial_dir

func _ready():
	add_to_group("lasers")
	$LaserBlue01.modulate = laser_modulate
	rotation = direction.angle() + PI / 2.0
	var tween = create_tween()
	tween.tween_property($LaserBlue01, 'scale', Vector2(1, 1), 0.2).from(Vector2(0, 0))

# Called when the node enters the scene tree for the first time.
func _process(delta):
	if is_radial_3d:
		# Travel forward into the screen towards the horizon
		virtual_pos.z += virtual_speed * delta
		virtual_pos.x += direction.x * 180.0 * delta
		
		var proj = RadialProjection25D.project(virtual_pos)
		position = proj.screen_pos
		var s = clampf(proj.scale, 0.12, 1.1)
		scale = Vector2(s, s)
		modulate.a = clampf(1.0 - (virtual_pos.z / RadialProjection25D.Z_HORIZON), 0.2, 1.0)
		
		if virtual_pos.z >= RadialProjection25D.Z_HORIZON:
			queue_free()
	else:
		position += direction * speed * delta
		if position.y < -100 or position.y > 820 or position.x < -100 or position.x > 1380:
			queue_free()
