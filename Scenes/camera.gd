extends Camera2D

@export var decay: float = 2.2 # How quickly shake stops (higher = faster recovery)
@export var max_offset: Vector2 = Vector2(18.0, 14.0) # Max shake displacement in pixels
@export var max_roll: float = 0.04 # Max rotation in radians

var trauma: float = 0.0 # Current trauma level [0.0 - 1.0]
var trauma_power: int = 2 # Quadratic polynomial falloff for punchy feel
var default_offset: Vector2 = Vector2.ZERO

func _ready():
	add_to_group("camera")
	default_offset = offset

func add_trauma(amount: float):
	trauma = clampf(trauma + amount, 0.0, 1.0)

func _process(delta):
	if trauma > 0.0:
		trauma = maxf(trauma - decay * delta, 0.0)
		shake()
	elif offset != default_offset or rotation != 0.0:
		offset = default_offset
		rotation = 0.0

func shake():
	var amount = pow(trauma, trauma_power)
	rotation = max_roll * amount * randf_range(-1.0, 1.0)
	offset.x = default_offset.x + max_offset.x * amount * randf_range(-1.0, 1.0)
	offset.y = default_offset.y + max_offset.y * amount * randf_range(-1.0, 1.0)
