extends Area2D

@export var drift_speed: float = 85.0
@export var anomaly_score: int = 150

@onready var core_sprite: Sprite2D = $CoreSprite
@onready var flare_sprite: Sprite2D = $FlareSprite
@onready var shadow_sprite: Sprite2D = $ShadowSprite
@onready var particles: CPUParticles2D = $AuraParticles

var drift_dir: Vector2 = Vector2(-0.22, 0.98).normalized()
var pulse_time: float = 0.0

func _ready():
	z_index = 8
	add_to_group("anomalies")
	body_entered.connect(_on_body_entered)

func _process(delta: float):
	position += drift_dir * drift_speed * delta
	
	pulse_time += delta * 4.0
	var s = 0.9 + sin(pulse_time) * 0.12
	if core_sprite:
		core_sprite.scale = Vector2(s, s)
		core_sprite.rotation += delta * 1.8
	if flare_sprite:
		flare_sprite.scale = Vector2(s * 1.3, s * 1.3)
		flare_sprite.rotation -= delta * 0.9
		
	# Despawn when off screen
	if position.y > 850 or position.x < -100:
		queue_free()

func _on_body_entered(body: Node2D):
	if body.is_in_group("player"):
		_collect(body)

func _collect(player_node: Node2D):
	Global.score += anomaly_score
	get_tree().call_group("ui", "_update_score", Global.score)
	
	# Spawn floating score popup
	var popup_scene = preload("res://Scenes/score_popup.tscn")
	if popup_scene:
		var popup = popup_scene.instantiate()
		popup.global_position = global_position
		get_parent().add_child(popup)
		popup.setup("+%d ANOMALY" % anomaly_score, Color(0.2, 0.9, 1.0))
		
	# Collection sound
	var sfx = AudioStreamPlayer.new()
	sfx.stream = preload("res://Audio/sfx_shieldUp.ogg")
	sfx.pitch_scale = 1.35
	sfx.volume_db = 2.0
	get_parent().add_child(sfx)
	sfx.play()
	sfx.finished.connect(sfx.queue_free)
	
	queue_free()
