extends CanvasLayer

# 1. Variables declared at the top scope!
@onready var particles = $Explosion if has_node("Explosion") else null
@onready var color_rect = $ColorRect if has_node("ColorRect") else null

# Variable to receive the player's position from level_2.gd
var explosion_position: Vector2 = Vector2.ZERO

func _ready():
	# 2. Move the particles to the ship and fire them
	if particles:
		particles.global_position = explosion_position
		particles.restart()
	
	# 3. Handle the smoke fade
	if color_rect:
		color_rect.modulate.a = 1.0 # Fully cover screen
		var tween = create_tween()
		# Hold the smoke cover for 0.6 seconds, then fade it out over 0.4 seconds
		tween.tween_interval(0.6)
		tween.tween_property(color_rect, "modulate:a", 0.0, 0.4)

func _on_timer_timeout():
	queue_free()
