extends CanvasLayer

# ==============================================================================
# TEMPORARY DIALOGUE SIMULATION SLIDEABLE MENU (ECHO-ZERO)
# Set SIMULATION_MODE to 0 for normal game, or 1 to show the slideable menu.
# When mouse is over this menu, next-dialogue and player firing are 100% disabled!
# ==============================================================================
const SIMULATION_MODE: int = 1
const CONFIG_PATH = "res://Scenes/Story/dialogue_debug_config.json"
const StoryData = preload("res://Scenes/Story/story_data.gd")

var story_level = null
var dialogue_box = null

var drawer_container: Control = null
var menu_panel: PanelContainer = null
var tab_button: Button = null
var chapter_option: OptionButton = null

var is_open: bool = true
var drawer_width: float = 330.0
var tween: Tween = null

func _ready():
	layer = 128  # Display well above game and HUD
	
	# Check external config switch
	var active_mode = SIMULATION_MODE
	if FileAccess.file_exists(CONFIG_PATH):
		var file = FileAccess.open(CONFIG_PATH, FileAccess.READ)
		if file:
			var json_str = file.get_as_text()
			var json = JSON.new()
			if json.parse(json_str) == OK and typeof(json.data) == TYPE_DICTIONARY:
				if json.data.has("simulation_mode"):
					active_mode = int(json.data["simulation_mode"])
	
	if active_mode == 0:
		Global.is_debug_overlay_hovered = false
		queue_free()
		return
		
	_create_slideable_ui()

func setup(level_ref, dbox_ref):
	story_level = level_ref
	dialogue_box = dbox_ref
	if chapter_option and story_level:
		var ch_idx = story_level.get("chapter_index")
		if ch_idx:
			chapter_option.selected = clampi(ch_idx - 1, 0, 4)

