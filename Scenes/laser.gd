extends Area2D

@export var speed = 800
var direction: Vector2 = Vector2.UP
var laser_modulate: Color = Color(1, 1, 1)

func _ready():
	add_to_group("lasers")
	$LaserBlue01.modulate = laser_modulate
	rotation = direction.angle() + PI / 2.0
	var tween = create_tween()
	tween.tween_property($LaserBlue01, 'scale', Vector2(1, 1), 0.2).from(Vector2(0, 0))

# Called when the node enters the scene tree for the first time.
func _process(delta):
	position += direction * speed * delta
	if position.y < -100 or position.y > 820 or position.x < -100 or position.x > 1380:
		queue_free()
