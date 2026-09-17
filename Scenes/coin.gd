extends Area2D

enum CollectibleType { COIN, KEY }
@export var type: CollectibleType = CollectibleType.COIN

var velocity: Vector2 = Vector2.ZERO
var magnet_radius: float = 175.0
var magnet_speed: float = 520.0
var float_rot_speed: float = 2.5
var is_collected: bool = false

@onready var sprite: Sprite2D = $Sprite2D

const TEX_COIN = preload("res://Graphics/PNG/Power-ups/star_gold.png")
const TEX_KEY = preload("res://Graphics/PNG/Power-ups/powerupYellow_bolt.png")
const SFX_COIN = preload("res://Audio/sfx_zap.ogg")
const SFX_KEY = preload("res://Audio/sfx_twoTone.ogg")

func _ready():
	if Global.is_story_mode:
		queue_free()
		return
	magnet_radius = Global.get_effective_magnet_radius()
	velocity = Vector2(randf_range(-60.0, 60.0), randf_range(-100.0, -30.0))
	float_rot_speed = randf_range(-3.0, 3.0)
	
	if type == CollectibleType.KEY:
		sprite.texture = TEX_KEY
		sprite.scale = Vector2(0.5, 0.5)
		modulate = Color(1.3, 1.3, 0.4, 1.0)
	else:
		sprite.texture = TEX_COIN
		sprite.scale = Vector2(0.65, 0.65)
		modulate = Color(1.3, 1.15, 0.4, 1.0)
		
	body_entered.connect(_on_body_entered)

func _process(delta: float):
	if is_collected:
		return
		
	sprite.rotation += float_rot_speed * delta
	
	# Gravity and passive downward drift
	velocity.y = move_toward(velocity.y, 90.0, 140.0 * delta)
	velocity.x = move_toward(velocity.x, 0.0, 45.0 * delta)
	
	# Proximity magnetic attraction toward the starfighter
	var player = get_tree().get_first_node_in_group("player")
	if player and is_instance_valid(player) and player.visible:
		var dist = global_position.distance_to(player.global_position)
		if dist < magnet_radius:
			var dir = (player.global_position - global_position).normalized()
			var pull_factor = clampf(1.0 - (dist / magnet_radius), 0.25, 1.0)
			velocity = velocity.move_toward(dir * magnet_speed, 980.0 * delta * (1.0 + pull_factor))
	
	position += velocity * delta
	
	if position.y > 760:
		queue_free()

func _on_body_entered(body: Node2D):
	if is_collected:
		return
	if body.is_in_group("player") or body.name == "Player":
		collect()

func collect():
	is_collected = true
	set_deferred("monitoring", false)
	set_deferred("monitorable", false)
	
	var sfx = AudioStreamPlayer.new()
	if type == CollectibleType.KEY:
		Global.add_keys(1)
		sfx.stream = SFX_KEY
		sfx.pitch_scale = randf_range(1.15, 1.3)
	else:
		var credit_amount = int(round(1.0 * Global.get_sector_credit_multiplier()))
		Global.add_credits(maxi(1, credit_amount))
		sfx.stream = SFX_COIN
		sfx.pitch_scale = randf_range(1.4, 1.8)
		
	sfx.volume_db = -4.0
	var parent = get_parent()
	if parent:
		parent.add_child(sfx)
		sfx.play()
		sfx.finished.connect(sfx.queue_free)
	
	# Pickup scale burst and fade
	var t = create_tween().set_parallel(true)
	t.tween_property(sprite, "scale", sprite.scale * 1.6, 0.14)
	t.tween_property(sprite, "modulate:a", 0.0, 0.14)
	t.chain().tween_callback(queue_free)
