extends Control

const StoryData = preload("res://Scenes/Story/story_data.gd")
const RunnerMapData = preload("res://Scenes/Endless/runner_map_data.gd")
const UI_FONT = preload("res://Graphics/Fonts/kenney_future.ttf")

var level_scene: PackedScene = preload("res://Scenes/level.tscn")
var runner_level_scene: PackedScene = preload("res://Scenes/Endless/runner_level.tscn")
var story_level_scene: PackedScene = preload("res://Scenes/Story/story_level.tscn")
var prologue_cutscene_scene: PackedScene = preload("res://Scenes/Story/prologue_cutscene.tscn")
var hangar_scene: PackedScene = preload("res://Scenes/hangar.tscn")
var multiplayer_menu_scene: PackedScene = preload("res://Scenes/Multiplayer/multiplayer_menu.tscn")
var practice_scene: PackedScene = preload("res://Scenes/practice_mode.tscn")

@onready var bottom_bar = get_node_or_null("BottomBar")
@onready var store_btn = get_node_or_null("BottomBar/StoreBtn")
@onready var mode_btn = get_node_or_null("BottomBar/ModeBtn")
@onready var play_btn = get_node_or_null("BottomBar/PlayBtn")
@onready var practice_btn = get_node_or_null("BottomBar/PracticeBtn")
@onready var settings_btn = get_node_or_null("SettingsBtn")
var current_mode: String = "chaos"

# Mode Selection Popup Nodes
@onready var mode_dismiss_overlay = get_node_or_null("ModeDismissOverlay")
@onready var mode_popup = get_node_or_null("ModeSelectionPopup")
@onready var story_card = get_node_or_null("ModeSelectionPopup/HBox/StoryCard")
@onready var chaos_card = get_node_or_null("ModeSelectionPopup/HBox/ChaosCard")
@onready var endless_card = get_node_or_null("ModeSelectionPopup/HBox/ChaosCard") # backward-compat fallback
@onready var runner_card = get_node_or_null("ModeSelectionPopup/HBox/RunnerCard")
@onready var mp_card = get_node_or_null("ModeSelectionPopup/HBox/MultiplayerCard")
@onready var practice_card = get_node_or_null("ModeSelectionPopup/HBox/PracticeCard")

@onready var story_card_btn = get_node_or_null("ModeSelectionPopup/HBox/StoryCard/VBox/Btn")
@onready var chaos_card_btn = get_node_or_null("ModeSelectionPopup/HBox/ChaosCard/VBox/Btn")
@onready var endless_card_btn = chaos_card_btn
@onready var runner_card_btn = get_node_or_null("ModeSelectionPopup/HBox/RunnerCard/VBox/Btn")
@onready var mp_card_btn = get_node_or_null("ModeSelectionPopup/HBox/MultiplayerCard/VBox/Btn")
@onready var practice_card_btn = get_node_or_null("ModeSelectionPopup/HBox/PracticeCard/VBox/Btn")

