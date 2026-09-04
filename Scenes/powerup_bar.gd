extends PanelContainer

var powerup_id: String = ""
var total_duration: float = 5.0
var time_left: float = 5.0
var is_timed: bool = true
var is_warning: bool = false
var is_dying: bool = false

@onready var icon_rect: TextureRect = $HBoxContainer/Icon
@onready var title_label: Label = $HBoxContainer/VBoxContainer/Header/TitleLabel
@onready var timer_label: Label = $HBoxContainer/VBoxContainer/Header/TimerLabel
@onready var progress_bar: ProgressBar = $HBoxContainer/VBoxContainer/ProgressBar

var bar_color: Color = Color(1.0, 0.85, 0.2)

func setup(id: String, title: String, icon_tex: Texture2D, color: Color, duration: float, timed: bool = true):
	powerup_id = id
	total_duration = duration
	time_left = duration
	is_timed = timed
	bar_color = color
	
	icon_rect.texture = icon_tex
	title_label.text = title
	title_label.modulate = color
	
	# Set progress bar custom style
	var fill_style = StyleBoxFlat.new()
	fill_style.bg_color = color
	fill_style.corner_radius_top_left = 4
	fill_style.corner_radius_top_right = 4
	fill_style.corner_radius_bottom_right = 4
	fill_style.corner_radius_bottom_left = 4
	progress_bar.add_theme_stylebox_override("fill", fill_style)
	
	if not is_timed:
		progress_bar.value = 100
		timer_label.text = "ACTIVE"
		timer_label.modulate = color
	else:
		progress_bar.value = 100
		timer_label.text = "%.1fs" % time_left
	
	# Smooth entrance pop
	scale = Vector2(0.85, 0.85)
	modulate.a = 0.0
	var pop_tween = create_tween().set_parallel(true)
	pop_tween.tween_property(self, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	pop_tween.tween_property(self, "modulate:a", 1.0, 0.2)

func refresh(new_duration: float):
	total_duration = new_duration
	time_left = new_duration
	is_warning = false
	modulate = Color.WHITE
	
	# Energy bounce on refresh
	var pulse = create_tween()
	pulse.tween_property(self, "scale", Vector2(1.15, 1.15), 0.08).set_trans(Tween.TRANS_SINE)
	pulse.tween_property(self, "scale", Vector2.ONE, 0.12).set_trans(Tween.TRANS_BOUNCE)

func _process(delta):
	if is_dying:
		return
		
	if is_timed:
		time_left -= delta
		if time_left < 0.0:
			time_left = 0.0
			
		progress_bar.value = (time_left / total_duration) * 100.0
		timer_label.text = "%.1fs" % time_left
		
		# Subway Surfers style warning pulse when under 1.5s
		if time_left <= 1.5 and not is_warning:
			is_warning = true
			start_warning_pulse()
			
		if time_left <= 0.0:
			finish()

func start_warning_pulse():
	var warn_tween = create_tween().set_loops()
	warn_tween.tween_property(self, "modulate", Color(1.0, 0.3, 0.3, 0.9), 0.12)
	warn_tween.tween_property(self, "modulate", Color(1.0, 1.0, 1.0, 1.0), 0.12)

func finish():
	if is_dying:
		return
	is_dying = true
	var exit_tween = create_tween().set_parallel(true)
	exit_tween.tween_property(self, "scale:x", 0.1, 0.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	exit_tween.tween_property(self, "modulate:a", 0.0, 0.2)
	exit_tween.chain().tween_callback(queue_free)
