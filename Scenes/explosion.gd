extends CanvasLayer

# Updated to match the exact node name in your scene tree!
@onready var particles = $Explosion if has_node("Explosion") else null
@onready var color_rect = $ColorRect if has_node("ColorRect") else null

var explosion_position: Vector2 = Vector2.ZERO

func _ready():
	if particles:
		particles.global_position = explosion_position
		particles.restart()
	
	if color_rect:
		color_rect.modulate.a = 0.0 
		var tween = create_tween()
		
		# 1. Flash the screen slightly dark instantly (0.1s)
		tween.tween_property(color_rect, "modulate:a", 0.3, 0.1)
		
		# 2. Hold the smoke at maximum thickness for half a second
		tween.tween_interval(0.5)
		
		# 3. Fade it away very slowly over 2.5 seconds
		tween.tween_property(color_rect, "modulate:a", 0.0, 2.5)

func _on_timer_timeout():
	queue_free()
