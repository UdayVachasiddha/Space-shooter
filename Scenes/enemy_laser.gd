extends Area2D

@export var speed: float = 550.0

func _process(delta):
	position += Vector2.DOWN.rotated(rotation) * speed * delta
	if position.y > 860.0 or position.y < -100.0 or position.x < -100.0 or position.x > 1380.0:
		queue_free()

func _on_body_entered(body):
	if body.name == "Player" or body.has_method("play_collision_sound"):
		var level = get_tree().current_scene
		if level and level.has_method("_on_meteor_collision"):
			level._on_meteor_collision()
		queue_free()
