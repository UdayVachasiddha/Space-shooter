extends Area2D

@export var duration: float = 4.5
@export var max_hits: int = 3
var current_hits: int = 0
var time_alive: float = 0.0
var is_shattering: bool = false

@onready var ship_sprite = $ShipSprite
@onready var label = $DecoyLabel
@onready var thruster_particles = $ThrusterParticles
@onready var zap_sound = $ZapSound

func _ready():
	add_to_group("decoy")
	add_to_group("player_target")
	
	# Start with a hologram glitch fade-in
	modulate.a = 0.0
	var tw = create_tween().set_parallel(true)
	tw.tween_property(self, "modulate:a", 0.88, 0.2)
	tw.tween_property(ship_sprite, "scale", Vector2(1.0, 1.0), 0.2).from(Vector2(0.3, 0.3))
	
	# Connect hit detection
	area_entered.connect(_on_area_entered)
	body_entered.connect(_on_body_entered)
	
	# Emit holographic interference resonance to reveal & glitch active boss clones
	get_tree().call_group("boss_clone", "reveal_glitch", 4.0)

func setup(player_texture: Texture2D = null):
	if player_texture and ship_sprite:
		ship_sprite.texture = player_texture

func _process(delta):
	if is_shattering:
		return
		
	time_alive += delta
	
	# Subtle holographic scanline jitter and breathing
	var jitter_x = randf_range(-1.2, 1.2) if randf() < 0.25 else 0.0
	var breath = 1.0 + sin(time_alive * 9.0) * 0.04
	ship_sprite.position.x = jitter_x
	ship_sprite.scale = Vector2(breath, breath)
	
	# Holographic phosphor flicker
	var alpha_flicker = 0.78 + sin(time_alive * 16.0) * 0.12
	if randf() < 0.05:
		alpha_flicker = 0.45 # brief desync flicker
	ship_sprite.modulate = Color(0.2, 1.8, 2.6, alpha_flicker)
	
	if time_alive >= duration:
		shatter_decoy(true)

func _on_area_entered(area):
	if is_shattering:
		return
	# Enemy lasers or projectiles
	if area.is_in_group("enemy_lasers") or area.name.begins_with("EnemyLaser") or area.is_in_group("enemy_projectiles"):
		area.queue_free()
		take_hit()

func _on_body_entered(body):
	if is_shattering:
		return
	if body.is_in_group("enemies") or body.is_in_group("meteors"):
		take_hit()

func take_hit():
	current_hits += 1
	
	# Visual glitch hit reaction
	var flash_tw = create_tween()
	ship_sprite.modulate = Color(3.5, 3.5, 3.5, 1.0)
	flash_tw.tween_property(ship_sprite, "modulate", Color(0.2, 1.8, 2.6, 0.85), 0.1)
	
	if current_hits >= max_hits:
		shatter_decoy(false)

func shatter_decoy(_timed_out: bool = false):
	if is_shattering:
		return
	is_shattering = true
	remove_from_group("decoy")
	remove_from_group("player_target")
	
	# Play electronic disruption sound
	if zap_sound:
		zap_sound.pitch_scale = randf_range(1.5, 1.9)
		zap_sound.play()
		
	# Clear enemy projectiles in a small EMP radius
	var parent = get_parent()
	if parent:
		for laser in get_tree().get_nodes_in_group("enemy_lasers"):
			if is_instance_valid(laser) and global_position.distance_to(laser.global_position) < 140.0:
				laser.queue_free()
				
	# EMP burst causes another distortion shockwave on phantom clones
	get_tree().call_group("boss_clone", "reveal_glitch", 2.5)
				
	# Shatter animation: scanlines tear and dissipate
	var tw = create_tween().set_parallel(true)
	tw.tween_property(ship_sprite, "scale:x", 2.2, 0.22).set_trans(Tween.TRANS_QUAD)
	tw.tween_property(ship_sprite, "scale:y", 0.05, 0.22)
	tw.tween_property(ship_sprite, "modulate:a", 0.0, 0.22)
	if label:
		tw.tween_property(label, "modulate:a", 0.0, 0.15)
		
	await tw.finished
	queue_free()
