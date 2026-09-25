extends Area2D

enum Type { SHIELD, HEALTH, BOMB, RAPID, SPREAD, DECOY }
@export var current_type: Type = Type.SHIELD 

var speed: float = 80.0
var float_time: float = 0.0
@onready var sprite = $Sprite2D

func _ready():
	float_time = randf() * TAU

func _process(delta):
	position.y += speed * delta
	float_time += delta * 4.0
	if sprite:
		sprite.scale = Vector2(0.24, 0.24) * (1.0 + sin(float_time) * 0.06)
	if position.y > 800:
		queue_free()

func _on_body_entered(body):
	if body.has_method("collect_powerup"):
		body.collect_powerup(current_type)
		queue_free()
