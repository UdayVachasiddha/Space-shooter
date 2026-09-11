extends Control

const StoryData = preload("res://Scenes/Story/story_data.gd")

var level_scene: PackedScene = preload("res://Scenes/level.tscn")
var story_level_scene: PackedScene = preload("res://Scenes/Story/story_level.tscn")

@onready var main_buttons = $MainButtons
@onready var story_modal = $StoryModal
@onready var settings_modal = $SettingsModal
@onready var highscore_modal = $HighScoreModal
@onready var howto_modal = $HowToPlayModal

@onready var volume_slider = $SettingsModal/Panel/VBoxContainer/VolumeRow/VolumeSlider
@onready var volume_label = $SettingsModal/Panel/VBoxContainer/VolumeRow/VolumeValue
@onready var fullscreen_btn = $SettingsModal/Panel/VBoxContainer/FullscreenBtn
@onready var highscore_display = $HighScoreModal/Panel/VBoxContainer/ScoreDisplay
@onready var reset_confirm_label = $HighScoreModal/Panel/VBoxContainer/ResetConfirmLabel

# Story Modal nodes
@onready var story_ch_title = $StoryModal/Panel/VBoxContainer/BriefingPanel/MarginContainer/VBoxContainer/ChTitle
@onready var story_ch_epoch = $StoryModal/Panel/VBoxContainer/BriefingPanel/MarginContainer/VBoxContainer/ChEpoch
@onready var story_ch_obj = $StoryModal/Panel/VBoxContainer/BriefingPanel/MarginContainer/VBoxContainer/ChObjective
@onready var story_ch_status = $StoryModal/Panel/VBoxContainer/BriefingPanel/MarginContainer/VBoxContainer/ChStatus
@onready var story_launch_btn = $StoryModal/Panel/VBoxContainer/ActionRow/LaunchBtn
@onready var story_reset_label = $StoryModal/Panel/VBoxContainer/ResetLabel
@onready var ch_buttons = [
	$StoryModal/Panel/VBoxContainer/ChapterList/Ch1Btn,
	$StoryModal/Panel/VBoxContainer/ChapterList/Ch2Btn,
	$StoryModal/Panel/VBoxContainer/ChapterList/Ch3Btn,
	$StoryModal/Panel/VBoxContainer/ChapterList/Ch4Btn,
	$StoryModal/Panel/VBoxContainer/ChapterList/Ch5Btn
]

# Settings Modal nodes
@onready var font_option_btn = $SettingsModal/Panel/VBoxContainer/FontRow/FontOptionBtn
@onready var font_vibe_label = $SettingsModal/Panel/VBoxContainer/FontRow/FontHeader/FontVibeLabel
@onready var font_preview_label = $SettingsModal/Panel/VBoxContainer/FontRow/FontPreviewPanel/FontPreviewLabel
@onready var theme_option_btn = $SettingsModal/Panel/VBoxContainer/ThemeRow/ThemeOptionBtn
@onready var theme_swatch = $SettingsModal/Panel/VBoxContainer/ThemeRow/ThemeSwatch

@onready var hover_sound = $HoverSound
@onready var click_sound = $ClickSound
@onready var menu_music = $MenuMusic

var selected_chapter: int = 1

var font_keys_order: Array[String] = [
	"agency", "bahnschrift", "consolas", "century_gothic", "impact",
	"inter", "trebuchet", "kenney", "garamond", "times"
]

var theme_keys_order: Array[String] = [
	"cyan", "amber", "emerald", "violet", "crimson", "titanium"
]

func _ready():
	Engine.time_scale = 1.0
	Global.load_story_progress()
	
	# Start Main Menu BGM with continuous loop fallback
	if menu_music:
		menu_music.volume_db = -12.0
		if not menu_music.finished.is_connected(menu_music.play):
			menu_music.finished.connect(menu_music.play)
		if not menu_music.playing:
			menu_music.play()
	
	# Load current settings into UI
	volume_slider.value = Global.master_volume * 100.0
	volume_label.text = str(int(volume_slider.value)) + "%"
	_update_fullscreen_button_text()
	_update_highscore_display()
	
	# Initialize typography and theme styling
	_update_button_theme_styles()
	_setup_settings_controls()
	
	Global.theme_color_changed.connect(func(_c, _id): 
		_update_button_theme_styles()
		_update_theme_swatch()
	)
	Global.font_changed.connect(func(font, font_id): _on_global_font_changed(font, font_id))
	
	# Gentle floating animation for the title ship
	if has_node("ShipPreview"):
		$ShipPreview.position.x = get_viewport_rect().size.x * 0.5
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

