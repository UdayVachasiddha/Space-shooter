extends Control

const StoryData = preload("res://Scenes/Story/story_data.gd")

var level_scene: PackedScene = preload("res://Scenes/level.tscn")
var story_level_scene: PackedScene = preload("res://Scenes/Story/story_level.tscn")
var hangar_scene: PackedScene = preload("res://Scenes/hangar.tscn")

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
@onready var story_ch_tag = $StoryModal/Panel/VBoxContainer/BriefingPanel/MarginContainer/VBoxContainer/DossierHeader/ChNumberBadge
@onready var story_ch_title = $StoryModal/Panel/VBoxContainer/BriefingPanel/MarginContainer/VBoxContainer/DossierHeader/ChTitle
@onready var story_ch_sector = $StoryModal/Panel/VBoxContainer/BriefingPanel/MarginContainer/VBoxContainer/TelemetryRow/SectorChip/SectorLabel
@onready var story_ch_threat = $StoryModal/Panel/VBoxContainer/BriefingPanel/MarginContainer/VBoxContainer/TelemetryRow/ThreatChip/ThreatLabel
@onready var story_ch_target = $StoryModal/Panel/VBoxContainer/BriefingPanel/MarginContainer/VBoxContainer/TelemetryRow/ScoreChip/ScoreLabel
@onready var story_ch_obj = $StoryModal/Panel/VBoxContainer/BriefingPanel/MarginContainer/VBoxContainer/DirectiveCard/Margin/DirectiveVBox/ChObjective
@onready var story_ch_intel = $StoryModal/Panel/VBoxContainer/BriefingPanel/MarginContainer/VBoxContainer/IntelCard/Margin/IntelVBox/ChIntel
@onready var story_launch_btn = $StoryModal/Panel/VBoxContainer/ActionRow/LaunchBtn
@onready var story_reset_btn = $StoryModal/Panel/VBoxContainer/ActionRow/ResetBtn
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
var star_wars_font: FontFile = null

func _ready():
	Engine.time_scale = 1.0
	Global.load_story_progress()
	_load_star_wars_font()
	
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
	
	# Connect hover sound to all buttons dynamically
	_connect_button_hover_sounds(self)
	
	# Gentle floating animation for the title ship
	if has_node("ShipPreview"):
		var equipped_tex = Global.get_equipped_ship_texture()
		if ResourceLoader.exists(equipped_tex):
			$ShipPreview.texture = load(equipped_tex)
		$ShipPreview.position.x = get_viewport_rect().size.x * 0.5
		var ship_tween = create_tween().set_loops()
		ship_tween.tween_property($ShipPreview, "position:y", $ShipPreview.position.y - 12.0, 1.8).set_trans(Tween.TRANS_SINE)
		ship_tween.tween_property($ShipPreview, "position:y", $ShipPreview.position.y + 12.0, 1.8).set_trans(Tween.TRANS_SINE)

func _connect_button_hover_sounds(node: Node):
	for child in node.get_children():
		if child is Button:
			if not child.mouse_entered.is_connected(play_hover):
				child.mouse_entered.connect(play_hover)
		_connect_button_hover_sounds(child)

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

func _process(delta):
	if reset_confirm_pending:
		reset_confirm_timer -= delta
		if reset_confirm_timer <= 0.0:
			_cancel_reset_confirmation()

# --- Main Buttons ---
func _on_story_btn_pressed():
	play_click()
	_cancel_reset_confirmation()
	story_reset_label.text = ""
	selected_chapter = clampi(Global.max_unlocked_chapter, 1, 5)
	_update_story_ui()
	_open_modal(story_modal)

func _on_play_btn_pressed():
	play_click()
	Global.is_story_mode = false
	_transition_to_scene(level_scene)

func _on_hangar_btn_pressed():
	play_click()
	_transition_to_scene(hangar_scene)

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
	_cancel_reset_confirmation()
	selected_chapter = idx
	_update_story_ui()

func _update_story_ui():
	var data = StoryData.CHAPTERS.get(selected_chapter, StoryData.CHAPTERS[1])
	story_ch_title.text = "chapter %d: %s" % [selected_chapter, data.title.to_lower()]
	story_ch_epoch.text = "[ %s // %s ]" % [data.epoch, data.subtitle]
	story_ch_obj.text = "MISSION OBJECTIVE:\n• %s" % data.objective
	
	var is_unlocked = selected_chapter <= Global.max_unlocked_chapter
	if is_unlocked:
		story_launch_btn.disabled = false
		story_launch_btn.text = "launch %s" % data.epoch.to_lower()
		if selected_chapter < Global.max_unlocked_chapter or Global.story_completed:
			story_ch_status.text = "STATUS: REPLAY AVAILABLE (PREVIOUSLY CONVERGED)"
			story_ch_status.modulate = Color(0.3, 1.0, 0.5)
		else:
			story_ch_status.text = "STATUS: ACTIVE COMBAT VECTOR // READY FOR FLIGHT"
			story_ch_status.modulate = Color(1.0, 1.0, 1.0, 0.95)
	else:
		story_launch_btn.disabled = true
		story_launch_btn.text = "epoch restricted"
		story_ch_status.text = "STATUS: LOCKED // ACHIEVE CONVERGENCE IN PREVIOUS EPOCH"
		story_ch_status.modulate = Color(1.0, 0.4, 0.4)
		
	# Update chapter button visuals (clean text, no emojis/icons)
	for i in range(ch_buttons.size()):
		var btn = ch_buttons[i]
		var ch_num = i + 1
		var btn_unlocked = ch_num <= Global.max_unlocked_chapter
		btn.text = "ch %d" % ch_num
		if ch_num == selected_chapter:
			btn.modulate = Color(1.0, 1.0, 1.0)
		elif btn_unlocked:
			btn.modulate = Color(1.0, 1.0, 1.0)
		else:
			btn.modulate = Color(0.5, 0.5, 0.6, 0.6)