# Runner Modal nodes
@onready var runner_modal = get_node_or_null("RunnerMapSelectModal")
@onready var runner_map_name = get_node_or_null("RunnerMapSelectModal/Panel/VBoxContainer/MapDetailsPanel/DetailsVBox/MapHeaderHBox/SelectedMapName")
@onready var runner_map_badge = get_node_or_null("RunnerMapSelectModal/Panel/VBoxContainer/MapDetailsPanel/DetailsVBox/MapHeaderHBox/ModifierBadge")
@onready var runner_map_desc = get_node_or_null("RunnerMapSelectModal/Panel/VBoxContainer/MapDetailsPanel/DetailsVBox/MapDesc")
@onready var runner_speed_label = get_node_or_null("RunnerMapSelectModal/Panel/VBoxContainer/MapDetailsPanel/DetailsVBox/TelemetryHBox/SpeedLabel")
@onready var runner_persp_label = get_node_or_null("RunnerMapSelectModal/Panel/VBoxContainer/MapDetailsPanel/DetailsVBox/TelemetryHBox/PerspectiveLabel")
@onready var runner_score_label = get_node_or_null("RunnerMapSelectModal/Panel/VBoxContainer/MapDetailsPanel/DetailsVBox/TelemetryHBox/HighScoreLabel")
@onready var runner_launch_btn = get_node_or_null("RunnerMapSelectModal/Panel/VBoxContainer/ActionRow/RunnerLaunchBtn")
@onready var runner_back_btn = get_node_or_null("RunnerMapSelectModal/Panel/VBoxContainer/ActionRow/RunnerBackBtn")
@onready var runner_map_buttons = [
	get_node_or_null("RunnerMapSelectModal/Panel/VBoxContainer/ScrollContainer/MapCardsHBox/Map1Btn"),
	get_node_or_null("RunnerMapSelectModal/Panel/VBoxContainer/ScrollContainer/MapCardsHBox/Map2Btn"),
	get_node_or_null("RunnerMapSelectModal/Panel/VBoxContainer/ScrollContainer/MapCardsHBox/Map3Btn"),
	get_node_or_null("RunnerMapSelectModal/Panel/VBoxContainer/ScrollContainer/MapCardsHBox/Map4Btn"),
	get_node_or_null("RunnerMapSelectModal/Panel/VBoxContainer/ScrollContainer/MapCardsHBox/Map5Btn"),
	get_node_or_null("RunnerMapSelectModal/Panel/VBoxContainer/ScrollContainer/MapCardsHBox/Map6Btn"),
	get_node_or_null("RunnerMapSelectModal/Panel/VBoxContainer/ScrollContainer/MapCardsHBox/Map7Btn"),
	get_node_or_null("RunnerMapSelectModal/Panel/VBoxContainer/ScrollContainer/MapCardsHBox/Map8Btn"),
	get_node_or_null("RunnerMapSelectModal/Panel/VBoxContainer/ScrollContainer/MapCardsHBox/Map9Btn")
]
var selected_runner_map: int = 1

@onready var story_modal = $StoryModal
@onready var settings_modal = $SettingsModal
@onready var howto_modal = $HowToPlayModal

@onready var volume_slider = $SettingsModal/Panel/VBoxContainer/VolumeRow/VolumeSlider
@onready var volume_label = $SettingsModal/Panel/VBoxContainer/VolumeRow/VolumeValue
@onready var mode_option_btn = $SettingsModal/Panel/VBoxContainer/ModeRow/ModeOptionBtn
@onready var settings_help_btn = $SettingsModal/Panel/VBoxContainer/SettingsHelpBtn
@onready var settings_quit_btn = $SettingsModal/Panel/VBoxContainer/SettingsQuitBtn
@onready var settings_back_btn = $SettingsModal/Panel/VBoxContainer/HeaderRow/SettingsBackBtn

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



@onready var hover_sound = $HoverSound
@onready var click_sound = $ClickSound
@onready var menu_music = $MenuMusic

var selected_chapter: int = 1
var opened_from_settings: bool = false
var reset_confirm_pending: bool = false
var reset_confirm_timer: float = 0.0



