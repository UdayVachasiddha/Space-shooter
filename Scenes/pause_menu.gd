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
	var ui_font: Font = preload("res://Graphics/Bonus/kenvector_future.ttf")

	var title_lbl = get_node_or_null("Control/CenterContainer/PanelContainer/VBoxContainer/Title")
	if title_lbl:
		title_lbl.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0, 1.0))
		if ui_font:
			title_lbl.add_theme_font_override("font", ui_font)

	var normal_style = StyleBoxFlat.new()
	normal_style.bg_color = Color(0.06, 0.08, 0.12, 0.85)
	normal_style.border_width_left = 2
	normal_style.border_width_top = 2
	normal_style.border_width_right = 2
	normal_style.border_width_bottom = 2
	normal_style.border_color = Color(0.9, 0.93, 1.0, 0.75)
	normal_style.corner_radius_top_left = 8
	normal_style.corner_radius_top_right = 8
	normal_style.corner_radius_bottom_right = 8
	normal_style.corner_radius_bottom_left = 8
	normal_style.content_margin_left = 20
	normal_style.content_margin_right = 20
	normal_style.content_margin_top = 10
	normal_style.content_margin_bottom = 10
	normal_style.shadow_size = 0

	var hover_style = normal_style.duplicate()
	hover_style.bg_color = Color(0.15, 0.18, 0.25, 0.92)
	hover_style.border_color = Color(1.0, 1.0, 1.0, 1.0)
	hover_style.shadow_size = 0

	var pressed_style = normal_style.duplicate()
	pressed_style.bg_color = Color(0.2, 0.24, 0.32, 0.95)
	pressed_style.border_color = Color(1.0, 1.0, 1.0, 1.0)
	pressed_style.shadow_size = 0

	for btn in [resume_btn, restart_btn, menu_btn]:
		if btn:
			btn.add_theme_stylebox_override("normal", normal_style)
			btn.add_theme_stylebox_override("hover", hover_style)
			btn.add_theme_stylebox_override("pressed", pressed_style)
			btn.add_theme_stylebox_override("focus", hover_style)
			btn.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0, 1.0))
			btn.add_theme_color_override("font_hover_color", Color(1.0, 1.0, 1.0, 1.0))
			btn.add_theme_color_override("font_pressed_color", Color(1.0, 1.0, 1.0, 1.0))
			btn.custom_minimum_size = Vector2(0, 42)
			if ui_font:
				btn.add_theme_font_override("font", ui_font)
				btn.add_theme_font_size_override("font_size", 15)

	if panel:
		var panel_style = StyleBoxFlat.new()
		panel_style.bg_color = Color(0.04, 0.06, 0.12, 0.96)
		panel_style.border_width_left = 2
		panel_style.border_width_top = 2
		panel_style.border_width_right = 2
		panel_style.border_width_bottom = 2
		panel_style.border_color = Color(0.9, 0.93, 1.0, 0.75)
		panel_style.corner_radius_top_left = 12
		panel_style.corner_radius_top_right = 12
		panel_style.corner_radius_bottom_right = 12
		panel_style.corner_radius_bottom_left = 12
		panel_style.content_margin_left = 32
		panel_style.content_margin_right = 32
		panel_style.content_margin_top = 24
		panel_style.content_margin_bottom = 24
		panel_style.shadow_size = 0
		panel.add_theme_stylebox_override("panel", panel_style)
