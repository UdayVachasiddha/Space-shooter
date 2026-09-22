extends Area2D

var speed: int
var rotation_speed: int
var direction_x: float
var is_fake_hazard: bool = true

func _ready():
	add_to_group("fake_hazards")
	var rng = RandomNumberGenerator.new()
	var path: String = "res://Graphics/PNG/Meteors/" + str(rng.randi_range(1, 4)) + ".png"
	if has_node("Sprite"):
		$Sprite.texture = load(path)
		# Translucent holographic scanline tint
		$Sprite.modulate = Color(0.85, 0.9, 1.2, 0.75)
		
	var width = get_viewport().get_visible_rect().size[0]
	position = Vector2(rng.randi_range(30, width - 30), rng.randi_range(-140, -50))
	speed = rng.randi_range(220, 460)
	direction_x = rng.randf_range(-0.5, 0.5)
	rotation_speed = rng.randi_range(40, 100)

func _process(delta):
	var move_dir = Vector2(direction_x, 1.0).normalized()
	position += move_dir * speed * delta
	rotation_degrees += rotation_speed * delta
	
	# Shimmer effect
	if has_node("Sprite"):
		$Sprite.modulate.a = 0.65 + sin(Time.get_ticks_msec() * 0.015) * 0.15
		
	if position.y > get_viewport_rect().size.y + 100:
		queue_free()

func _on_body_entered(body):
	# Illusory hazard deals NO damage!
	if body.is_in_group("player") or body.is_in_group("ghost_ship"):
		_dissolve_illusion()

func _on_area_entered(area):
	if area.is_in_group("lasers") or "laser_modulate" in area:
		area.queue_free()
		_dissolve_illusion()

func _dissolve_illusion():
	$CollisionShape2D.set_deferred("disabled", true)
	if has_node("Sprite"):
		$Sprite.hide()
	if has_node("HoloParticles"):
		$HoloParticles.emitting = true
	if has_node("RippleSound"):
		$RippleSound.play()
		
	# Show "ILLUSION" popup
	var popup_scene = load("res://Scenes/score_popup.tscn")
	if popup_scene:
		var popup = popup_scene.instantiate()
		popup.global_position = global_position
		get_parent().add_child(popup)
		popup.setup("ILLUSION (0 DMG)", Color(0.6, 0.3, 1.0))
		
	await get_tree().create_timer(0.4).timeout
	queue_free()