func _create_slideable_ui():
	# Root container
	var root = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	
	# Sliding Drawer
	drawer_container = Control.new()
	drawer_container.custom_minimum_size = Vector2(drawer_width + 48, 480)
	drawer_container.size = Vector2(drawer_width + 48, 480)
	drawer_container.position = Vector2(0, 80)
	drawer_container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(drawer_container)
	
	# Main Panel (The sliding tray)
	menu_panel = PanelContainer.new()
	menu_panel.custom_minimum_size = Vector2(drawer_width, 460)
	menu_panel.size = Vector2(drawer_width, 460)
	menu_panel.position = Vector2(0, 0)
	menu_panel.mouse_filter = Control.MOUSE_FILTER_STOP  # Completely absorbs clicks
	
	var panel_style = StyleBoxFlat.new()
	panel_style.bg_color = Color(0.04, 0.08, 0.16, 0.96)
	panel_style.border_color = Color(0.0, 0.94, 1.0, 0.75)
	panel_style.set_border_width(SIDE_TOP, 1)
	panel_style.set_border_width(SIDE_RIGHT, 2)
	panel_style.set_border_width(SIDE_BOTTOM, 2)
	panel_style.set_border_width(SIDE_LEFT, 0)
	panel_style.set_corner_radius(CORNER_TOP_RIGHT, 10)
	panel_style.set_corner_radius(CORNER_BOTTOM_RIGHT, 10)
	panel_style.set_content_margin_all(14)
	panel_style.shadow_color = Color(0, 0.94, 1.0, 0.25)
	panel_style.shadow_size = 12
	menu_panel.add_theme_stylebox_override("panel", panel_style)
	drawer_container.add_child(menu_panel)
	
	# Pop-out Tab Button attached to the edge of the drawer
	tab_button = Button.new()
	tab_button.text = "◀ SIM"
	tab_button.position = Vector2(drawer_width, 10)
	tab_button.custom_minimum_size = Vector2(46, 75)
	tab_button.mouse_filter = Control.MOUSE_FILTER_STOP
	
	var tab_style = StyleBoxFlat.new()
	tab_style.bg_color = Color(0.06, 0.12, 0.22, 0.95)
	tab_style.border_color = Color(0.0, 0.94, 1.0, 0.9)
	tab_style.set_border_width_all(1)
	tab_style.set_corner_radius(CORNER_TOP_RIGHT, 8)
	tab_style.set_corner_radius(CORNER_BOTTOM_RIGHT, 8)
	tab_button.add_theme_stylebox_override("normal", tab_style)
	tab_button.add_theme_color_override("font_color", Color(0.0, 0.94, 1.0))
	tab_button.pressed.connect(_toggle_drawer)
	drawer_container.add_child(tab_button)
	
	# Connect hover signals on the entire drawer area
	menu_panel.mouse_entered.connect(_on_mouse_enter_menu)
	menu_panel.mouse_exited.connect(_on_mouse_exit_menu)
	tab_button.mouse_entered.connect(_on_mouse_enter_menu)
	tab_button.mouse_exited.connect(_on_mouse_exit_menu)
	
	# Build Content Layout inside menu_panel
	var vbox = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	menu_panel.add_child(vbox)
	
	# Header with Title and Close Button
	var header_hbox = HBoxContainer.new()
	var title = Label.new()
	title.text = "🛠 DIALOGUE SIMULATOR"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_color_override("font_color", Color(0.0, 0.94, 1.0))
	header_hbox.add_child(title)
	
	var btn_close = Button.new()
	btn_close.text = "✕"
	btn_close.custom_minimum_size = Vector2(28, 28)
	btn_close.mouse_filter = Control.MOUSE_FILTER_STOP
	btn_close.pressed.connect(func(): _set_drawer_open(false))
	header_hbox.add_child(btn_close)
	vbox.add_child(header_hbox)
	
	var sub_label = Label.new()
	sub_label.text = "Mouse over menu locks firing & skip input."
	sub_label.add_theme_font_size_override("font_size", 11)
	sub_label.add_theme_color_override("font_color", Color(0.5, 0.7, 0.9))
	vbox.add_child(sub_label)
	
	var sep1 = HSeparator.new()
	vbox.add_child(sep1)
	
	# Chapter Selector
	var ch_lbl = Label.new()
	ch_lbl.text = "Select Story Chapter:"
	ch_lbl.add_theme_font_size_override("font_size", 12)
	ch_lbl.add_theme_color_override("font_color", Color(0.8, 0.9, 1.0))
	vbox.add_child(ch_lbl)
	
	chapter_option = OptionButton.new()
	chapter_option.add_item("CH 1: GROUNDHOG ORBIT", 1)
	chapter_option.add_item("CH 2: PHANTOM TRAJECTORIES", 2)
	chapter_option.add_item("CH 3: THE FLATLINE REVELATION", 3)
	chapter_option.add_item("CH 4: THE SOVEREIGN PERIMETER", 4)
	chapter_option.add_item("CH 5: THE CONVERGENCE VECTOR", 5)
	chapter_option.selected = 0
	chapter_option.mouse_filter = Control.MOUSE_FILTER_STOP
	vbox.add_child(chapter_option)
	
	var sep2 = HSeparator.new()
	vbox.add_child(sep2)
	
	# Dialogue Action Buttons
	var btn_prologue = _make_action_btn("🌌 PROLOGUE CUTSCENE (Armada Arrival)", Color(1.0, 0.8, 0.2))
	btn_prologue.pressed.connect(_play_prologue_cutscene)
	vbox.add_child(btn_prologue)
	
	var btn_intro = _make_action_btn("🎬 START DIALOGUE (Intro)", Color(0.2, 0.9, 0.5))
	btn_intro.pressed.connect(_play_selected_intro)
	vbox.add_child(btn_intro)
	
	var btn_outro = _make_action_btn("🏁 END DIALOGUE (Outro / Boss)", Color(0.2, 0.8, 1.0))
	btn_outro.pressed.connect(_play_selected_outro)
	vbox.add_child(btn_outro)
	
	var btn_death_early = _make_action_btn("💀 PLAYER DIES (Early Epoch Reset)", Color(1.0, 0.45, 0.3))
	btn_death_early.pressed.connect(_play_death_early)
	vbox.add_child(btn_death_early)
	
	var btn_death_late = _make_action_btn("💀 PLAYER DIES (Late Parity Reset)", Color(1.0, 0.35, 0.55))
	btn_death_late.pressed.connect(_play_death_late)
	vbox.add_child(btn_death_late)
	
	var btn_midevent = _make_action_btn("⚡ MID-EVENT (Ch 3 Revelation)", Color(0.8, 0.5, 1.0))
	btn_midevent.pressed.connect(_play_midevent)
	vbox.add_child(btn_midevent)
	
	var btn_test_death = _make_action_btn("🧪 TEST: +1 Death to Ch (Unlock Skip)", Color(1.0, 0.75, 0.3))
	btn_test_death.pressed.connect(func():
		var ch = chapter_option.selected + 1
		Global.record_chapter_death(ch)
	)
	vbox.add_child(btn_test_death)
	
	var btn_stop = _make_action_btn("⏹ STOP / DISMISS DIALOGUE", Color(0.8, 0.8, 0.8))
	btn_stop.pressed.connect(_stop_dialogue)
	vbox.add_child(btn_stop)

func _make_action_btn(text: String, color: Color) -> Button:
	var btn = Button.new()
	btn.text = text
	btn.custom_minimum_size = Vector2(drawer_width - 28, 34)
	btn.add_theme_font_size_override("font_size", 12)
	btn.add_theme_color_override("font_color", color)
	btn.mouse_filter = Control.MOUSE_FILTER_STOP
	
	var s = StyleBoxFlat.new()
	s.bg_color = Color(0.08, 0.14, 0.24, 0.9)
	s.border_color = Color(color.r, color.g, color.b, 0.6)
	s.set_border_width_all(1)
	s.set_corner_radius_all(6)
	s.set_content_margin_all(6)
	btn.add_theme_stylebox_override("normal", s)
	
	var s_hover = StyleBoxFlat.new()
	s_hover.bg_color = Color(0.12, 0.20, 0.32, 0.95)
	s_hover.border_color = Color(color.r, color.g, color.b, 1.0)
	s_hover.set_border_width_all(1)
	s_hover.set_corner_radius_all(6)
	s_hover.set_content_margin_all(6)
	btn.add_theme_stylebox_override("hover", s_hover)
	return btn

