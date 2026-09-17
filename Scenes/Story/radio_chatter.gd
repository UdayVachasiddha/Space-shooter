extends Control

@onready var panel = $Panel
@onready var portrait_rect = $Panel/HBox/Portrait
@onready var callsign_label = $Panel/HBox/Callsign
@onready var radio_message_label = $Panel/HBox/RadioMessage
@onready var audio_player = $AudioStreamPlayer

const StoryData = preload("res://Scenes/Story/story_data.gd")

var display_tween: Tween = null
var hide_timer: float = 0.0
var is_visible_active: bool = false

func _ready():
	add_to_group("dialogue")
	add_to_group("preserve_font")
	modulate.a = 0.0
	hide()

func broadcast(speaker_key: String, message: String, duration: float = 3.2):
	var speaker_info = StoryData.SPEAKERS.get(speaker_key, StoryData.SPEAKERS["ARIA"])
	
	callsign_label.text = speaker_info.name + ":"
	callsign_label.modulate = speaker_info.color
	radio_message_label.text = message
	
	if speaker_info.has("portrait") and speaker_info.portrait:
		portrait_rect.texture = speaker_info.portrait
		portrait_rect.show()
	else:
		portrait_rect.hide()
		
	# Dynamic border tinting matching speaker
	var p_style = panel.get_theme_stylebox("panel").duplicate() as StyleBoxFlat
	if p_style:
		p_style.border_color = speaker_info.color
		panel.add_theme_stylebox_override("panel", p_style)
	
	if audio_player:
		audio_player.pitch_scale = speaker_info.get("pitch", 1.0) * 1.2
		audio_player.play()
	
	show()
	if display_tween and display_tween.is_valid():
		display_tween.kill()
		
	display_tween = create_tween()
	display_tween.tween_property(self, "modulate:a", 1.0, 0.15)
	
	hide_timer = duration
	is_visible_active = true

func _process(delta):
	if is_visible_active:
		hide_timer -= delta
		if hide_timer <= 0.0:
			is_visible_active = false
			if display_tween and display_tween.is_valid():
				display_tween.kill()
			display_tween = create_tween()
			display_tween.tween_property(self, "modulate:a", 0.0, 0.25)
			display_tween.tween_callback(hide)
