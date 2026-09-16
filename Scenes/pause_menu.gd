extends CanvasLayer

@onready var panel = $Control/CenterContainer/PanelContainer
@onready var resume_btn = $Control/CenterContainer/PanelContainer/VBoxContainer/ResumeBtn
@onready var restart_btn = $Control/CenterContainer/PanelContainer/VBoxContainer/RestartBtn
@onready var menu_btn = $Control/CenterContainer/PanelContainer/VBoxContainer/MenuBtn
@onready var volume_slider = $Control/CenterContainer/PanelContainer/VBoxContainer/VolumeRow/VolumeSlider
@onready var volume_label = $Control/CenterContainer/PanelContainer/VBoxContainer/VolumeRow/VolumeValue
@onready var hover_sound = $HoverSound
@onready var click_sound = $ClickSound

func _get_global() -> Node:
	if is_inside_tree() and get_tree().root:
		return get_tree().root.get_node_or_null("Global")
	return null

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	
	if resume_btn and not resume_btn.pressed.is_connected(resume_game):
		resume_btn.pressed.connect(resume_game)
	if resume_btn and not resume_btn.mouse_entered.is_connected(play_hover):
		resume_btn.mouse_entered.connect(play_hover)
		
	if restart_btn and not restart_btn.pressed.is_connected(restart_mission):
		restart_btn.pressed.connect(restart_mission)
	if restart_btn and not restart_btn.mouse_entered.is_connected(play_hover):
		restart_btn.mouse_entered.connect(play_hover)
		
	if menu_btn and not menu_btn.pressed.is_connected(quit_to_menu):
		menu_btn.pressed.connect(quit_to_menu)
	if menu_btn and not menu_btn.mouse_entered.is_connected(play_hover):
		menu_btn.mouse_entered.connect(play_hover)
		
	if volume_slider:
		if not volume_slider.value_changed.is_connected(_on_volume_slider_value_changed):
			volume_slider.value_changed.connect(_on_volume_slider_value_changed)
		if not volume_slider.mouse_entered.is_connected(play_hover):
			volume_slider.mouse_entered.connect(play_hover)
			
	var g = _get_global()
	var cur_vol: float = 0.8
	if g and "master_volume" in g:
		cur_vol = g.master_volume
	if volume_slider:
		volume_slider.value = cur_vol * 100.0
		if volume_label:
			volume_label.text = str(int(volume_slider.value)) + "%"
			
	_setup_button_theme()

func _setup_button_theme():
	var sw_font: Font = null
	if FileAccess.file_exists("res://Graphics/Bonus/Starjedi.ttf"):
		var f = FontFile.new()
		f.data = FileAccess.get_file_as_bytes("res://Graphics/Bonus/Starjedi.ttf")
		sw_font = f

	var title_lbl = get_node_or_null("Control/CenterContainer/PanelContainer/VBoxContainer/@Label@2")
	if title_lbl and sw_font:
		title_lbl.add_theme_font_override("font", sw_font)

	var normal_sb = StyleBoxFlat.new()
	normal_sb.bg_color = Color(0.06, 0.08, 0.12, 0.85)
	normal_sb.border_color = Color(0.9, 0.93, 1.0, 0.75)
	normal_sb.set_border_width_all(2)
	normal_sb.set_corner_radius_all(6)
	normal_sb.content_margin_left = 16
	normal_sb.content_margin_right = 16
	normal_sb.content_margin_top = 8
	normal_sb.content_margin_bottom = 8
	normal_sb.shadow_size = 0

	var hover_sb = normal_sb.duplicate()
	hover_sb.bg_color = Color(0.15, 0.18, 0.25, 0.92)
	hover_sb.border_color = Color(1.0, 1.0, 1.0, 1.0)
	hover_sb.shadow_size = 0

	var pressed_sb = normal_sb.duplicate()
	pressed_sb.bg_color = Color(0.2, 0.24, 0.32, 0.95)
	pressed_sb.border_color = Color(1.0, 1.0, 1.0, 1.0)
	pressed_sb.shadow_size = 0

	for btn in [resume_btn, restart_btn, menu_btn]:
		if btn:
			btn.add_theme_stylebox_override("normal", normal_sb)
			btn.add_theme_stylebox_override("hover", hover_sb)
			btn.add_theme_stylebox_override("pressed", pressed_sb)
			btn.add_theme_color_override("font_color", Color(1, 1, 1, 1))
			btn.add_theme_color_override("font_hover_color", Color(1, 1, 1, 1))
			btn.add_theme_color_override("font_pressed_color", Color(1, 1, 1, 1))
			if sw_font:
				btn.add_theme_font_override("font", sw_font)

	_update_theme_styles()
	if g and g.has_signal("theme_color_changed"):
		if not g.theme_color_changed.is_connected(_on_theme_color_changed):
			g.theme_color_changed.connect(_on_theme_color_changed)

