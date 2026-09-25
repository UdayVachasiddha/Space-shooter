extends Area2D

signal target_destroyed(pos: Vector2, target_node: Node2D)
signal hit_player(target_node: Node2D)

@export var max_health: int = 1
@export var is_dummy: bool = true
@export var speed: float = 0.0
@export var is_shield_tester: bool = false

var health: int = 1
var float_offset: float = 0.0
var base_pos: Vector2 = Vector2.ZERO
var reticle_rotation: float = 0.0
var is_dead: bool = false

var death_effect_scene: PackedScene = preload("res://Scenes/enemy_death_effect.tscn")
var hit_scene: PackedScene = preload("res://Scenes/laser_hit_effect.tscn")
var coin_scene: PackedScene = preload("res://Scenes/coin.tscn")

@onready var sprite: Sprite2D = $Sprite2D
@onready var collision_shape: CollisionShape2D = $CollisionShape2D

func _ready():
	health = max_health
	base_pos = position
	float_offset = randf() * TAU
	body_entered.connect(_on_body_entered)
	area_entered.connect(_on_area_entered)
	add_to_group("targets")

func _process(delta: float):
	if is_dead:
		return
		
	reticle_rotation += delta * 2.2
	queue_redraw()
	
	if is_dummy:
		float_offset += delta * 3.0
		position.y = base_pos.y + sin(float_offset) * 8.0
	elif is_shield_tester:
		# Slowly seek or move toward the player
		var player = get_tree().get_first_node_in_group("player")
		if player and is_instance_valid(player):
			var dir = (player.global_position - global_position).normalized()
			position += dir * maxf(speed, 110.0) * delta
		else:
			position.y += maxf(speed, 100.0) * delta
	else:
		# Gentle downward movement
		position.y += maxf(speed, 85.0) * delta
		if position.y > 800:
			queue_free()

func _draw():
	if is_dead:
		return
	# Holographic Combat Target Lock Reticle
	var reticle_color = Color(0.1, 0.95, 1.0, 0.75) if is_dummy else Color(1.0, 0.75, 0.2, 0.85)
	if is_shield_tester:
		reticle_color = Color(1.0, 0.3, 0.4, 0.9)
		
	var radius: float = 38.0
	# Outer segmented ring
	for i in range(4):
		var start_angle = reticle_rotation + (i * PI / 2.0) + 0.15
		var end_angle = start_angle + (PI / 2.0) - 0.3
		draw_arc(Vector2.ZERO, radius, start_angle, end_angle, 8, reticle_color, 2.0, true)
	
	# Tactical corner ticks
	var tick_len: float = 8.0
	for angle in [0.0, PI * 0.5, PI, PI * 1.5]:
		var dir = Vector2.RIGHT.rotated(angle + reticle_rotation)
		draw_line(dir * (radius - tick_len), dir * (radius + tick_len), reticle_color, 1.5, true)
		
	# Inner targeting diamond
	var d_size: float = 10.0 + sin(Time.get_ticks_msec() * 0.008) * 2.0
	var diamond_pts = PackedVector2Array([
		Vector2(0, -d_size),
		Vector2(d_size, 0),
		Vector2(0, d_size),
		Vector2(-d_size, 0)
	])
	draw_polyline(diamond_pts, reticle_color * Color(1, 1, 1, 0.55), 1.2, true)

func take_damage(amount: int, hit_color: Color = Color(0.4, 1.8, 3.2)):
	if is_dead:
		return
	health -= amount
	
	# Hit flash on sprite
	if sprite:
		var orig_mod = sprite.modulate
		sprite.modulate = Color(3.0, 3.0, 3.0, 1.0)
		var tw = create_tween()
		tw.tween_property(sprite, "modulate", orig_mod, 0.12)
		
	if health <= 0:
		destroy_target()

func destroy_target():
	if is_dead:
		return
	is_dead = true
	
	set_deferred("monitoring", false)
	set_deferred("monitorable", false)
	if has_node("CollisionShape2D"):
		$CollisionShape2D.set_deferred("disabled", true)
	
	# Spawn enemy death wreckage effect
	if death_effect_scene and is_inside_tree():
		var effect = death_effect_scene.instantiate()
		effect.global_position = global_position
		if get_tree().current_scene:
			get_tree().current_scene.call_deferred("add_child", effect)
		elif get_parent():
			get_parent().call_deferred("add_child", effect)
	
	# Spawn energy credit coin into designated Coins container if available
	if coin_scene and is_inside_tree():
		var coin = coin_scene.instantiate()
		coin.global_position = global_position
		var coin_container = null
		if get_tree().current_scene:
			coin_container = get_tree().current_scene.find_child("Coins", true, false)
		if coin_container:
			coin_container.call_deferred("add_child", coin)
		elif get_tree().current_scene:
			get_tree().current_scene.call_deferred("add_child", coin)
		elif get_parent():
			get_parent().call_deferred("add_child", coin)
	
	target_destroyed.emit(global_position, self)
	queue_free()

func _on_area_entered(area: Area2D):
	if is_dead:
		return
	if area.is_in_group("lasers") or "laser_modulate" in area or area.name.to_lower().begins_with("laser"):
		var hit_col = Color(0.4, 1.8, 3.2)
		if "laser_modulate" in area:
			hit_col = area.laser_modulate
			
		# Spawn laser hit sparks
		if hit_scene and is_inside_tree() and get_parent():
			var spark = hit_scene.instantiate()
			spark.global_position = area.global_position
			spark.setup(hit_col, Vector2.DOWN)
			get_parent().call_deferred("add_child", spark)
		
		area.queue_free()
		take_damage(1, hit_col)

func _on_body_entered(body: Node2D):
	if is_dead:
		return
	if body.is_in_group("player"):
		hit_player.emit(self)
		if body.has_shield:
			body.break_shield()
		elif body.has_method("play_collision_sound"):
			body.play_collision_sound()
		destroy_target()