func _ready():
	
	for i in range(5, 9):
		var btn = runner_map_buttons[i]
		if btn != null:
			btn.visible = false
	Engine.time_scale = 1.0
	Global.load_story_progress()
	
	Global.set_current_sector("debris")
	if PhantomThemeManager.is_phantom_active:
		PhantomThemeManager.deactivate_phantom_mode(true)
	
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
	
	# Initialize persistent game mode from Global
	current_mode = Global.last_selected_mode
	if current_mode == "endless":
		current_mode = "chaos"
	Global.is_story_mode = (current_mode == "story")
	Global.is_runner_mode = (current_mode == "runner")
	_update_mode_button_text()
	_highlight_selected_mode_card()
	
	if mode_dismiss_overlay:
		mode_dismiss_overlay.pressed.connect(_close_mode_popup)
	if story_card_btn:
		story_card_btn.pressed.connect(func(): _select_game_mode("story"))
	if chaos_card_btn:
		chaos_card_btn.pressed.connect(func(): _select_game_mode("chaos"))
	elif endless_card_btn:
		endless_card_btn.pressed.connect(func(): _select_game_mode("chaos"))
	if runner_card_btn:
		runner_card_btn.pressed.connect(func(): _select_game_mode("runner"))
	if mp_card_btn:
		mp_card_btn.pressed.connect(func(): _select_game_mode("multiplayer"))
	if practice_card_btn:
		practice_card_btn.pressed.connect(func(): _select_game_mode("practice"))
	
	_setup_mode_card_events(story_card, "story")
	_setup_mode_card_events(chaos_card if chaos_card else endless_card, "chaos")
	_setup_mode_card_events(runner_card, "runner")
	_setup_mode_card_events(mp_card, "multiplayer")
	_setup_mode_card_events(practice_card, "practice")
	
	# Runner Modal events
	if runner_launch_btn:
		runner_launch_btn.pressed.connect(_on_runner_launch_pressed)
	if runner_back_btn:
		runner_back_btn.pressed.connect(_on_runner_back_pressed)
	if runner_map_buttons:
		for i in range(runner_map_buttons.size()):
			var btn = runner_map_buttons[i]
			if btn:
				var m_idx = i + 1
				btn.pressed.connect(func(): _select_runner_map(m_idx))
	
	if mode_option_btn:
		mode_option_btn.clear()
		mode_option_btn.add_item("Fullscreen", 0)
		mode_option_btn.add_item("Windowed", 1)
		mode_option_btn.selected = 0 if Global.is_fullscreen else 1
		if not mode_option_btn.item_selected.is_connected(_on_mode_option_selected):
			mode_option_btn.item_selected.connect(_on_mode_option_selected)
	
	# Initialize button styling
	_update_button_theme_styles()
	if practice_btn and not practice_btn.pressed.is_connected(_on_practice_btn_pressed):
		practice_btn.pressed.connect(_on_practice_btn_pressed)
	if mode_option_btn:
		var popup = mode_option_btn.get_popup()
		if popup:
			var empty_img = Image.create_empty(1, 1, false, Image.FORMAT_RGBA8)
			var empty_tex = ImageTexture.create_from_image(empty_img)
			popup.add_theme_icon_override("radio_checked", empty_tex)
			popup.add_theme_icon_override("radio_unchecked", empty_tex)
			popup.add_theme_icon_override("radio_checked_disabled", empty_tex)
			popup.add_theme_icon_override("radio_unchecked_disabled", empty_tex)
			popup.add_theme_icon_override("checked", empty_tex)
			popup.add_theme_icon_override("unchecked", empty_tex)

			var popup_panel = StyleBoxFlat.new()
			popup_panel.bg_color = Color(0.04, 0.07, 0.13, 0.96)
			popup_panel.border_width_left = 1
			popup_panel.border_width_top = 1
			popup_panel.border_width_right = 1
			popup_panel.border_width_bottom = 1
			popup_panel.border_color = Color(0.3, 0.85, 1.0, 0.75)
			popup_panel.corner_radius_top_left = 6
			popup_panel.corner_radius_top_right = 6
			popup_panel.corner_radius_bottom_right = 6
			popup_panel.corner_radius_bottom_left = 6
			popup_panel.content_margin_left = 16
			popup_panel.content_margin_right = 16
			popup_panel.content_margin_top = 8
			popup_panel.content_margin_bottom = 8

			var popup_hover = StyleBoxFlat.new()
			popup_hover.bg_color = Color(0.12, 0.2, 0.35, 0.95)
			popup_hover.corner_radius_top_left = 4
			popup_hover.corner_radius_top_right = 4
			popup_hover.corner_radius_bottom_right = 4
			popup_hover.corner_radius_bottom_left = 4

			popup.add_theme_stylebox_override("panel", popup_panel)
			popup.add_theme_stylebox_override("hover", popup_hover)
			popup.add_theme_color_override("font_color", Color(0.9, 0.95, 1.0))
			popup.add_theme_color_override("font_hover_color", Color(1.0, 1.0, 1.0))
			if UI_FONT:
				popup.add_theme_font_override("font", UI_FONT)
	
	# Setup gear button hover rotation (spin in place around center pivot)
	if settings_btn:
		settings_btn.pivot_offset = Vector2(26, 26)
		settings_btn.mouse_entered.connect(func():
			play_hover()
			var tw = create_tween()
			tw.tween_property(settings_btn, "rotation_degrees", settings_btn.rotation_degrees + 60.0, 0.28).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		)
		
	# Gentle floating animation for the title ship (centered preview matching mockup)
	if has_node("ShipPreview"):
		var equipped_tex = Global.get_equipped_ship_texture()
		if ResourceLoader.exists(equipped_tex):
			$ShipPreview.texture = load(equipped_tex)
		$ShipPreview.position.x = get_viewport_rect().size.x * 0.5
		$ShipPreview.position.y = 382.0
		var ship_tween = create_tween().set_loops()
		ship_tween.tween_property($ShipPreview, "position:y", 372.0, 1.8).set_trans(Tween.TRANS_SINE)
		ship_tween.tween_property($ShipPreview, "position:y", 392.0, 1.8).set_trans(Tween.TRANS_SINE)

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
func _on_mode_btn_pressed():
	play_click()
	if mode_popup:
		if mode_popup.visible:
			_close_mode_popup()
		else:
			_open_mode_popup()
	else:
		if current_mode == "chaos" or current_mode == "endless":
			current_mode = "runner"
			if mode_btn:
				mode_btn.text = "ENDLESS RUNNER"
		elif current_mode == "runner":
			current_mode = "story"
			if mode_btn:
				mode_btn.text = "STORY MODE"
		elif current_mode == "story":
			current_mode = "practice"
			if mode_btn:
				mode_btn.text = "PRACTICE MODE"
		else:
			current_mode = "chaos"
			if mode_btn:
				mode_btn.text = "CHAOS MODE"