func _input(event):
	if event.is_action_pressed("ui_cancel") or (event is InputEventKey and event.pressed and not event.echo and (event.keycode == KEY_ESCAPE or event.keycode == KEY_P)):
		var cur_scene = get_tree().current_scene
		if cur_scene and cur_scene.name == "GameOver":
			return
		toggle_pause()
		get_viewport().set_input_as_handled()

func toggle_pause():
	var new_state = not get_tree().paused
	get_tree().paused = new_state
	visible = new_state
	if new_state:
		play_sound(click_sound)

func resume_game():
	get_tree().paused = false
	visible = false
	play_sound(click_sound)

func restart_mission():
	get_tree().paused = false
	visible = false
	Engine.time_scale = 1.0
	var g = _get_global()
	if g and "score" in g:
		g.score = 0
	play_sound(click_sound)
	get_tree().reload_current_scene()

func quit_to_menu():
	get_tree().paused = false
	visible = false
	Engine.time_scale = 1.0
	var g = _get_global()
	if g and "score" in g:
		g.score = 0
	play_sound(click_sound)
	get_tree().change_scene_to_file("res://Scenes/main_menu.tscn")

func _on_volume_slider_value_changed(val: float):
	var vol_frac = val / 100.0
	if volume_label:
		volume_label.text = str(int(val)) + "%"
	var g = _get_global()
	if g and g.has_method("save_settings"):
		var is_fs = g.is_fullscreen if "is_fullscreen" in g else false
		g.save_settings(vol_frac, is_fs)

func play_hover():
	play_sound(hover_sound, randf_range(0.95, 1.05))

func play_sound(player: AudioStreamPlayer, pitch: float = 1.0):
	if player:
		player.pitch_scale = pitch
		player.play()

func _on_theme_color_changed(_new_col: Color, _id: String):
	_update_theme_styles()

func _update_theme_styles():
	var g = _get_global()
	var theme_color = Color(0.0, 0.9, 1.0)
	if g and g.has_method("get_current_theme_color"):
		theme_color = g.get_current_theme_color()

	# Normal style: clean obsidian glass base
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
	normal_style.content_margin_left = 16
	normal_style.content_margin_right = 16
	normal_style.content_margin_top = 8
	normal_style.content_margin_bottom = 8

	# Hover style: minimal theme color border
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
	hover_style.content_margin_left = 16
	hover_style.content_margin_right = 16
	hover_style.content_margin_top = 8
	hover_style.content_margin_bottom = 8
	hover_style.shadow_color = Color(theme_color.r, theme_color.g, theme_color.b, 0.3)
	hover_style.shadow_size = 6

	# Pressed style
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
	pressed_style.content_margin_left = 16
	pressed_style.content_margin_right = 16
	pressed_style.content_margin_top = 8
	pressed_style.content_margin_bottom = 8

	for btn in [resume_btn, restart_btn, menu_btn]:
		if btn:
			btn.add_theme_stylebox_override("normal", normal_style)
			btn.add_theme_stylebox_override("hover", hover_style)
			btn.add_theme_stylebox_override("pressed", pressed_style)
			btn.add_theme_stylebox_override("focus", hover_style)
			btn.add_theme_color_override("font_color", Color(0.88, 0.94, 1.0, 0.95))
			btn.add_theme_color_override("font_hover_color", Color.WHITE)
			btn.add_theme_color_override("font_pressed_color", theme_color)

	if panel:
		var panel_style = panel.get_theme_stylebox("panel")
		if panel_style and panel_style is StyleBoxFlat:
			var new_panel = panel_style.duplicate() as StyleBoxFlat
			new_panel.border_color = Color(theme_color.r, theme_color.g, theme_color.b, 0.7)
			panel.add_theme_stylebox_override("panel", new_panel)