func _transition_to_scene(scene: PackedScene):
	if menu_music and menu_music.playing:
		var fade = create_tween()
		fade.tween_property(menu_music, "volume_db", -40.0, 0.35)
		await fade.finished
	get_tree().change_scene_to_packed(scene)

# --- Main Buttons ---
func _on_story_btn_pressed():
	play_click()
	story_reset_label.text = ""
	selected_chapter = clampi(Global.max_unlocked_chapter, 1, 5)
	_update_story_ui()
	_open_modal(story_modal)

func _on_play_btn_pressed():
	play_click()
	Global.is_story_mode = false
	_transition_to_scene(level_scene)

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

# --- Story Modal Functionality ---
func _select_chapter(idx: int):
	play_click()
	selected_chapter = idx
	_update_story_ui()

func _update_story_ui():
	var data = StoryData.CHAPTERS.get(selected_chapter, StoryData.CHAPTERS[1])
	story_ch_title.text = "CHAPTER %d: %s" % [selected_chapter, data.title]
	story_ch_epoch.text = "[ %s // %s ]" % [data.epoch, data.subtitle]
	story_ch_obj.text = "MISSION OBJECTIVE:\n• %s" % data.objective
	
	var is_unlocked = selected_chapter <= Global.max_unlocked_chapter
	if is_unlocked:
		story_launch_btn.disabled = false
		story_launch_btn.text = "⚡  LAUNCH %s" % data.epoch
		if selected_chapter < Global.max_unlocked_chapter or Global.story_completed:
			story_ch_status.text = "STATUS: REPLAY AVAILABLE (PREVIOUSLY CONVERGED)"
			story_ch_status.modulate = Color(0.3, 1.0, 0.5)
		else:
			story_ch_status.text = "STATUS: ACTIVE COMBAT VECTOR // READY FOR FLIGHT"
			story_ch_status.modulate = Color(0.2, 0.85, 1.0)
	else:
		story_launch_btn.disabled = true
		story_launch_btn.text = "🔒  EPOCH RESTRICTED"
		story_ch_status.text = "STATUS: LOCKED // ACHIEVE CONVERGENCE IN PREVIOUS EPOCH"
		story_ch_status.modulate = Color(1.0, 0.4, 0.4)
		
	# Update chapter button visuals
	for i in range(ch_buttons.size()):
		var btn = ch_buttons[i]
		var ch_num = i + 1
		var btn_unlocked = ch_num <= Global.max_unlocked_chapter
		if ch_num == selected_chapter:
			btn.text = "▶ CH %d" % ch_num
			btn.modulate = Color(0.3, 1.0, 1.0)
		elif btn_unlocked:
			btn.text = "CH %d" % ch_num
			btn.modulate = Color(1.0, 1.0, 1.0)
		else:
			btn.text = "🔒 %d" % ch_num
			btn.modulate = Color(0.5, 0.5, 0.6, 0.6)

func _on_launch_epoch_pressed():
	play_click()
	Global.is_story_mode = true
	Global.current_story_chapter = selected_chapter
	_transition_to_scene(story_level_scene)

func _on_reset_story_pressed():
	play_click()
	Global.reset_story_progress()
	selected_chapter = 1
	_update_story_ui()
	story_reset_label.text = "Story progress reset to Epoch 001."

func _on_story_back_pressed():
	_close_modal(story_modal)

func _on_ch1_pressed(): _select_chapter(1)
func _on_ch2_pressed(): _select_chapter(2)
func _on_ch3_pressed(): _select_chapter(3)
func _on_ch4_pressed(): _select_chapter(4)
func _on_ch5_pressed(): _select_chapter(5)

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

# --- Typography & Theme Settings Engine ---
func _setup_settings_controls():
	if font_option_btn:
		font_option_btn.clear()
		var selected_f_idx = 0
		for i in range(font_keys_order.size()):
			var key = font_keys_order[i]
			var info = Global.FONTS[key]
			font_option_btn.add_item("%s" % info.name, i)
			if key == Global.current_font_id:
				selected_f_idx = i
		font_option_btn.selected = selected_f_idx
		if not font_option_btn.item_selected.is_connected(_on_font_option_selected):
			font_option_btn.item_selected.connect(_on_font_option_selected)
		_update_font_preview(Global.current_font_id)

	if theme_option_btn:
		theme_option_btn.clear()
		var selected_t_idx = 0
		for i in range(theme_keys_order.size()):
			var key = theme_keys_order[i]
			var info = Global.THEME_COLORS[key]
			theme_option_btn.add_item("%s" % info.name, i)
			if key == Global.current_theme_color_id:
				selected_t_idx = i
		theme_option_btn.selected = selected_t_idx
		if not theme_option_btn.item_selected.is_connected(_on_theme_option_selected):
			theme_option_btn.item_selected.connect(_on_theme_option_selected)
		_update_theme_swatch()