func _setup_mode_card_events(card: Control, mode_id: String):
	if not card:
		return
	card.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			_select_game_mode(mode_id)
	)

func _open_mode_popup():
	if not mode_popup:
		return
	_highlight_selected_mode_card()
	if mode_dismiss_overlay:
		mode_dismiss_overlay.visible = true
	mode_popup.visible = true
	mode_popup.modulate.a = 0.0
	mode_popup.scale = Vector2(0.96, 0.96)
	mode_popup.pivot_offset = Vector2(mode_popup.size.x * 0.35, mode_popup.size.y)
	var tw = create_tween()
	tw.parallel().tween_property(mode_popup, "modulate:a", 1.0, 0.16).set_trans(Tween.TRANS_QUAD)
	tw.parallel().tween_property(mode_popup, "scale", Vector2.ONE, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _close_mode_popup():
	if not mode_popup or not mode_popup.visible:
		return
	if mode_dismiss_overlay:
		mode_dismiss_overlay.visible = false
	var tw = create_tween()
	tw.parallel().tween_property(mode_popup, "modulate:a", 0.0, 0.12)
	tw.parallel().tween_property(mode_popup, "scale", Vector2(0.96, 0.96), 0.12)
	await tw.finished
	if mode_popup:
		mode_popup.visible = false

func _select_game_mode(mode_id: String):
	play_click()
	if mode_id == "endless":
		mode_id = "chaos"
	current_mode = mode_id
	Global.set_last_selected_mode(mode_id)
	Global.is_story_mode = (mode_id == "story")
	Global.is_runner_mode = (mode_id == "runner")
	_update_mode_button_text()
	_highlight_selected_mode_card()
	_close_mode_popup()

func _update_mode_button_text():
	if not mode_btn:
		return
	match current_mode:
		"story":
			mode_btn.text = "STORY MODE"
			if store_btn:
				store_btn.visible = false
			if has_node("ShipPreview"):
				$ShipPreview.texture = load("res://Graphics/PNG/playerShip1_red.png")
		"runner":
			mode_btn.text = "ENDLESS RUNNER"
			if store_btn:
				store_btn.visible = true
			_refresh_ship_preview()
		"multiplayer":
			mode_btn.text = "MULTIPLAYER SQUAD"
			if store_btn:
				store_btn.visible = true
			_refresh_ship_preview()
		"practice":
			mode_btn.text = "PRACTICE MODE"
			if store_btn:
				store_btn.visible = true
			_refresh_ship_preview()
		_:
			mode_btn.text = "CHAOS MODE"
			if store_btn:
				store_btn.visible = true
			_refresh_ship_preview()

func _refresh_ship_preview():
	if has_node("ShipPreview"):
		var equipped_tex = Global.get_equipped_ship_texture()
		if ResourceLoader.exists(equipped_tex):
			$ShipPreview.texture = load(equipped_tex)

func _highlight_selected_mode_card():
	var cards = {
		"story": story_card,
		"chaos": chaos_card if chaos_card else endless_card,
		"endless": chaos_card if chaos_card else endless_card,
		"runner": runner_card,
		"multiplayer": mp_card,
		"practice": practice_card
	}
	for m in cards.keys():
		var card: PanelContainer = cards[m]
		if not card:
			continue
		var sb = StyleBoxFlat.new()
		sb.set_corner_radius_all(8)
		sb.content_margin_left = 8
		sb.content_margin_right = 8
		sb.content_margin_top = 8
		sb.content_margin_bottom = 8
		if m == current_mode or (m == "chaos" and current_mode == "endless") or (m == "endless" and current_mode == "chaos"):
			sb.bg_color = Color(0.08, 0.14, 0.25, 0.95)
			sb.border_color = Color(0.3, 0.85, 1.0, 1.0)
			sb.set_border_width_all(2)
		else:
			sb.bg_color = Color(0.05, 0.08, 0.14, 0.85)
			sb.border_color = Color(0.24, 0.35, 0.52, 0.6)
			sb.set_border_width_all(1)
		card.add_theme_stylebox_override("panel", sb)

func _on_practice_btn_pressed():
	play_click()
	Global.is_story_mode = false
	Global.is_runner_mode = false
	_transition_to_scene(practice_scene)

func _on_story_btn_pressed():
	play_click()
	Global.is_story_mode = true
	Global.is_runner_mode = false
	_cancel_reset_confirmation()
	story_reset_label.text = ""
	selected_chapter = clampi(Global.max_unlocked_chapter, 1, 5)
	_update_story_ui()
	_open_modal(story_modal)

func _on_play_btn_pressed():
	play_click()
	if current_mode == "story":
		_on_story_btn_pressed()
	elif current_mode == "runner":
		_open_runner_modal()
	elif current_mode == "multiplayer":
		Global.is_story_mode = false
		Global.is_runner_mode = false
		_transition_to_scene(multiplayer_menu_scene)
	elif current_mode == "practice":
		Global.is_story_mode = false
		Global.is_runner_mode = false
		_transition_to_scene(practice_scene)
	else:
		Global.is_story_mode = false
		Global.is_runner_mode = false
		Global.last_played_scene = "res://Scenes/level.tscn"
		_transition_to_scene(level_scene)

func _on_hangar_btn_pressed():
	if current_mode == "story":
		return
	play_click()
	_transition_to_scene(hangar_scene)

func _on_settings_btn_pressed():
	play_click()
	_open_modal(settings_modal)

func _on_howtoplay_btn_pressed():
	play_click()
	opened_from_settings = (settings_modal and settings_modal.visible)
	if opened_from_settings:
		_close_modal(settings_modal)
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
	if story_ch_tag:
		story_ch_tag.text = "CHAPTER 0%d // 05" % selected_chapter
	if story_ch_title:
		story_ch_title.text = "OPERATION: %s" % data.title
	if story_ch_sector:
		story_ch_sector.text = "SECTOR: %s" % data.get("sector", "GRID 01-A")
	if story_ch_threat:
		story_ch_threat.text = "THREAT: %s" % data.get("threat", "STANDARD HAZARDS")
	if story_ch_target:
		story_ch_target.text = "GOAL: %s PTS" % str(data.get("target_score", 1000))
	if story_ch_obj:
		story_ch_obj.text = data.objective
	if story_ch_intel:
		story_ch_intel.text = data.get("intel", "Calibrate thrusters and maintain evasive vectors.")
	
	var is_unlocked = selected_chapter <= Global.max_unlocked_chapter
	if is_unlocked:
		story_launch_btn.disabled = false
		story_launch_btn.text = "LAUNCH MISSION"
	else:
		story_launch_btn.disabled = true
		story_launch_btn.text = "MISSION LOCKED"
		
	# Update chapter button visuals (clean text, no emojis/icons)
	for i in range(ch_buttons.size()):
		var btn = ch_buttons[i]
		var ch_num = i + 1
		var btn_unlocked = ch_num <= Global.max_unlocked_chapter
		if ch_num == selected_chapter:
			btn.text = "CH 0%d" % ch_num
			btn.modulate = Color(0.3, 0.9, 1.0)
		elif btn_unlocked:
			btn.text = "CH 0%d" % ch_num
			btn.modulate = Color(0.85, 0.92, 1.0)
		else:
			btn.text = "LOCKED"
			btn.modulate = Color(0.4, 0.45, 0.55, 0.5)

func _on_launch_epoch_pressed():
	play_click()
	Global.is_story_mode = true
	Global.current_story_chapter = selected_chapter
	if selected_chapter == 1:
		_transition_to_scene(prologue_cutscene_scene)
	else:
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

# --- Runner Modal Management ---
func _open_runner_modal():
	if not runner_modal:
		return
	play_click()
	selected_runner_map = clampi(Global.selected_runner_map, 1, 5)
	_update_runner_map_ui()
	_open_modal(runner_modal)

func _select_runner_map(map_id: int):
	play_click()
	selected_runner_map = clampi(map_id, 1, 5)
	Global.selected_runner_map = selected_runner_map
	_update_runner_map_ui()

func _update_runner_map_ui():
	var map_info = RunnerMapData.get_map(selected_runner_map)
	if runner_map_name:
		runner_map_name.text = "%s: %s" % [map_info.get("code", "MAP 01"), map_info.get("name", "DEBRIS FIELD")]
	if runner_map_badge:
		runner_map_badge.text = "[ %s ]" % map_info.get("modifier_tag", "STANDARD SPEED")
		runner_map_badge.modulate = map_info.get("theme_color", Color(0.2, 0.9, 1.0))
	if runner_map_desc:
		runner_map_desc.text = map_info.get("desc", "")
	if runner_speed_label:
		runner_speed_label.text = "HAZARD VELOCITY: %.2fx SUB-LIGHT" % map_info.get("speed_mult", 0.5)
	if runner_persp_label:
		runner_persp_label.text = "PERSPECTIVE: 2.5D MATRIX" if map_info.get("is_25d", false) else "PERSPECTIVE: TOP-DOWN INERTIAL"
	if runner_score_label:
		var best_score_val = Global.load_runner_highscore(selected_runner_map)
		runner_score_label.text = "PERSONAL BEST: %d" % best_score_val
		
	# Highlight selected map button
	if runner_map_buttons:
		for i in range(runner_map_buttons.size()):
			var btn = runner_map_buttons[i]
			if not btn or not (btn is Button):
				continue
			var is_sel = (i + 1 == selected_runner_map)
			var sb = StyleBoxFlat.new()
			sb.set_corner_radius_all(8)
			sb.content_margin_left = 10
			sb.content_margin_right = 10
			sb.content_margin_top = 10
			sb.content_margin_bottom = 10
			if is_sel:
				sb.bg_color = Color(0.08, 0.16, 0.28, 0.95)
				sb.border_color = Color(0.3, 0.9, 1.0, 1.0)
				sb.set_border_width_all(2)
				btn.modulate = Color(1.1, 1.1, 1.1)
			else:
				sb.bg_color = Color(0.04, 0.07, 0.12, 0.8)
				sb.border_color = Color(0.25, 0.35, 0.5, 0.5)
				sb.set_border_width_all(1)
				btn.modulate = Color(0.85, 0.85, 0.85)
			btn.add_theme_stylebox_override("normal", sb)
			
			var preview_path = "res://Graphics/UI/preview_runner_map_%d.png" % (i + 1)
			if ResourceLoader.exists(preview_path):
				btn.icon = load(preview_path)
				btn.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
				btn.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
				btn.expand_icon = true
				btn.custom_minimum_size = Vector2(190, 220)

func _on_runner_launch_pressed():
	play_click()
	Global.selected_runner_map = selected_runner_map
	Global.is_runner_mode = true
	Global.is_story_mode = false
	Global.last_played_scene = "res://Scenes/Endless/runner_level.tscn"
	_close_modal(runner_modal)
	_transition_to_scene(runner_level_scene)

func _on_runner_back_pressed():
	play_click()
	_close_modal(runner_modal)

func _on_howtoplay_practice_pressed():
	play_click()
	_close_modal(howto_modal)
	_transition_to_scene(practice_scene)

func _on_howtoplay_back_pressed():
	play_click()
	_close_modal(howto_modal)
	if opened_from_settings:
		_open_modal(settings_modal)
		opened_from_settings = false

# --- Settings Functionality ---
func _on_volume_slider_value_changed(value: float):
	volume_label.text = str(int(value)) + "%"
	Global.set_master_volume(value / 100.0)

func _on_mode_option_selected(idx: int):
	play_click()
	var is_fs = (idx == 0)
	Global.save_settings(Global.master_volume, is_fs)
	if is_fs:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)

