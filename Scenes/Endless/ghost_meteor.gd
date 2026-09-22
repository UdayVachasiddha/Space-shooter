extends Area2D

signal ghost_trigger(pos: Vector2)

var speed: int = 240
var rotation_speed: int = 60
var direction_x: float = 0.0
var can_trigger := true

func _ready():
	add_to_group("ghost_triggers")
	var rng = RandomNumberGenerator.new()
	var width = get_viewport_rect().size.x
	position = Vector2(rng.randf_range(60, width - 60), -80)
	direction_x = rng.randf_range(-0.3, 0.3)
	rotation_speed = rng.randi_range(40, 90)
	speed = rng.randi_range(200, 320)

func _process(delta):
	var move_dir = Vector2(direction_x, 1.0).normalized()
	position += move_dir * speed * delta
	rotation_degrees += rotation_speed * delta
	
	if position.y > get_viewport_rect().size.y + 100:
		queue_free()

func _on_body_entered(body):
	if not can_trigger:
		return
	if body.is_in_group("player") or body.is_in_group("ghost_ship"):
		can_trigger = false
		ghost_trigger.emit(global_position)
		_shatter()

func _on_area_entered(area):
	if area.is_in_group("lasers") or "laser_modulate" in area:
		area.queue_free()
		can_trigger = false
		ghost_trigger.emit(global_position)
		_shatter()

func _shatter():
	$CollisionShape2D.set_deferred("disabled", true)
	if has_node("Sprite"):
		$Sprite.hide()
	if has_node("EtherealParticles"):
		$EtherealParticles.emitting = true
	if has_node("Sound"):
		$Sound.play()
	await get_tree().create_timer(0.4).timeout
	queue_free()