func _on_font_option_selected(idx: int):
	play_click()
	if idx >= 0 and idx < font_keys_order.size():
		var key = font_keys_order[idx]
		Global.set_global_font(key)
		_update_font_preview(key)

func _update_font_preview(font_key: String):
	var info = Global.FONTS.get(font_key, Global.FONTS["agency"])
	if font_vibe_label:
		font_vibe_label.text = "[ %s ]" % info.vibe
		font_vibe_label.modulate = Global.get_current_theme_color()
	var f = Global.get_current_font()
	if f and font_preview_label:
		font_preview_label.add_theme_font_override("font", f)

func _on_global_font_changed(_font: FontFile, font_id: String):
	if font_option_btn:
		var idx = font_keys_order.find(font_id)
		if idx != -1 and font_option_btn.selected != idx:
			font_option_btn.selected = idx
	_update_font_preview(font_id)

func _on_theme_option_selected(idx: int):
	play_click()
	if idx >= 0 and idx < theme_keys_order.size():
		var key = theme_keys_order[idx]
		Global.set_theme_color(key)
		_update_theme_swatch()
		_update_button_theme_styles()

func _update_theme_swatch():
	var col = Global.get_current_theme_color()
	if theme_swatch:
		theme_swatch.color = col
	if font_vibe_label:
		font_vibe_label.modulate = col

func _update_button_theme_styles():
	var theme_color = Global.get_current_theme_color()
	
	# Normal style: clean, unified obsidian glass base
	var normal_style = StyleBoxFlat.new()
	normal_style.bg_color = Color(0.04, 0.07, 0.13, 0.88)
	normal_style.border_width_left = 1
	normal_style.border_width_top = 1
	normal_style.border_width_right = 1
	normal_style.border_width_bottom = 1
	normal_style.border_color = Color(0.18, 0.26, 0.4, 0.45)
	normal_style.corner_radius_top_left = 6
	normal_style.corner_radius_top_right = 6
	normal_style.corner_radius_bottom_right = 6
	normal_style.corner_radius_bottom_left = 6
	normal_style.content_margin_left = 20
	normal_style.content_margin_right = 20
	normal_style.content_margin_top = 10
	normal_style.content_margin_bottom = 10

	# Hover style: minimal, crisp border in active theme color
	var hover_style = StyleBoxFlat.new()
	hover_style.bg_color = Color(0.07, 0.13, 0.23, 0.95)
	hover_style.border_width_left = 1
	hover_style.border_width_top = 1
	hover_style.border_width_right = 1
	hover_style.border_width_bottom = 1
	hover_style.border_color = theme_color
	hover_style.corner_radius_top_left = 6
	hover_style.corner_radius_top_right = 6
	hover_style.corner_radius_bottom_right = 6
	hover_style.corner_radius_bottom_left = 6
	hover_style.content_margin_left = 20
	hover_style.content_margin_right = 20
	hover_style.content_margin_top = 10
	hover_style.content_margin_bottom = 10
	hover_style.shadow_color = Color(theme_color.r, theme_color.g, theme_color.b, 0.3)
	hover_style.shadow_size = 6

	# Pressed style: solid feedback
	var pressed_style = StyleBoxFlat.new()
	pressed_style.bg_color = Color(0.05, 0.09, 0.17, 0.98)
	pressed_style.border_width_left = 2
	pressed_style.border_width_top = 2
	pressed_style.border_width_right = 2
	pressed_style.border_width_bottom = 2
	pressed_style.border_color = theme_color
	pressed_style.corner_radius_top_left = 6
	pressed_style.corner_radius_top_right = 6
	pressed_style.corner_radius_bottom_right = 6
	pressed_style.corner_radius_bottom_left = 6
	pressed_style.content_margin_left = 20
	pressed_style.content_margin_right = 20
	pressed_style.content_margin_top = 10
	pressed_style.content_margin_bottom = 10

	if main_buttons:
		for btn in main_buttons.get_children():
			if btn is Button:
				btn.add_theme_stylebox_override("normal", normal_style)
				btn.add_theme_stylebox_override("hover", hover_style)
				btn.add_theme_stylebox_override("pressed", pressed_style)
				btn.add_theme_stylebox_override("focus", hover_style)
				btn.add_theme_color_override("font_color", Color(0.88, 0.94, 1.0, 0.95))
				btn.add_theme_color_override("font_hover_color", Color.WHITE)
				btn.add_theme_color_override("font_pressed_color", theme_color)
				if not btn.mouse_entered.is_connected(play_hover):
					btn.mouse_entered.connect(play_hover)