# Hover tracking - ensures mouse over menu disables firing and next dialogue
func _on_mouse_enter_menu():
	Global.is_debug_overlay_hovered = true

func _on_mouse_exit_menu():
	# Check if mouse is still within the drawer rect
	var mouse_pos = drawer_container.get_global_mouse_position()
	var rect = Rect2(drawer_container.global_position, Vector2(drawer_width + 48, 480))
	if is_open and rect.has_point(mouse_pos):
		Global.is_debug_overlay_hovered = true
	else:
		Global.is_debug_overlay_hovered = false

func _toggle_drawer():
	_set_drawer_open(!is_open)

func _set_drawer_open(open: bool):
	is_open = open
	if tween and tween.is_running():
		tween.kill()
		
	tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	var target_x = 0.0 if is_open else -drawer_width
	tween.tween_property(drawer_container, "position:x", target_x, 0.28)
	
	tab_button.text = "◀ SIM" if is_open else "SIM ▶"
	if not is_open:
		Global.is_debug_overlay_hovered = false

func _get_target_dbox():
	if dialogue_box and is_instance_valid(dialogue_box):
		return dialogue_box
	if story_level and is_instance_valid(story_level):
		return story_level.get_node_or_null("DialogueLayer/DialogueBox")
	return null

func _get_selected_ch_data() -> Dictionary:
	var ch_idx = chapter_option.selected + 1
	if StoryData and "CHAPTERS" in StoryData and StoryData.CHAPTERS.has(ch_idx):
		return StoryData.CHAPTERS[ch_idx]
	return {}

func _play_prologue_cutscene():
	get_viewport().set_input_as_handled()
	_set_drawer_open(false)
	if story_level and is_instance_valid(story_level) and story_level.has_method("_play_prologue_cutscene"):
		story_level._play_prologue_cutscene()

func _play_selected_intro():
	get_viewport().set_input_as_handled()
	var dbox = _get_target_dbox()
	var ch_data = _get_selected_ch_data()
	var ch_idx = chapter_option.selected + 1
	var lines = ch_data.get("intro", [])
	if dbox and lines.size() > 0:
		var allow_skip = (ch_idx > 1) and (Global.get_chapter_deaths(ch_idx) >= 1)
		dbox.start_dialogue(lines, false, allow_skip)

func _play_selected_outro():
	get_viewport().set_input_as_handled()
	var ch_idx = chapter_option.selected + 1
	if ch_idx == 1 and story_level and is_instance_valid(story_level) and story_level.has_method("_play_chapter_1_comet_cutscene"):
		_set_drawer_open(false)
		story_level._play_chapter_1_comet_cutscene()
		return
	var dbox = _get_target_dbox()
	var ch_data = _get_selected_ch_data()
	var lines = ch_data.get("outro", [])
	if lines.is_empty():
		lines = ch_data.get("boss_defeat", [])
	if dbox and lines.size() > 0:
		dbox.start_dialogue(lines)

func _play_death_early():
	get_viewport().set_input_as_handled()
	var dbox = _get_target_dbox()
	var ch_data = _get_selected_ch_data()
	var lines = ch_data.get("player_death", [])
	if lines.is_empty():
		lines = ch_data.get("death", [])
	if lines.is_empty():
		lines = [
			{"speaker": "ARIA", "emotion": "CALCULATING", "text": "CRITICAL HULL INTEGRITY LOST. SIGNAL CARRIER DROPPED."},
			{"speaker": "REYES", "emotion": "DESPERATE", "text": "Cole?! Cole, respond! Medical telemetry is dropping... emergency neuro-link reboot!"}
		]
	if dbox:
		dbox.start_dialogue(lines)

func _play_death_late():
	get_viewport().set_input_as_handled()
	var dbox = _get_target_dbox()
	var ch_data = _get_selected_ch_data()
	var lines = ch_data.get("player_death", [])
	if lines.is_empty():
		lines = ch_data.get("death", [])
	if lines.is_empty():
		lines = [
			{"speaker": "ARIA", "emotion": "CALCULATING", "text": "MODEL LOSS THRESHOLD EXCEEDED: Model parity zeroed."},
			{"speaker": "REYES", "emotion": "DESPERATE", "text": "Rebooting neural matrix. Hold on, Cole... reloading epoch."}
		]
	if dbox:
		dbox.start_dialogue(lines)

func _play_midevent():
	get_viewport().set_input_as_handled()
	var dbox = _get_target_dbox()
	if StoryData and "CHAPTERS" in StoryData and StoryData.CHAPTERS.has(3):
		var lines = StoryData.CHAPTERS[3].get("mid_event", [])
		if dbox and lines.size() > 0:
			dbox.start_dialogue(lines)

func _stop_dialogue():
	get_viewport().set_input_as_handled()
	var dbox = _get_target_dbox()
	if dbox:
		dbox.hide()
		if dbox.has_method("finish_dialogue"):
			dbox.finish_dialogue()
