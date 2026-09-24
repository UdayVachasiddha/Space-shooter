extends Control

signal dialogue_started
signal dialogue_finished
signal line_finished

@onready var panel = $PanelContainer
@onready var portrait_panel = $PanelContainer/MarginContainer/MainHBox/PortraitPanel
@onready var portrait_rect = $PanelContainer/MarginContainer/MainHBox/PortraitPanel/PortraitRect
@onready var speaker_name_label = $PanelContainer/MarginContainer/MainHBox/TextVBox/Header/SpeakerName
@onready var emotion_badge_label = $PanelContainer/MarginContainer/MainHBox/TextVBox/Header/EmotionBadge
@onready var speaker_tag_label = $PanelContainer/MarginContainer/MainHBox/TextVBox/Header/SpeakerTag
@onready var content_label: RichTextLabel = $PanelContainer/MarginContainer/MainHBox/TextVBox/ContentLabel
@onready var prompt_label = $PanelContainer/MarginContainer/MainHBox/TextVBox/Footer/PromptLabel
@onready var skip_all_btn: Button = $PanelContainer/MarginContainer/MainHBox/TextVBox/Footer/SkipAllBtn
@onready var beep_sound = $AudioStreamPlayer

const StoryData = preload("res://Scenes/Story/story_data.gd")
const BAHNSCHRIFT_FONT = preload("res://Graphics/Fonts/bahnschrift.ttf")

var dialogue_queue: Array = []
var current_index: int = 0
var is_active: bool = false
var is_typing: bool = false
var can_advance: bool = true
var _panel_base_pos: Vector2 = Vector2.ZERO
var _shake_tween: Tween = null
var full_raw_text: String = ""
var total_visible_chars: int = 0
var current_char_count: int = 0
var pulse_time: float = 0.0
var char_timer: float = 0.0
var char_interval: float = 0.022
var auto_dismiss_timer: float = 0.0
var auto_dismiss: bool = false
var current_base_pitch: float = 1.0
var _last_blip_time: float = 0.0
const MIN_BLIP_INTERVAL: float = 0.05

func _ready():
	add_to_group("dialogue")
	add_to_group("preserve_font")
	_apply_dialogue_fonts()
	hide()
	call_deferred("_cache_panel_pos")
	_setup_skip_all_button()

func _apply_dialogue_fonts():
	if content_label and BAHNSCHRIFT_FONT:
		content_label.add_theme_font_override("normal_font", BAHNSCHRIFT_FONT)
		content_label.add_theme_font_override("bold_font", BAHNSCHRIFT_FONT)
		content_label.add_theme_font_override("italics_font", BAHNSCHRIFT_FONT)
		content_label.add_theme_font_size_override("normal_font_size", 17)
		content_label.add_theme_font_size_override("bold_font_size", 17)
		content_label.add_theme_constant_override("line_separation", 6)
		content_label.add_theme_constant_override("outline_size", 2)
		content_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.95))
		content_label.add_theme_color_override("default_color", Color(0.97, 0.98, 1.0, 1.0))
	if speaker_name_label and BAHNSCHRIFT_FONT:
		speaker_name_label.add_theme_font_override("font", BAHNSCHRIFT_FONT)
		speaker_name_label.add_theme_font_size_override("font_size", 16)
		speaker_name_label.add_theme_constant_override("outline_size", 2)
		speaker_name_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	if speaker_tag_label and BAHNSCHRIFT_FONT:
		speaker_tag_label.add_theme_font_override("font", BAHNSCHRIFT_FONT)
		speaker_tag_label.add_theme_font_size_override("font_size", 13)
	if emotion_badge_label and BAHNSCHRIFT_FONT:
		emotion_badge_label.add_theme_font_override("font", BAHNSCHRIFT_FONT)
		emotion_badge_label.add_theme_font_size_override("font_size", 13)
	if prompt_label and BAHNSCHRIFT_FONT:
		prompt_label.add_theme_font_override("font", BAHNSCHRIFT_FONT)
		prompt_label.add_theme_font_size_override("font_size", 12)

