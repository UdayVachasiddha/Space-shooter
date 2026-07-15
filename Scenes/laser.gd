extends Area2D

@export var speed = 800

func _ready():
	var tween = create_tween()
	tween.tween_property($LaserBlue01, 'scale', Vector2(1, 1), 0.2). from(Vector2(0,0))

# Called when the node enters the scene tree for the first time.
func _process(delta):
	position.y -= speed * delta


