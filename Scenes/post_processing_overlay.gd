extends CanvasLayer

@onready var effect_rect = $EffectRect
var mat: ShaderMaterial = null
var is_critical_hull: bool = false
var shockwave_tween: Tween = null
var hit_tween: Tween = null

func _ready():
	if effect_rect and effect_rect.material is ShaderMaterial:
		mat = effect_rect.material
		mat.set_shader_parameter("hit_flash_intensity", 0.0)
		mat.set_shader_parameter("critical_pulse", 0.0)
		mat.set_shader_parameter("shockwave_progress", 0.0)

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