func _on_launch_epoch_pressed():
	play_click()
	Global.is_story_mode = true
	Global.current_story_chapter = selected_chapter
	Global.reset_chapter_deaths(selected_chapter)
	if selected_chapter == 1:
		Global.prologue_seen = false
	_transition_to_scene(story_level_scene)

func _on_reset_story_pressed():
	play_click()
	if not reset_confirm_pending:
		reset_confirm_pending = true
		reset_confirm_timer = 3.5
		story_reset_btn.text = "CONFIRM RESET?"
		story_reset_btn.add_theme_color_override("font_color", Color(1.0, 0.25, 0.25))
		story_reset_label.text = "Click again within 3 seconds to erase story progress."
		story_reset_label.modulate = Color(1.0, 0.75, 0.2)
	else:
		reset_confirm_pending = false
		Global.reset_story_progress()
		selected_chapter = 1
		_update_story_ui()
		story_reset_btn.text = "RESET STORY"
		story_reset_btn.remove_theme_color_override("font_color")
		story_reset_label.text = "Story progress reset to Chapter 01."
		story_reset_label.modulate = Color(0.4, 0.95, 0.5)

func _cancel_reset_confirmation():
	if reset_confirm_pending:
		reset_confirm_pending = false
		if story_reset_btn:
			story_reset_btn.text = "RESET STORY"
			story_reset_btn.remove_theme_color_override("font_color")
		if story_reset_label:
			story_reset_label.text = ""

func _on_story_back_pressed():
	_cancel_reset_confirmation()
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
		fullscreen_btn.text = "mode: fullscreen"
	else:
		fullscreen_btn.text = "mode: windowed"

# --- High Score Functionality ---
func _update_highscore_display():
	highscore_display.text = str(Global.best_score)

func _on_reset_score_btn_pressed():
	play_click()
	Global.reset_highscore()
	_update_highscore_display()
	reset_confirm_label.text = "Score reset successfully!"

# --- Dynamic Star Wars Font Loader ---
func _load_star_wars_font():
	var font_path = "res://Graphics/Bonus/Starjedi.ttf"
	if FileAccess.file_exists(font_path):
		var bytes = FileAccess.get_file_as_bytes(font_path)
		if bytes != null and bytes.size() > 0:
			star_wars_font = FontFile.new()
			star_wars_font.data = bytes
			_apply_star_wars_font()

func _apply_star_wars_font():
	if not star_wars_font:
		return
		
	# Header title & subtitle
	if has_node("HeaderContainer/TitleLabel"):
		$HeaderContainer/TitleLabel.add_theme_font_override("font", star_wars_font)
	if has_node("HeaderContainer/SubtitleLabel"):
		$HeaderContainer/SubtitleLabel.add_theme_font_override("font", star_wars_font)
		
	# Main Buttons
	if has_node("MainButtons"):
		for btn in $MainButtons.get_children():
			if btn is Button:
				btn.add_theme_font_override("font", star_wars_font)
				
	# Modal Titles
	var modal_titles = [
		"StoryModal/Panel/VBoxContainer/Title",
		"SettingsModal/Panel/VBoxContainer/Title",
		"HighScoreModal/Panel/VBoxContainer/Title",
		"HowToPlayModal/Panel/VBoxContainer/Title",
		"StoryModal/Panel/VBoxContainer/BriefingPanel/MarginContainer/VBoxContainer/ChTitle",
		"HowToPlayModal/Panel/VBoxContainer/Sec1",
		"HowToPlayModal/Panel/VBoxContainer/Sec2",
		"HowToPlayModal/Panel/VBoxContainer/Sec3",
		"SettingsModal/Panel/VBoxContainer/VolumeRow/Label",
		"SettingsModal/Panel/VBoxContainer/VolumeRow/VolumeValue",
		"HighScoreModal/Panel/VBoxContainer/ScoreDisplay"
	]
	for path in modal_titles:
		var node = get_node_or_null(path)
		if node and node is Label:
			node.add_theme_font_override("font", star_wars_font)
			
	# Modal Action & Navigation Buttons
	var modal_btns = [
		"StoryModal/Panel/VBoxContainer/ActionRow/LaunchBtn",
		"StoryModal/Panel/VBoxContainer/ActionRow/ResetBtn",
		"StoryModal/Panel/VBoxContainer/ActionRow/StoryBackBtn",
		"SettingsModal/Panel/VBoxContainer/FullscreenBtn",
		"SettingsModal/Panel/VBoxContainer/SettingsBackBtn",
		"HighScoreModal/Panel/VBoxContainer/ResetScoreBtn",
		"HighScoreModal/Panel/VBoxContainer/HighScoreBackBtn",
		"HowToPlayModal/Panel/VBoxContainer/HowToPlayBackBtn"
	]
	for path in modal_btns:
		var btn = get_node_or_null(path)
		if btn and btn is Button:
			btn.add_theme_font_override("font", star_wars_font)
			
	for btn in ch_buttons:
		if btn and btn is Button:
			btn.add_theme_font_override("font", star_wars_font)