func _on_settings_help_btn_pressed():
	play_click()
	opened_from_settings = true
	_close_modal(settings_modal)
	_open_modal(howto_modal)

func _on_settings_quit_btn_pressed():
	play_click()
	get_tree().quit()

func _on_settings_back_pressed():
	play_click()
	_close_modal(settings_modal)

func _update_button_theme_styles():
	var kenny_font: Font = preload("res://Graphics/Bonus/kenvector_future.ttf")
	var sw_font: Font = kenny_font

	# Apply clean typography to titles
	var title_node = get_node_or_null("HeaderContainer/TitleLabel")
	if title_node:
		title_node.add_theme_font_override("font", kenny_font)
		title_node.text = "SPACE SHOOTER"
	var subtitle_node = get_node_or_null("HeaderContainer/SubtitleLabel")
	if subtitle_node:
		subtitle_node.add_theme_font_override("font", kenny_font)
		subtitle_node.text = "GALAXY ASSAULT"

	# Bottom bar pill buttons inherit kenny font & hover sounds
	if bottom_bar:
		for btn in bottom_bar.get_children():
			if btn is Button:
				btn.add_theme_font_override("font", kenny_font)
				if not btn.mouse_entered.is_connected(play_hover):
					btn.mouse_entered.connect(play_hover)

	# Clean, crisp white / silver button styles for modal action buttons
	var normal_sb = StyleBoxFlat.new()
	normal_sb.bg_color = Color(0.06, 0.08, 0.12, 0.85)
	normal_sb.border_width_left = 2
	normal_sb.border_width_top = 2
	normal_sb.border_width_right = 2
	normal_sb.border_width_bottom = 2
	normal_sb.border_color = Color(0.9, 0.93, 1.0, 0.75)
	normal_sb.corner_radius_top_left = 6
	normal_sb.corner_radius_top_right = 6
	normal_sb.corner_radius_bottom_right = 6
	normal_sb.corner_radius_bottom_left = 6
	normal_sb.content_margin_left = 20
	normal_sb.content_margin_right = 20
	normal_sb.content_margin_top = 10
	normal_sb.content_margin_bottom = 10
	normal_sb.shadow_size = 0

	var hover_sb = normal_sb.duplicate()
	hover_sb.bg_color = Color(0.15, 0.18, 0.25, 0.92)
	hover_sb.border_color = Color(1.0, 1.0, 1.0, 1.0)
	hover_sb.shadow_size = 0

	var pressed_sb = normal_sb.duplicate()
	pressed_sb.bg_color = Color(0.2, 0.24, 0.32, 0.95)
	pressed_sb.border_color = Color(1.0, 1.0, 1.0, 1.0)
	pressed_sb.shadow_size = 0

	# Action buttons across modals
	var action_buttons = [
		story_launch_btn,
		story_reset_btn,
		get_node_or_null("StoryModal/Panel/VBoxContainer/ActionRow/StoryBackBtn"),
		settings_help_btn,
		settings_quit_btn,
		get_node_or_null("HowToPlayModal/Panel/VBoxContainer/ActionRow/HowToPlayPracticeBtn"),
		get_node_or_null("HowToPlayModal/Panel/VBoxContainer/ActionRow/HowToPlayBackBtn"),
		get_node_or_null("HowToPlayModal/Panel/VBoxContainer/HowToPlayBackBtn"),
		runner_launch_btn,
		runner_back_btn
	]

	for btn in action_buttons:
		if btn and btn is Button:
			btn.add_theme_stylebox_override("normal", normal_sb)
			btn.add_theme_stylebox_override("hover", hover_sb)
			btn.add_theme_stylebox_override("pressed", pressed_sb)
			btn.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0, 1.0))
			btn.add_theme_color_override("font_hover_color", Color.WHITE)
			btn.add_theme_color_override("font_pressed_color", Color.WHITE)
			if sw_font:
				btn.add_theme_font_override("font", sw_font)
			if not btn.mouse_entered.is_connected(play_hover):
				btn.mouse_entered.connect(play_hover)

	# Borderless Back Button for Settings Header
	if settings_back_btn:
		var empty_sb = StyleBoxEmpty.new()
		settings_back_btn.add_theme_stylebox_override("normal", empty_sb)
		settings_back_btn.add_theme_stylebox_override("hover", empty_sb)
		settings_back_btn.add_theme_stylebox_override("pressed", empty_sb)
		settings_back_btn.add_theme_stylebox_override("focus", empty_sb)
		settings_back_btn.add_theme_color_override("font_color", Color(0.9, 0.95, 1.0, 0.85))
		settings_back_btn.add_theme_color_override("font_hover_color", Color(1.0, 1.0, 1.0, 1.0))
		settings_back_btn.add_theme_color_override("font_pressed_color", Color(0.3, 0.9, 1.0, 1.0))
		if not settings_back_btn.mouse_entered.is_connected(play_hover):
			settings_back_btn.mouse_entered.connect(play_hover)

	# Chapter buttons Star Wars font
	if ch_buttons:
		for btn in ch_buttons:
			if btn and btn is Button:
				btn.add_theme_font_override("font", sw_font)
				if not btn.mouse_entered.is_connected(play_hover):
					btn.mouse_entered.connect(play_hover)

	# Apply Star Wars typography to modal headers
	if sw_font:
		for path in [
			"StoryModal/Panel/VBoxContainer/HeaderRow/Title",
			"SettingsModal/Panel/VBoxContainer/HeaderRow/Title",
			"HowToPlayModal/Panel/VBoxContainer/Title"
		]:
			var header = get_node_or_null(path)
			if header:
				header.add_theme_font_override("font", sw_font)
				header.add_theme_color_override("font_color", Color(1, 1, 1, 1))
