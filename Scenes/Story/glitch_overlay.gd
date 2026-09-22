extends CanvasLayer

@onready var color_rect: ColorRect = $ColorRect
@onready var whiteout_rect: ColorRect = $WhiteoutRect

var glitch_material: ShaderMaterial

func _ready():
	if color_rect and color_rect.material is ShaderMaterial:
		glitch_material = color_rect.material
		glitch_material.set_shader_parameter("glitch_intensity", 0.0)
		glitch_material.set_shader_parameter("scanline_intensity", 0.15)
		glitch_material.set_shader_parameter("matrix_mode", false)
	if whiteout_rect:
		whiteout_rect.modulate.a = 0.0

func flash_glitch(intensity: float = 0.8, duration: float = 0.3):
	if not glitch_material:
		return
	var tween = create_tween()
	glitch_material.set_shader_parameter("glitch_intensity", intensity)
	tween.tween_method(func(val: float):
		if glitch_material:
			glitch_material.set_shader_parameter("glitch_intensity", val)
	, intensity, 0.0, duration).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

func trigger_heavy_glitch(intensity: float = 1.0, duration: float = 0.5):
	flash_glitch(intensity, duration)

func trigger_damage_glitch(intensity: float = 0.85, duration: float = 0.28):
	flash_glitch(intensity, duration)

func set_matrix_mode(active: bool):
	if glitch_material:
		glitch_material.set_shader_parameter("matrix_mode", active)

func set_glitch_intensity(val: float):
	if glitch_material:
		glitch_material.set_shader_parameter("glitch_intensity", val)

func flash_whiteout(in_time: float = 0.2, hold_time: float = 0.3, out_time: float = 0.5):
	if not whiteout_rect:
		return
	var tween = create_tween()
	tween.tween_property(whiteout_rect, "modulate:a", 1.0, in_time)
	tween.tween_interval(hold_time)
	tween.tween_property(whiteout_rect, "modulate:a", 0.0, out_time)
	await tween.finished
