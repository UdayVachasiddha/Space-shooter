extends Node2D

@onready var particles: CPUParticles2D = $Sparks

func _ready():
	if particles:
		particles.emitting = true
	get_tree().create_timer(0.35).timeout.connect(queue_free)

func setup(spark_color: Color = Color(0.4, 0.9, 1.0), impact_normal: Vector2 = Vector2.UP):
	if not particles:
		particles = get_node_or_null("Sparks")
	if particles:
		# HDR bloom boost
		particles.modulate = Color(spark_color.r * 1.6, spark_color.g * 1.6, spark_color.b * 1.6, 1.0)
		if impact_normal != Vector2.ZERO:
			particles.direction = impact_normal
		particles.restart()
