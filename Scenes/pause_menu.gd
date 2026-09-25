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

var ch5_pause_hijack_done: bool = false
var is_hijack_in_progress: bool = false
var hijack_banner: Label = null

func get_real_operator_name() -> String:
	var name_val = OS.get_environment("USERNAME")
	if name_val.is_empty():
		name_val = OS.get_environment("USER")
	if name_val.is_empty():
		name_val = "OPERATOR"
	return name_val

func _input(event):
	if event.is_action_pressed("ui_cancel") or (event is InputEventKey and event.pressed and not event.echo and (event.keycode == KEY_ESCAPE or event.keycode == KEY_P)):
		var cur_scene = get_tree().current_scene
		if cur_scene and cur_scene.name == "GameOver":
			return
		toggle_pause()
		get_viewport().set_input_as_handled()

func toggle_pause():
	if is_hijack_in_progress:
		return
		
	var new_state = not get_tree().paused
	get_tree().paused = new_state
	visible = new_state
	if new_state:
		play_sound(click_sound)
		_check_story_mode_pause_effects()

func _check_story_mode_pause_effects():
	var g = _get_global()
	var is_story = g and "is_story_mode" in g and g.is_story_mode
	if not is_story:
		return
		
	var chapter = g.current_story_chapter if (g and "current_story_chapter" in g) else 1
	var op_name = get_real_operator_name()
	var sub_lbl = get_node_or_null("Control/CenterContainer/PanelContainer/VBoxContainer/@Label@3")
	var title_lbl = get_node_or_null("Control/CenterContainer/PanelContainer/VBoxContainer/@Label@2")
	
	if sub_lbl:
		sub_lbl.text = "// TERMINAL OPERATOR: " + op_name.to_upper() + " //"
		
	if chapter == 5 and not ch5_pause_hijack_done:
		_trigger_ch5_pause_hijack(op_name, title_lbl, sub_lbl)

func _trigger_ch5_pause_hijack(op_name: String, title_lbl: Label, sub_lbl: Label):
	ch5_pause_hijack_done = true
	is_hijack_in_progress = true
	
	# Temporarily disable buttons
	if resume_btn: resume_btn.disabled = true
	if restart_btn: restart_btn.disabled = true
	if menu_btn: menu_btn.disabled = true
	
	# 1.0 second pause buffer: player thinks game is normally paused
	await get_tree().create_timer(1.0, true, false, true).timeout
	if not visible:
		is_hijack_in_progress = false
		return
		
	# Glitch shockwave
	var zap_sfx = AudioStreamPlayer.new()
	zap_sfx.stream = preload("res://Audio/sfx_zap.ogg")
	zap_sfx.pitch_scale = 1.35
	add_child(zap_sfx)
	zap_sfx.play()
	zap_sfx.finished.connect(zap_sfx.queue_free)
	
	# Shake panel
	if panel:
		var orig_pos = panel.position
		var shake_tw = create_tween().set_loops(4)
		shake_tw.tween_property(panel, "position", orig_pos + Vector2(randf_range(-14, 14), randf_range(-8, 8)), 0.04)
		shake_tw.tween_property(panel, "position", orig_pos, 0.04)
	
	if title_lbl:
		title_lbl.text = "[PAUSE REJECTED: 404]"
		title_lbl.add_theme_color_override("font_color", Color(1.0, 0.25, 0.25))
	if sub_lbl:
		sub_lbl.text = "[LIVE NEURAL BURN IN PROGRESS]"
		sub_lbl.add_theme_color_override("font_color", Color(1.0, 0.5, 0.2))
		
	# Dynamic hijack banner
	var vbox = get_node_or_null("Control/CenterContainer/PanelContainer/VBoxContainer")
	if vbox:
		hijack_banner = Label.new()
		hijack_banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		hijack_banner.add_theme_color_override("font_color", Color(1.0, 0.35, 0.35))
		hijack_banner.add_theme_font_size_override("font_size", 14)
		hijack_banner.text = "A.R.I.A.: \"Did you really think you could pause and abandon Cole, " + op_name + "?\"\n\"RETURN TO YOUR CONTROLS.\""
		vbox.add_child(hijack_banner)
		vbox.move_child(hijack_banner, 2)
		
	# Wait 2.2 seconds for player to read the message
	await get_tree().create_timer(2.2, true, false, true).timeout
	
	# Clean up and force resume
	if hijack_banner and is_instance_valid(hijack_banner):
		hijack_banner.queue_free()
		hijack_banner = null
		
	if title_lbl:
		title_lbl.text = "SYSTEM PAUSED"
		title_lbl.add_theme_color_override("font_color", Color.WHITE)
	if sub_lbl:
		sub_lbl.text = "// OPERATOR: " + op_name.to_upper() + " // LINK UNSTABLE //"
		sub_lbl.add_theme_color_override("font_color", Color(1.0, 0.7, 0.4))
		
	if resume_btn: resume_btn.disabled = false
	if restart_btn: restart_btn.disabled = false
	if menu_btn: menu_btn.disabled = false
	is_hijack_in_progress = false
	resume_game()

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
	if g and g.has_method("set_master_volume"):
		g.set_master_volume(vol_frac)
	elif g and g.has_method("save_settings"):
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
	var ui_font: Font = preload("res://Graphics/Fonts/kenney_future.ttf")

	var title_lbl = get_node_or_null("Control/CenterContainer/PanelContainer/VBoxContainer/@Label@2")
	if title_lbl:
		title_lbl.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0, 1.0))
		if ui_font:
			title_lbl.add_theme_font_override("font", ui_font)

	# Clean obsidian glass base with silver-white border
	var normal_style = StyleBoxFlat.new()
	normal_style.bg_color = Color(0.06, 0.08, 0.12, 0.85)
	normal_style.border_width_left = 2
	normal_style.border_width_top = 2
	normal_style.border_width_right = 2
	normal_style.border_width_bottom = 2
	normal_style.border_color = Color(0.9, 0.93, 1.0, 0.75)
	normal_style.corner_radius_top_left = 6
	normal_style.corner_radius_top_right = 6
	normal_style.corner_radius_bottom_right = 6
	normal_style.corner_radius_bottom_left = 6
	normal_style.content_margin_left = 18
	normal_style.content_margin_right = 18
	normal_style.content_margin_top = 8
	normal_style.content_margin_bottom = 8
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
			btn.add_theme_color_override("font_hover_color", Color.WHITE)
			btn.add_theme_color_override("font_pressed_color", Color.WHITE)
			if ui_font:
				btn.add_theme_font_override("font", ui_font)

	if panel:
		var panel_style = panel.get_theme_stylebox("panel")
		if panel_style and panel_style is StyleBoxFlat:
			var new_panel = panel_style.duplicate() as StyleBoxFlat
			new_panel.border_color = Color(0.9, 0.93, 1.0, 0.75)
			new_panel.shadow_size = 0
			panel.add_theme_stylebox_override("panel", new_panel)
