extends Control

signal dialogue_started
signal dialogue_finished
signal line_finished

@onready var panel = $PanelContainer
@onready var speaker_name_label = $PanelContainer/MarginContainer/VBoxContainer/Header/SpeakerName
@onready var speaker_tag_label = $PanelContainer/MarginContainer/VBoxContainer/Header/SpeakerTag
@onready var content_label = $PanelContainer/MarginContainer/VBoxContainer/ContentLabel
@onready var prompt_label = $PanelContainer/MarginContainer/VBoxContainer/Footer/PromptLabel
@onready var beep_sound = $AudioStreamPlayer

const StoryData = preload("res://Scenes/Story/story_data.gd")

var dialogue_queue: Array = []
var current_index: int = 0
var is_active: bool = false
var is_typing: bool = false
var full_text: String = ""
var current_char_count: int = 0
var char_timer: float = 0.0
var char_interval: float = 0.025
var auto_dismiss_timer: float = 0.0
var auto_dismiss: bool = false

func _ready():
	hide()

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
	
	speaker_name_label.text = speaker_info.name
	speaker_name_label.modulate = speaker_info.color
	speaker_tag_label.text = speaker_info.tag
	
	if beep_sound:
		beep_sound.pitch_scale = speaker_info.get("pitch", 1.0)
	
	full_text = entry.get("text", "")
	content_label.text = ""
	current_char_count = 0
	char_timer = 0.0
	is_typing = true
	
	if auto_dismiss:
		prompt_label.text = "[COMMS TRANSMISSION]"
	else:
		prompt_label.text = "[SPACE / CLICK] NEXT"

func _process(delta):
	if not is_active:
		return
		
	if is_typing:
		char_timer += delta
		if char_timer >= char_interval:
			char_timer = 0.0
			if current_char_count < full_text.length():
				current_char_count += 1
				content_label.text = full_text.substr(0, current_char_count)
				if current_char_count % 3 == 0 and beep_sound and not beep_sound.playing:
					beep_sound.play()
			else:
				is_typing = false
				line_finished.emit()
				if auto_dismiss:
					auto_dismiss_timer = 3.2
	elif auto_dismiss:
		auto_dismiss_timer -= delta
		if auto_dismiss_timer <= 0.0:
			advance_or_skip()

func advance_or_skip():
	if is_typing:
		# Complete line instantly
		content_label.text = full_text
		current_char_count = full_text.length()
		is_typing = false
		line_finished.emit()
		if auto_dismiss:
			auto_dismiss_timer = 2.5
	else:
		current_index += 1
		if current_index < dialogue_queue.size():
			display_current_line()
		else:
			finish_dialogue()

func _input(event):
	if not is_active:
		return
	if event.is_action_pressed("skip") or (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		advance_or_skip()
		get_viewport().set_input_as_handled()

func finish_dialogue():
	is_active = false
	var tween = create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 0.2)
	tween.tween_callback(func():
		hide()
		dialogue_finished.emit()
	)
