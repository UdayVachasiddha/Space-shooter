extends Area2D

@export var speed: float = 120.0
@export var amplitude: float = 100.0
@export var frequency: float = 2.5

var center_x: float = 640.0
var time_passed: float = 0.0
var can_collide: bool = true
var is_light: bool = true

func _ready():
	add_to_group("enemies")
	var rng = RandomNumberGenerator.new()
	rng.randomize()
	
	var view_width = get_viewport_rect().size.x
	center_x = rng.randf_range(amplitude + 40.0, view_width - amplitude - 40.0)
	position = Vector2(center_x, -50.0)
	time_passed = rng.randf_range(0.0, PI * 2.0)
	
	_update_color()

func _update_color():
	if is_light:
		modulate = Color(0.3, 1.0, 0.4, 1.0) # Light/healing green
	else:
		modulate = Color(1.0, 0.2, 0.2, 1.0) # Dark/damaging red

func _on_shift_timer_timeout():
	is_light = !is_light
	_update_color()

func _process(delta):
	time_passed += delta
	position.x = center_x + sin(time_passed * frequency) * amplitude
	position.y += speed * delta
	
	if position.y > 780.0:
		queue_free()

func _on_body_entered(body):
	if not can_collide:
		return
	if body.name == "Player":
		if is_light:
			# Heal the player
			if body.has_method("collect_powerup"):
				body.collect_powerup(1) # 1 is Health
		else:
			# Damage the player
			var level = get_tree().current_scene
			if level and level.has_method("_on_meteor_collision"):
				level._on_meteor_collision()
				
		explode()

func _on_area_entered(area):
	if not can_collide:
		return
	var hit_color = Color(0.4, 1.8, 3.2)
	if "laser_modulate" in area:
		hit_color = area.laser_modulate
	if ResourceLoader.exists("res://Scenes/laser_hit_effect.tscn"):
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
	if has_node("CollisionShape2D"):
		$CollisionShape2D.set_deferred("disabled", true)
		
	var level = get_tree().current_scene
	if level and level.has_method("register_kill"):
		level.register_kill(global_position, 150, "SHIFTING_ENEMY")
	
	if ResourceLoader.exists("res://Scenes/enemy_death_effect.tscn"):
		var death_effect_scene = preload("res://Scenes/enemy_death_effect.tscn")
		var effect = death_effect_scene.instantiate()
		effect.global_position = global_position
		get_parent().add_child(effect)
	
	queue_free()
