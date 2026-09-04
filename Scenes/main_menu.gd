extends Control

var level_scene: PackedScene = preload("res://Scenes/level.tscn")

@onready var main_buttons = $MainButtons
@onready var settings_modal = $SettingsModal
@onready var highscore_modal = $HighScoreModal
@onready var howto_modal = $HowToPlayModal

@onready var volume_slider = $SettingsModal/Panel/VBoxContainer/VolumeRow/VolumeSlider
@onready var volume_label = $SettingsModal/Panel/VBoxContainer/VolumeRow/VolumeValue
@onready var fullscreen_btn = $SettingsModal/Panel/VBoxContainer/FullscreenBtn
@onready var highscore_display = $HighScoreModal/Panel/VBoxContainer/ScoreDisplay
@onready var reset_confirm_label = $HighScoreModal/Panel/VBoxContainer/ResetConfirmLabel

@onready var hover_sound = $HoverSound
@onready var click_sound = $ClickSound

func _ready():
	Engine.time_scale = 1.0
	
	# Load current settings into UI
	volume_slider.value = Global.master_volume * 100.0
	volume_label.text = str(int(volume_slider.value)) + "%"
	_update_fullscreen_button_text()
	
	_update_highscore_display()
	
	# Gentle floating animation for the title ship
	if has_node("ShipPreview"):
		var ship_tween = create_tween().set_loops()
		ship_tween.tween_property($ShipPreview, "position:y", $ShipPreview.position.y - 12.0, 1.8).set_trans(Tween.TRANS_SINE)
		ship_tween.tween_property($ShipPreview, "position:y", $ShipPreview.position.y + 12.0, 1.8).set_trans(Tween.TRANS_SINE)

func play_hover():
	if hover_sound:
		hover_sound.pitch_scale = randf_range(0.95, 1.05)
		hover_sound.play()

func play_click():
	if click_sound:
		click_sound.pitch_scale = randf_range(0.95, 1.05)
		click_sound.play()

# --- Main Buttons ---
func _on_play_btn_pressed():
	play_click()
	get_tree().change_scene_to_packed(level_scene)

func _on_settings_btn_pressed():
	play_click()
	_open_modal(settings_modal)

func _on_highscore_btn_pressed():
	play_click()
	_update_highscore_display()
	reset_confirm_label.text = ""
	_open_modal(highscore_modal)

func _on_howtoplay_btn_pressed():
	play_click()
	_open_modal(howto_modal)

func _on_quit_btn_pressed():
	play_click()
	get_tree().quit()

# --- Modal Management ---
func _open_modal(modal: Control):
	modal.show()
	modal.modulate.a = 0.0
	modal.scale = Vector2(0.92, 0.92)
	var tween = create_tween().set_parallel(true)
	tween.tween_property(modal, "modulate:a", 1.0, 0.2)
	tween.tween_property(modal, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _close_modal(modal: Control):
	play_click()
	var tween = create_tween().set_parallel(true)
	tween.tween_property(modal, "modulate:a", 0.0, 0.15)
	tween.tween_property(modal, "scale", Vector2(0.95, 0.95), 0.15)
	tween.chain().tween_callback(modal.hide)

func _on_settings_back_pressed():
	_close_modal(settings_modal)

func _on_highscore_back_pressed():
	_close_modal(highscore_modal)

func _on_howtoplay_back_pressed():
	_close_modal(howto_modal)

# --- Settings Functionality ---
func _on_volume_slider_value_changed(value: float):
	volume_label.text = str(int(value)) + "%"
	Global.save_settings(value / 100.0, Global.is_fullscreen)

func _on_fullscreen_btn_pressed():
	play_click()
	var new_fullscreen = not Global.is_fullscreen
	Global.save_settings(Global.master_volume, new_fullscreen)
	_update_fullscreen_button_text()

func _update_fullscreen_button_text():
	if Global.is_fullscreen:
		fullscreen_btn.text = "MODE: FULLSCREEN"
	else:
		fullscreen_btn.text = "MODE: WINDOWED"

# --- High Score Functionality ---
func _update_highscore_display():
	highscore_display.text = str(Global.best_score)

func _on_reset_score_btn_pressed():
	play_click()
	Global.reset_highscore()
	_update_highscore_display()
	reset_confirm_label.text = "Score reset successfully!"