func _setup_skip_all_button():
	if not skip_all_btn:
		return
	skip_all_btn.hide()
	if not skip_all_btn.pressed.is_connected(_on_skip_all_pressed):
		skip_all_btn.pressed.connect(_on_skip_all_pressed)
		
	var normal_style = StyleBoxFlat.new()
	normal_style.bg_color = Color(0.06, 0.08, 0.12, 0.85)
	normal_style.border_color = Color(0.9, 0.93, 1.0, 0.75)
	normal_style.set_border_width_all(2)
	normal_style.set_corner_radius_all(6)
	normal_style.content_margin_left = 12
	normal_style.content_margin_right = 12
	normal_style.content_margin_top = 4
	normal_style.content_margin_bottom = 4
	skip_all_btn.add_theme_stylebox_override("normal", normal_style)
	
	var hover_style = normal_style.duplicate()
	hover_style.bg_color = Color(0.15, 0.18, 0.25, 0.92)
	hover_style.border_color = Color(1.0, 1.0, 1.0, 1.0)
	skip_all_btn.add_theme_stylebox_override("hover", hover_style)
	
	var pressed_style = normal_style.duplicate()
	pressed_style.bg_color = Color(0.2, 0.24, 0.32, 0.95)
	pressed_style.border_color = Color(1.0, 1.0, 1.0, 1.0)
	skip_all_btn.add_theme_stylebox_override("pressed", pressed_style)

func _cache_panel_pos():
	if panel:
		_panel_base_pos = panel.position

func set_can_advance(val: bool):
	can_advance = val

func shake_panel(intensity: float = 14.0, duration: float = 0.5):
	if not panel:
		return
	if _panel_base_pos == Vector2.ZERO:
		_panel_base_pos = panel.position
	if _shake_tween and _shake_tween.is_valid():
		_shake_tween.kill()
		panel.position = _panel_base_pos
		
	_shake_tween = create_tween()
	var step_time = 0.035
	var steps = int(duration / step_time)
	for i in range(steps):
		var decay = 1.0 - (float(i) / float(steps))
		var offset = Vector2(randf_range(-intensity, intensity), randf_range(-intensity, intensity)) * decay
		_shake_tween.tween_property(panel, "position", _panel_base_pos + offset, step_time)
	_shake_tween.tween_property(panel, "position", _panel_base_pos, 0.035)

func start_dialogue(lines: Array, is_auto_dismiss: bool = false, allow_skip_all: bool = false):
	if lines.is_empty():
		return
	dialogue_queue = lines
	current_index = 0
	auto_dismiss = is_auto_dismiss
	is_active = true
	
	if skip_all_btn:
		skip_all_btn.visible = allow_skip_all
		
	show()
	modulate.a = 0.0
	var tween = create_tween()
	tween.tween_property(self, "modulate:a", 1.0, 0.2)
	dialogue_started.emit()
	display_current_line()

func display_current_line():
	if current_index >= dialogue_queue.size():
		finish_dialogue()
		return
		
	var entry = dialogue_queue[current_index]
	var speaker_key = entry.get("speaker", "ARIA")
	var speaker_info = StoryData.SPEAKERS.get(speaker_key, StoryData.SPEAKERS["ARIA"])
	var emotion = entry.get("emotion", "").to_upper()
	
	# Uniform, consistent styling for all speakers in crisp white format
	speaker_name_label.text = speaker_info.name
	speaker_name_label.modulate = Color(1.0, 1.0, 1.0, 1.0)
	
	# Role: extract text before // (clean role title, no // or suffixes)
	var raw_tag = speaker_info.get("tag", "")
	if "//" in raw_tag:
		raw_tag = raw_tag.split("//")[0].strip_edges()
	else:
		raw_tag = raw_tag.strip_edges()
	speaker_tag_label.text = raw_tag
	speaker_tag_label.modulate = Color(0.85, 0.9, 0.95, 1.0)
	
	# Set portrait texture
	if speaker_info.has("portrait") and speaker_info.portrait:
		portrait_rect.texture = speaker_info.portrait
		portrait_panel.show()
	else:
		portrait_panel.hide()
		
	# Subtle portrait entrance pop
	portrait_rect.scale = Vector2(1.08, 1.08)
	var p_tween = create_tween()
	p_tween.tween_property(portrait_rect, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_SINE)
	
	# Uniform Emotion Badge
	if emotion != "":
		emotion_badge_label.text = "[%s]" % emotion
		emotion_badge_label.modulate = Color(1.0, 0.82, 0.25)
		emotion_badge_label.show()
	else:
		emotion_badge_label.hide()
		
	# Uniform border styling (crisp white format, no random colors)
	var port_style = portrait_panel.get_theme_stylebox("panel").duplicate() as StyleBoxFlat
	if port_style:
		port_style.border_color = Color(0.9, 0.93, 1.0, 0.75)
		portrait_panel.add_theme_stylebox_override("panel", port_style)
		
	var box_style = panel.get_theme_stylebox("panel").duplicate() as StyleBoxFlat
	if box_style:
		box_style.border_color = Color(0.9, 0.93, 1.0, 0.75)
		panel.add_theme_stylebox_override("panel", box_style)
	
	# Emotion-modulated audio chatter
	var base_pitch = speaker_info.get("pitch", 1.0)
	match emotion:
		"PANICKED", "DESPERATE", "ROAR":
			base_pitch *= 1.25
			char_interval = 0.016
		"HEARTBROKEN", "GRIEF", "TENDER":
			base_pitch *= 0.88
			char_interval = 0.030
		"SHOCKED":
			base_pitch *= 1.15
			char_interval = 0.02
		_:
			char_interval = 0.022
			
	current_base_pitch = base_pitch
	if beep_sound:
		beep_sound.pitch_scale = base_pitch
	
	# Emotional screenshake
	if entry.get("shake", false):
		get_tree().call_group("camera", "add_trauma", 0.45)
		shake_panel(12.0, 0.45)
	
	full_raw_text = entry.get("text", "")
	content_label.text = full_raw_text
	content_label.visible_characters = 0
	current_char_count = 0
	char_timer = 0.0
	is_typing = true
	
	# Get total characters
	total_visible_chars = content_label.get_total_character_count()
	if total_visible_chars <= 0:
		total_visible_chars = full_raw_text.length()
	
	if auto_dismiss:
		prompt_label.text = "[INCOMING RADIO TRANSMISSION]"
	else:
		prompt_label.text = "[SPACE / CLICK] TO CONTINUE ▶"

