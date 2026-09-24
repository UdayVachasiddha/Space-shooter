extends Area2D

@export var speed: float = 850.0
var direction: Vector2 = Vector2.UP
var shooter_peer_id: int = 1
var shooter_team: String = "red"
var damage: float = 15.0

@onready var sprite: Sprite2D = $Sprite2D

func _ready():
	rotation = direction.angle() + PI / 2.0
	if shooter_team == "red":
		sprite.modulate = Color(1.0, 0.25, 0.25)
	else:
		sprite.modulate = Color(0.3, 0.75, 1.0)
	
	area_entered.connect(_on_area_entered)
	body_entered.connect(_on_body_entered)

func _process(delta: float):
	position += direction * speed * delta
	if position.y < -150 or position.y > 870 or position.x < -150 or position.x > 1430:
		queue_free()

func _on_body_entered(body: Node2D):
	_handle_hit(body)

func _on_area_entered(area: Area2D):
	_handle_hit(area)

func _handle_hit(target: Node):
	if target == null:
		return
	
	# Don't hit the shooter
	var target_pid = target.get("peer_id")
	if target_pid == null or target_pid == shooter_peer_id:
		return
	
	var target_team = target.get("team")
	if target_team != null:
		# Friendly fire check (solo FFA pilots are enemies, not friendly)
		var ff_enabled = MultiplayerManager.match_settings.get("friendly_fire", false)
		if target_team != "solo" and target_team == shooter_team and not ff_enabled:
			return
	
	# Ceasefire check in Keep The Flag
	if MultiplayerManager.match_settings.get("game_mode", "") == "keep_the_flag" and MultiplayerManager.is_ceasefire_active:
		var flag_center = Vector2(640, 360)
		var rad = MultiplayerManager.flag_damage_radius
		var shooter_dist = global_position.distance_to(flag_center)
		var target_dist = target.global_position.distance_to(flag_center)
		if shooter_dist > rad or target_dist > rad:
			# Outside ceasefire zone: damage is nullified!
			queue_free()
			return
	
	if target.has_method("take_multiplayer_damage"):
		target.take_multiplayer_damage(damage, shooter_peer_id)
	
	queue_free()
