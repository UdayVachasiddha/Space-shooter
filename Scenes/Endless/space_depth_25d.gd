extends Node2D

@onready var light_shafts: ColorRect = $VolumetricLightShafts
@onready var deep_stardust: CPUParticles2D = $DeepStardust
@onready var mid_stardust: CPUParticles2D = $MidStardust
@onready var near_streaks: CPUParticles2D = $NearWarpStreaks

var parallax_offset: Vector2 = Vector2.ZERO
var target_offset: Vector2 = Vector2.ZERO

func _ready():
	z_index = -5 # Deep background plane behind asteroids and player

func _process(delta: float):
	var move_input = Input.get_vector("Left", "Right", "Up", "Down")
	target_offset = -move_input * 22.0
	parallax_offset = parallax_offset.lerp(target_offset, delta * 3.5)
	
	position = parallax_offset
	
	if deep_stardust:
		deep_stardust.position = -parallax_offset * 0.3
	if mid_stardust:
		mid_stardust.position = -parallax_offset * 0.6
