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
@onready var live_dot = $PanelContainer/MarginContainer/MainHBox/TextVBox/ChannelBar/LiveDot
@onready var channel_label = $PanelContainer/MarginContainer/MainHBox/TextVBox/ChannelBar/ChannelLabel
@onready var beep_sound = $AudioStreamPlayer

const StoryData = preload("res://Scenes/Story/story_data.gd")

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

const EMOTION_COLORS = {
	"PANICKED": Color(1.0, 0.45, 0.15),
	"DESPERATE": Color(1.0, 0.35, 0.2),
	"SHOCKED": Color(1.0, 0.85, 0.2),
	"HEARTBROKEN": Color(0.75, 0.55, 1.0),
	"GRIEF": Color(0.7, 0.5, 0.95),
	"RESOLUTE": Color(0.2, 1.0, 0.6),
	"DETERMINED": Color(0.2, 0.9, 0.7),
	"ROAR": Color(1.0, 0.25, 0.25),
	"CALCULATING": Color(0.3, 0.85, 1.0),
	"TENDER": Color(0.4, 0.8, 1.0),
	"FLATLINE": Color(0.6, 0.7, 0.8)
}

func _ready():
	hide()
	call_deferred("_cache_panel_pos")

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

func start_dialogue(lines: Array, is_auto_dismiss: bool = false):
	if lines.is_empty():
		return
	dialogue_queue = lines
	current_index = 0
	auto_dismiss = is_auto_dismiss
	is_active = true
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
	
	speaker_name_label.text = speaker_info.name
	speaker_name_label.modulate = speaker_info.color
	speaker_tag_label.text = speaker_info.tag
	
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
	
	# Apply emotion badge & theme`
	var emotion_color = speaker_info.color
	if StoryData and "EMOTIONS" in StoryData and StoryData.EMOTIONS.has(emotion):
		emotion_color = StoryData.EMOTIONS[emotion]
	else:
		emotion_color = EMOTION_COLORS.get(emotion, speaker_info.color)
	if emotion != "":
		emotion_badge_label.text = "[%s]" % emotion
		emotion_badge_label.modulate = emotion_color
		emotion_badge_label.show()
	else:
		emotion_badge_label.hide()
		
	# Dynamic portrait border glow
	var port_style = portrait_panel.get_theme_stylebox("panel").duplicate() as StyleBoxFlat
	if port_style:
		port_style.border_color = emotion_color
		portrait_panel.add_theme_stylebox_override("panel", port_style)
		
	# Dynamic panel border tint based on emotional tone
	var box_style = panel.get_theme_stylebox("panel").duplicate() as StyleBoxFlat
	if box_style:
		box_style.border_color = Color(emotion_color.r, emotion_color.g, emotion_color.b, 0.8)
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
	
	# Get total characters (excluding BBCode)
	total_visible_chars = content_label.get_total_character_count()
	if total_visible_chars <= 0:
		total_visible_chars = full_raw_text.length()
	
	if auto_dismiss:
		prompt_label.text = "[INCOMING RADIO TRANSMISSION]"
	else:
		prompt_label.text = "[SPACE / CLICK] ADVANCE ▶"

func _process(delta):
	if not is_active:
		return
		
	pulse_time += delta
	if live_dot:
		var blink = (sin(pulse_time * 7.0) + 1.0) * 0.5
		live_dot.modulate = Color(0.2, 1.0, 0.5, 0.4 + blink * 0.6)
		
	if not is_typing:
		var breath = (sin(pulse_time * 4.5) + 1.0) * 0.5
		prompt_label.modulate.a = 0.55 + breath * 0.45
	else:
		prompt_label.modulate.a = 0.85
		
	if is_typing:
		char_timer += delta
		if char_timer >= char_interval:
			char_timer = 0.0
			if current_char_count < total_visible_chars:
				current_char_count += 1
				content_label.visible_characters = current_char_count
				if current_char_count % 3 == 0 and beep_sound and not beep_sound.playing:
					beep_sound.play()
			else:
				is_typing = false
				line_finished.emit()
				if auto_dismiss:
					auto_dismiss_timer = 3.0
	elif auto_dismiss:
		auto_dismiss_timer -= delta
		if auto_dismiss_timer <= 0.0:
			advance_or_skip()

func advance_or_skip():
	if is_typing:
		# Complete line instantly
		content_label.visible_characters = -1
		current_char_count = total_visible_chars
		is_typing = false
		line_finished.emit()
		if auto_dismiss:
			auto_dismiss_timer = 2.0
	elif can_advance:
		current_index += 1
		if current_index < dialogue_queue.size():
			display_current_line()
		else:
			finish_dialogue()

func _unhandled_input(event):
	if not is_active:
		return
	if Global.is_debug_overlay_hovered:
		return
	if event.is_action_pressed("skip") or (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		advance_or_skip()
		get_viewport().set_input_as_handled()

func finish_dialogue():
	is_active = false
	can_advance = true
	var tween = create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 0.2)
	tween.tween_callback(func():
		hide()
		dialogue_finished.emit()
	)
