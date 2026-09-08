extends Area2D

enum Type { SHIELD, HEALTH, BOMB, RAPID, SPREAD }
# This exposes a dropdown in the Inspector to choose the type
@export var current_type: Type = Type.HEALTH 

var speed: float = 80.0

func _process(delta):
	position.y += speed * delta
	if position.y > 800:
		queue_free()

func _on_body_entered(body):
	if body.has_method("collect_powerup"):
		body.collect_powerup(current_type)	
		queue_free()
