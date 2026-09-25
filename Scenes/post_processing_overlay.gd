extends CanvasLayer

@onready var effect_rect = $EffectRect
var mat: ShaderMaterial = null
var is_critical_hull: bool = false
var shockwave_tween: Tween = null
var hit_tween: Tween = null
var default_scanline_intensity: float = 0.06
var default_vignette_intensity: float = 0.28
var default_vignette_opacity: float = 0.75

func _ready():
	if effect_rect and effect_rect.material is ShaderMaterial:
		mat = effect_rect.material
		mat.set_shader_parameter("hit_flash_intensity", 0.0)
		mat.set_shader_parameter("critical_pulse", 0.0)
		mat.set_shader_parameter("shockwave_progress", 0.0)
		# Store default intensities with fallback
		var scanline_param = mat.get_shader_parameter("scanline_intensity")
		default_scanline_intensity = 0.06 if scanline_param == null else float(scanline_param)
		
		var vignette_intensity_param = mat.get_shader_parameter("vignette_intensity")
		default_vignette_intensity = 0.28 if vignette_intensity_param == null else float(vignette_intensity_param)
		
		var vignette_opacity_param = mat.get_shader_parameter("vignette_opacity")
		default_vignette_opacity = 0.75 if vignette_opacity_param == null else float(vignette_opacity_param)

func _process(_delta):
	if mat and is_critical_hull:
		var pulse = (sin(Time.get_ticks_msec() * 0.007) + 1.0) * 0.5
		# Rhythmic sharp heartbeat curve
		pulse = pow(pulse, 2.0)
		mat.set_shader_parameter("critical_pulse", pulse)

func set_critical_hull(active: bool):
	is_critical_hull = active
	if mat and not active:
		mat.set_shader_parameter("critical_pulse", 0.0)

func trigger_hit_flash(intensity: float = 0.6, duration: float = 0.15):
	if not mat:
		return
	if hit_tween and hit_tween.is_running():
		hit_tween.kill()
	
	mat.set_shader_parameter("hit_flash_intensity", intensity)
	hit_tween = create_tween()
	hit_tween.tween_method(
		func(val: float): mat.set_shader_parameter("hit_flash_intensity", val),
		intensity,
		0.0,
		duration
	).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

func trigger_damage_flash(intensity: float = 0.6, duration: float = 0.15):
	trigger_hit_flash(intensity, duration)

func trigger_emp_shockwave(screen_pos: Vector2, duration: float = 0.65):
	if not mat:
		return
	if shockwave_tween and shockwave_tween.is_running():
		shockwave_tween.kill()
		
	var view_size = get_viewport().get_visible_rect().size
	var uv_pos = Vector2(screen_pos.x / maxf(view_size.x, 1.0), screen_pos.y / maxf(view_size.y, 1.0))
	mat.set_shader_parameter("shockwave_center", uv_pos)
	mat.set_shader_parameter("shockwave_progress", 0.01)
	
	shockwave_tween = create_tween()
	shockwave_tween.tween_method(
		func(val: float): mat.set_shader_parameter("shockwave_progress", val),
		0.01,
		1.0,
		duration
	).set_trans(Tween.TRANS_CIRC).set_ease(Tween.EASE_OUT)
	shockwave_tween.chain().tween_callback(func():
		mat.set_shader_parameter("shockwave_progress", 0.0)
	)

# Function to control scanline intensity (for ghost sector)
func set_scanline_intensity(intensity: float):
	if mat:
		mat.set_shader_parameter("scanline_intensity", intensity)

func disable_scanlines():
	if mat:
		mat.set_shader_parameter("scanline_intensity", 0.0)

func enable_scanlines():
	if mat:
		mat.set_shader_parameter("scanline_intensity", default_scanline_intensity)

# Function to control vignette (for ghost sector)
func set_vignette_intensity(intensity: float):
	if mat:
		mat.set_shader_parameter("vignette_intensity", intensity)

func set_vignette_opacity(opacity: float):
	if mat:
		mat.set_shader_parameter("vignette_opacity", opacity)

func disable_vignette():
	if mat:
		mat.set_shader_parameter("vignette_intensity", 0.0)
		mat.set_shader_parameter("vignette_opacity", 0.0)

func enable_vignette():
	if mat:
		mat.set_shader_parameter("vignette_intensity", default_vignette_intensity)
		mat.set_shader_parameter("vignette_opacity", default_vignette_opacity)
