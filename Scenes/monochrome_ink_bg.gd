extends Node2D

@onready var background_rect: ColorRect = $BackgroundRect

var time_passed: float = 0.0
var scroll_offset: Vector2 = Vector2.ZERO
var base_scroll_speed: float = 0.0  # Disabled - static background
var current_speed_mult: float = 1.0
var target_speed_mult: float = 1.0
var parallax_strength: float = 1.0

# Reference to the shader material
var shader_material: ShaderMaterial = null

func _ready():
	z_index = -20
	
	# Get reference to shader material
	if background_rect and background_rect.material:
		shader_material = background_rect.material as ShaderMaterial

func _process(delta):
	time_passed += delta
	
	# DISABLED: No scrolling for static background
	# Keep scroll_offset at zero
	scroll_offset = Vector2.ZERO
	
	# Update shader uniforms (only time for subtle animation if desired)
	if shader_material:
		shader_material.set_shader_parameter("time", time_passed)
		shader_material.set_shader_parameter("scroll_offset", scroll_offset)
		shader_material.set_shader_parameter("parallax_strength", parallax_strength)

func set_parallax_strength(strength: float):
	parallax_strength = clampf(strength, 0.0, 2.0)

func set_scroll_speed(speed: float):
	base_scroll_speed = speed

func get_current_time() -> float:
	return time_passed

# Transition effects
func fade_in(duration: float = 2.0):
	if background_rect:
		var tween = create_tween()
		tween.tween_property(background_rect, "modulate:a", 1.0, duration).from_current()

func fade_out(duration: float = 2.0):
	if background_rect:
		var tween = create_tween()
		tween.tween_property(background_rect, "modulate:a", 0.0, duration).from_current()

# Set background intensity for different effects
func set_intensity(intensity: float):
	if shader_material:
		shader_material.set_shader_parameter("parallax_strength", intensity)