func _process(delta):
	if not is_active:
		return
		
	pulse_time += delta * 4.0
	
	# Typewriter text reveal effect
	if is_typing:
		char_timer += delta
		while char_timer >= char_interval and current_char_count < total_visible_chars:
			char_timer -= char_interval
			current_char_count += 1
			content_label.visible_characters = current_char_count
			
			if current_char_count % 2 == 0 and beep_sound:
				var char_to_check = ""
				if current_char_count > 0 and current_char_count <= full_raw_text.length():
					char_to_check = full_raw_text[current_char_count - 1]
				if not char_to_check in [" ", "\t", "\n", ".", ",", "!", "?", "-", "—", ":", ";", "\"", "'"]:
					var now = Time.get_ticks_msec() / 1000.0
					if now - _last_blip_time >= MIN_BLIP_INTERVAL:
						_last_blip_time = now
						beep_sound.pitch_scale = current_base_pitch * randf_range(0.97, 1.03)
						beep_sound.play()
				
		if current_char_count >= total_visible_chars:
			is_typing = false
			content_label.visible_characters = -1
			line_finished.emit()
			if auto_dismiss:
				auto_dismiss_timer = maxf(float(total_visible_chars) * 0.045, 1.8)
	elif auto_dismiss:
		auto_dismiss_timer -= delta
		if auto_dismiss_timer <= 0.0:
			advance_dialogue()

func _input(event):
	if not is_active or not can_advance:
		return
	if event.is_action_pressed("ui_accept") or event.is_action_pressed("ui_select") or (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT) or (event is InputEventKey and event.pressed and event.keycode == KEY_SPACE):
		if event is InputEventMouseButton and skip_all_btn and skip_all_btn.is_visible_in_tree() and skip_all_btn.get_global_rect().has_point(event.position):
			return
		get_viewport().set_input_as_handled()
		if is_typing:
			# Fast-forward typing
			is_typing = false
			content_label.visible_characters = -1
			line_finished.emit()
			if auto_dismiss:
				auto_dismiss_timer = maxf(float(total_visible_chars) * 0.045, 1.8)
		else:
			advance_dialogue()

func advance_dialogue():
	current_index += 1
	if current_index < dialogue_queue.size():
		display_current_line()
	else:
		finish_dialogue()

func _on_skip_all_pressed():
	if not is_active:
		return
	finish_dialogue()

func finish_dialogue():
	is_active = false
	is_typing = false
	if skip_all_btn:
		skip_all_btn.hide()
	var tween = create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 0.2)
	tween.tween_callback(hide)
	dialogue_finished.emit()
