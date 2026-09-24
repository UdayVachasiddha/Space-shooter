extends CanvasLayer

@onready var flash_rect = $FlashRect
@onready var shockwave_node = $ShockwaveNode
@onready var explosion_container = $ExplosionContainer
@onready var particles = $ExplosionContainer/Explosion
@onready var emp_sparks = $ExplosionContainer/EmpSparks
@onready var cosmic_smoke = $ExplosionContainer/CosmicSmoke
@onready var audio_boom = $AudioBoom
@onready var audio_zap = $AudioZap

var explosion_position: Vector2 = Vector2.ZERO

# Compatibility property so any caller assigning global_position to CanvasLayer works safely
var global_position: Vector2:
	get:
		return explosion_position
	set(val):
		explosion_position = val
		if explosion_container:
			explosion_container.global_position = val

# Primary shockwave parameters
var ring1_radius: float = 0.0
var ring1_alpha: float = 1.0
var ring1_width: float = 16.0

# Secondary shockwave parameters
var ring2_radius: float = 0.0
var ring2_alpha: float = 0.8
var ring2_width: float = 10.0

var is_animating: bool = false

func _ready():
	# Position particle container at detonation center
	if explosion_container:
		explosion_container.global_position = explosion_position
		
	# Trigger layered particle bursts
	if particles:
		particles.restart()
	if emp_sparks:
		emp_sparks.restart()
	if cosmic_smoke:
		cosmic_smoke.restart()
		
	# Play heavy layered audio
	if audio_boom:
		audio_boom.pitch_scale = randf_range(0.68, 0.76)
		audio_boom.play()
	if audio_zap:
		audio_zap.pitch_scale = randf_range(0.72, 0.85)
		audio_zap.play()
		
	# Camera trauma punch
	get_tree().call_group("camera", "add_trauma", 0.95)
	
	# Connect shockwave draw callback
	if shockwave_node:
		shockwave_node.draw.connect(_on_shockwave_draw)
		
	is_animating = true
	_animate_effects()

func _process(_delta):
	if is_animating and shockwave_node:
		shockwave_node.queue_redraw()

func _animate_effects():
	# 1. Screen Flash: instant radiant burst decaying into electric blue then transparent
	if flash_rect:
		flash_rect.modulate = Color(1.0, 1.0, 1.0, 0.0)
		var flash_tween = create_tween()
		# Rapid flash spike
		flash_tween.tween_property(flash_rect, "modulate", Color(1.0, 1.0, 1.0, 0.85), 0.03)
		# Crossfade to electric cyan aura
		flash_tween.tween_property(flash_rect, "modulate", Color(0.25, 0.85, 1.0, 0.45), 0.08)
		# Dissolve smoothly
		flash_tween.tween_property(flash_rect, "modulate", Color(0.1, 0.4, 0.9, 0.0), 0.45)
		
	# 2. Primary Shockwave: fast expanding ring sweeping outward past screen edges
	var r1_tween = create_tween().set_parallel(true)
	r1_tween.tween_property(self, "ring1_radius", 1000.0, 0.65).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)
	r1_tween.tween_property(self, "ring1_alpha", 0.0, 0.65).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	r1_tween.tween_property(self, "ring1_width", 2.0, 0.65)
	
	# 3. Secondary Shockwave: hot golden inner pulse slightly delayed
	var r2_tween = create_tween().set_parallel(true)
	r2_tween.tween_interval(0.05)
	r2_tween.chain().tween_property(self, "ring2_radius", 720.0, 0.55).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	r2_tween.tween_property(self, "ring2_alpha", 0.0, 0.55).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	r2_tween.tween_property(self, "ring2_width", 1.5, 0.55)
	
	r1_tween.chain().tween_callback(func(): is_animating = false)

func _on_shockwave_draw():
	# Primary electric cyan ring with glowing aura
	if ring1_radius > 0.0 and ring1_alpha > 0.01:
		var aura_col = Color(0.15, 0.6, 1.0, ring1_alpha * 0.35)
		shockwave_node.draw_arc(explosion_position, ring1_radius, 0.0, TAU, 72, aura_col, ring1_width * 2.2, true)
		var core_col = Color(0.65, 0.95, 1.0, ring1_alpha)
		shockwave_node.draw_arc(explosion_position, ring1_radius, 0.0, TAU, 72, core_col, ring1_width, true)
		
	# Secondary fiery gold pulse
	if ring2_radius > 0.0 and ring2_alpha > 0.01:
		var gold_aura = Color(1.0, 0.5, 0.1, ring2_alpha * 0.3)
		shockwave_node.draw_arc(explosion_position, ring2_radius, 0.0, TAU, 64, gold_aura, ring2_width * 2.0, true)
		var gold_core = Color(1.0, 0.9, 0.4, ring2_alpha)
		shockwave_node.draw_arc(explosion_position, ring2_radius, 0.0, TAU, 64, gold_core, ring2_width, true)

func trigger_massive_bomb() -> void:
	if flash_rect:
		var tw = create_tween()
		tw.tween_property(flash_rect, "modulate:a", 0.95, 0.05)
		tw.tween_property(flash_rect, "modulate:a", 0.0, 0.45)

func _on_timer_timeout():
	queue_free()
