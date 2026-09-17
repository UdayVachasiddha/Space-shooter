extends Area2D

@export var speed: float = 110.0
@export var amplitude: float = 180.0
@export var frequency: float = 2.0

var center_x: float = 640.0
var time_passed: float = 0.0
var can_collide: bool = true

var laser_scene: PackedScene = preload("res://Scenes/enemy_laser.tscn")
var death_effect_scene: PackedScene = preload("res://Scenes/enemy_death_effect.tscn")

func _ready():
	var rng = RandomNumberGenerator.new()
	rng.randomize()
	
	# Start at top with random horizontal center
	var view_width = get_viewport_rect().size.x
	center_x = rng.randf_range(amplitude + 40.0, view_width - amplitude - 40.0)
	position = Vector2(center_x, -50.0)
	time_passed = rng.randf_range(0.0, PI * 2.0)
	
	$ShootTimer.wait_time = rng.randf_range(1.5, 2.4)
	$ShootTimer.start()

func _process(delta):
	time_passed += delta
	position.x = center_x + sin(time_passed * frequency) * amplitude
	position.y += speed * delta
	
	if position.y > 780.0:
		queue_free()

func _on_shoot_timer_timeout():
	if not can_collide:
		return
	
	var laser = laser_scene.instantiate()
	laser.global_position = $LaserPos.global_position
	get_parent().add_child(laser)
	
	$LaserSound.pitch_scale = randf_range(0.88, 1.08)
	$LaserSound.play()

func _on_area_entered(area):
	if not can_collide:
		return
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

func _on_body_entered(body):
	if not can_collide:
		return
	if body.name == "Player" or body.has_method("play_collision_sound"):
		var level = get_tree().current_scene
		if level and level.has_method("_on_meteor_collision"):
			level._on_meteor_collision()
		explode()

func explode():
	if not can_collide:
		return
	can_collide = false
	$CollisionShape2D.set_deferred("disabled", true)
	$ShootTimer.stop()
	
	# Report kill to Level for score and popup
	var level = get_tree().current_scene
	if level and level.has_method("register_kill"):
		level.register_kill(global_position, 100, "ENEMY")
	
	# Spawn dynamic destroyed ship debris animation
	var effect = death_effect_scene.instantiate()
	effect.global_position = global_position
	get_parent().add_child(effect)
	
	_spawn_drops()
	queue_free()

func _spawn_drops():
	if Global.is_story_mode:
		return
	var level = get_tree().current_scene
	if not level:
		return
	var coin_scene = load("res://Scenes/coin.tscn")
	if not coin_scene:
		return
	var roll = randf()
	if roll < 0.05:
		var key = coin_scene.instantiate()
		key.type = key.CollectibleType.KEY
		key.global_position = global_position
		level.call_deferred("add_child", key)
	var count = randi_range(2, 5)
	for i in range(count):
		var coin = coin_scene.instantiate()
		coin.type = coin.CollectibleType.COIN
		coin.global_position = global_position + Vector2(randf_range(-18.0, 18.0), randf_range(-18.0, 18.0))
		level.call_deferred("add_child", coin)

