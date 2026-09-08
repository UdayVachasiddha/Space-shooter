extends Area2D

@export var speed: float = 380.0
var direction: Vector2 = Vector2.DOWN

func _ready():
	add_to_group("enemy_projectiles")

func setup(dir: Vector2, spd: float = 380.0, bullet_color: Color = Color(1.0, 0.2, 0.3)):
	direction = dir.normalized()
	speed = spd
	rotation = direction.angle() + PI/2
	$Sprite2D.modulate = bullet_color

func _process(delta):
	position += direction * speed * delta
	var view_size = get_viewport_rect().size
	if position.y > view_size.y + 60 or position.y < -60 or position.x < -60 or position.x > view_size.x + 60:
		queue_free()

func _on_body_entered(body):
	if body.name == "Player" or body.has_method("play_collision_sound"):
		var level = get_tree().current_scene
		if level and level.has_method("_on_meteor_collision"):
			level._on_meteor_collision()
		queue_free()
