extends Area2D

var speed: int
var rotation_speed: int
var direction_x: float

signal collision
var can_collide := true
var phase_timer: float = 0.0
var next_phase_time: float = 0.8
var is_glitched_meteor: bool = true

func _ready():
	add_to_group("glitched_hazards")
	var rng := RandomNumberGenerator.new()
	
	# Texture
	var path: String = "res://Graphics/PNG/Meteors/" + str(rng.randi_range(1, 4)) + ".png"
	if has_node("Sprite"):
		$Sprite.texture = load(path)
		$Sprite.modulate = Color(0.2, 2.2, 1.4, 0.9)
	
	# Start position
	var width = get_viewport().get_visible_rect().size[0]
	var random_x = rng.randi_range(30, width - 30)
	var random_y = rng.randi_range(-140, -60)
	position = Vector2(random_x, random_y)
	
	speed = rng.randi_range(240, 480)
	direction_x = rng.randf_range(-0.6, 0.6)
	rotation_speed = rng.randi_range(60, 160)
	next_phase_time = rng.randf_range(0.6, 1.2)

func _process(delta):
	var move_dir = Vector2(direction_x, 1.0).normalized()
	position += move_dir * speed * delta
	rotation_degrees += rotation_speed * delta
	
	# Matrix Teleport Phase Glitch
	phase_timer += delta
	if phase_timer >= next_phase_time:
		phase_timer = 0.0
		next_phase_time = randf_range(0.7, 1.4)
		_execute_phase_glitch()
	
	# Despawn when off screen
	var view_size = get_viewport_rect().size
	if position.y > view_size.y + 100 or position.x < -200 or position.x > view_size.x + 200:
		queue_free()

func _execute_phase_glitch():
	# Sudden lateral displacement simulating packet loss / matrix glitch
	var shift = randf_range(-42.0, 42.0)
	var view_w = get_viewport_rect().size.x
	position.x = clampf(position.x + shift, 32.0, view_w - 32.0)
	
	if has_node("GlitchSound"):
		$GlitchSound.pitch_scale = randf_range(1.4, 2.2)
		$GlitchSound.play()
		
	# Brief visual phantom flicker
	if has_node("Sprite"):
		$Sprite.modulate = Color(3.0, 1.0, 3.0, 1.0)
		var t = create_tween()
		t.tween_property($Sprite, "modulate", Color(0.2, 2.2, 1.4, 0.9), 0.12)

func _on_body_entered(_body):
	if can_collide:
		collision.emit()
		explode(true)

func _on_area_entered(area):
	if area.is_in_group("wormholes") or "destination_sector" in area:
		return
	if not (area.is_in_group("lasers") or "laser_modulate" in area or area.name.to_lower().begins_with("laser")):
		return
		
	var hit_color = Color(0.2, 2.5, 1.8)
	if "laser_modulate" in area:
		hit_color = area.laser_modulate
	var hit_scene = preload("res://Scenes/laser_hit_effect.tscn")
	var spark = hit_scene.instantiate()
	spark.global_position = area.global_position
	get_parent().add_child(spark)
	spark.setup(hit_color, Vector2.DOWN)
	
	area.queue_free()
	explode(false)

func explode(hit_player: bool = false):
	if not can_collide:
		return
	can_collide = false
	$CollisionShape2D.set_deferred("disabled", true)
	if has_node("ExplosionSound"):
		$ExplosionSound.pitch_scale = randf_range(1.2, 1.6)
		$ExplosionSound.play()
	if has_node("Sprite"):
		$Sprite.hide()
		
	if has_node("DigitalDebris"):
		$DigitalDebris.emitting = true
		
	# Report score to Level
	var level = get_tree().current_scene
	if level and level.has_method("register_kill"):
		level.register_kill(global_position, 35, "GLITCH_METEOR")
		
	# If Story Mode glitch overlay is present, trigger a sharp digital glitch pulse
	if hit_player and level and "glitch_overlay" in level and level.glitch_overlay:
		level.glitch_overlay.trigger_damage_glitch(1.0, 0.35)
		
	get_tree().call_group("camera", "add_trauma", 0.22)
	
	await get_tree().create_timer(0.45).timeout
	queue_free()
