extends Area2D

var speed: int
var rotation_speed: int
var direction_x: float

signal collision 
var can_collide := true

func _ready():
	var rng := RandomNumberGenerator.new()
	
	#texture
	var path: String = "res://Graphics/PNG/Meteors/" + str(rng.randi_range(1,4)) + ".png"
	$MeteorBrownBig1.texture = load (path)
	
	#start positon
	var width = get_viewport().get_visible_rect().size[0]
	var random_x = rng.randi_range(0, width)
	var random_y = rng.randi_range(-150, -50)
	position = Vector2(random_x, random_y)
	
	#speed / rotation / direction
	speed = rng.randi_range(200, 500)
	direction_x = rng.randf_range(-1, 1)
	rotation_speed = rng.randi_range(40,100)
	
func _process(delta):
	var move_dir = Vector2(direction_x, 1.0).normalized()
	position += move_dir * speed * delta
	rotation_degrees += rotation_speed * delta
	
	# Despawn when far off-screen to avoid leaking memory
	var view_size = get_viewport_rect().size
	if position.y > view_size.y + 100 or position.x < -200 or position.x > view_size.x + 200:
		queue_free()

func _on_body_entered(_body):
	if can_collide:
		collision.emit()
		explode()

func _on_area_entered(area):
	var hit_color = Color(0.4, 1.8, 3.2)
	if "laser_modulate" in area:
		hit_color = area.laser_modulate
	var hit_scene = preload("res://Scenes/laser_hit_effect.tscn")
	var spark = hit_scene.instantiate()
	spark.global_position = area.global_position
	get_parent().add_child(spark)
	spark.setup(hit_color, Vector2.DOWN)
	
	area.queue_free()
	explode()

func explode():
	if not can_collide:
		return
	can_collide = false
	$CollisionShape2D.set_deferred("disabled", true)
	$ExplosionSound.pitch_scale = randf_range(0.85, 1.2)
	$ExplosionSound.play()
	$MeteorBrownBig1.hide()
	
	if has_node("DebrisParticles"):
		$DebrisParticles.emitting = true
		
	# Report kill to Level for score and popup
	var level = get_tree().current_scene
	if level and level.has_method("register_kill"):
		level.register_kill(global_position, 20, "METEOR")
		
	# Camera shake punch on each meteor explosion
	get_tree().call_group("camera", "add_trauma", 0.18)
	
	await get_tree().create_timer(0.5).timeout
	queue_free()
