extends CanvasLayer

@onready var panel = $Control/CenterContainer/PanelContainer
@onready var title_lbl = $Control/CenterContainer/PanelContainer/VBoxContainer/TitleLabel
@onready var subtitle_lbl = $Control/CenterContainer/PanelContainer/VBoxContainer/SubtitleLabel
@onready var resume_btn = $Control/CenterContainer/PanelContainer/VBoxContainer/ResumeBtn
@onready var restart_btn = $Control/CenterContainer/PanelContainer/VBoxContainer/RestartBtn
@onready var menu_btn = $Control/CenterContainer/PanelContainer/VBoxContainer/MenuBtn
@onready var volume_slider = $Control/CenterContainer/PanelContainer/VBoxContainer/VolumeRow/VolumeSlider
@onready var volume_label = $Control/CenterContainer/PanelContainer/VBoxContainer/VolumeRow/VolumeValue

@onready var confirm_modal = $Control/ConfirmModal
@onready var confirm_title = $Control/ConfirmModal/CenterContainer/ConfirmPanel/ConfirmVBox/ConfirmTitle
@onready var confirm_text = $Control/ConfirmModal/CenterContainer/ConfirmPanel/ConfirmVBox/ConfirmText
@onready var back_to_game_btn = $Control/ConfirmModal/CenterContainer/ConfirmPanel/ConfirmVBox/ConfirmButtons/BackToGameBtn
@onready var confirm_quit_btn = $Control/ConfirmModal/CenterContainer/ConfirmPanel/ConfirmVBox/ConfirmButtons/ConfirmQuitBtn

# Bottom dialogue box with ARIA portrait and text (styled identically to in-game story dialogues)
@onready var bottom_dialogue = $Control/BottomDialogue
@onready var dialogue_badge = $Control/BottomDialogue/MarginContainer/MainHBox/TextVBox/Header/EmotionBadge
@onready var dialogue_text: RichTextLabel = $Control/BottomDialogue/MarginContainer/MainHBox/TextVBox/ContentLabel

@onready var hover_sound = $HoverSound
@onready var click_sound = $ClickSound
@onready var dialogue_blip = $DialogueBlip
@onready var radio_chime = $RadioChime

func _get_global() -> Node:
	if is_inside_tree() and get_tree().root:
		return get_tree().root.get_node_or_null("Global")
	return null

func get_real_operator_name() -> String:
	var name_val = OS.get_environment("USERNAME")
	if name_val.is_empty():
		name_val = OS.get_environment("USER")
	if name_val.is_empty():
		name_val = "OPERATOR"
	return name_val

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	if confirm_modal:
		confirm_modal.visible = false
	if bottom_dialogue:
		bottom_dialogue.visible = false
	
	if resume_btn and not resume_btn.pressed.is_connected(resume_game):
		resume_btn.pressed.connect(resume_game)
	if resume_btn and not resume_btn.mouse_entered.is_connected(play_hover):
		resume_btn.mouse_entered.connect(play_hover)
		
	if restart_btn and not restart_btn.pressed.is_connected(restart_mission):
		restart_btn.pressed.connect(restart_mission)
	if restart_btn and not restart_btn.mouse_entered.is_connected(play_hover):
		restart_btn.mouse_entered.connect(play_hover)
		
	if menu_btn and not menu_btn.pressed.is_connected(_on_menu_button_pressed):
		menu_btn.pressed.connect(_on_menu_button_pressed)
	if menu_btn and not menu_btn.mouse_entered.is_connected(play_hover):
		menu_btn.mouse_entered.connect(play_hover)
		
	if back_to_game_btn and not back_to_game_btn.pressed.is_connected(resume_game):
		back_to_game_btn.pressed.connect(resume_game)
	if back_to_game_btn and not back_to_game_btn.mouse_entered.is_connected(play_hover):
		back_to_game_btn.mouse_entered.connect(play_hover)
		
	if confirm_quit_btn and not confirm_quit_btn.pressed.is_connected(_do_quit_to_menu):
		confirm_quit_btn.pressed.connect(_do_quit_to_menu)
	if confirm_quit_btn and not confirm_quit_btn.mouse_entered.is_connected(play_hover):
		confirm_quit_btn.mouse_entered.connect(play_hover)
		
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
		
		# If confirmation modal is open, ESC closes it and returns to game
		if confirm_modal and confirm_modal.visible:
			resume_game()
			get_viewport().set_input_as_handled()
			return
			
		toggle_pause()
		get_viewport().set_input_as_handled()

func toggle_pause():
	var new_state = not get_tree().paused
	get_tree().paused = new_state
	visible = new_state
	
	if confirm_modal:
		confirm_modal.visible = false
		
	if new_state:
		play_sound(click_sound)
		_check_story_mode_pause_effects()

func _check_story_mode_pause_effects():
	var g = _get_global()
	var is_story = g and "is_story_mode" in g and g.is_story_mode
	var op_name = get_real_operator_name()
	
	if subtitle_lbl:
		subtitle_lbl.text = "// ORBITAL INTERCEPTOR STANDBY //"
		subtitle_lbl.add_theme_color_override("font_color", Color(0.85, 0.9, 0.95, 0.85))
	
	if is_story:
		if bottom_dialogue:
			bottom_dialogue.show()
			bottom_dialogue.modulate.a = 0.0
			var tw = create_tween()
			tw.tween_property(bottom_dialogue, "modulate:a", 1.0, 0.15)
			
		if dialogue_badge:
			dialogue_badge.text = "[COMMS LINK]"
			dialogue_badge.add_theme_color_override("font_color", Color(1.0, 0.82, 0.25))
			
		if dialogue_text:
			dialogue_text.text = "Dont leave us [color=#00e5ff]" + op_name + "[/color] we need your help"
			
		play_sound(radio_chime, 1.0)
	else:
		if bottom_dialogue:
			bottom_dialogue.hide()

func _on_menu_button_pressed():
	play_sound(click_sound)
	var g = _get_global()
	var is_story = g and "is_story_mode" in g and g.is_story_mode
	var op_name = get_real_operator_name()
	
	if is_story:
		# Update bottom dialogue with urgent call
		if bottom_dialogue:
			bottom_dialogue.show()
		if dialogue_badge:
			dialogue_badge.text = "[URGENT]"
			dialogue_badge.add_theme_color_override("font_color", Color(1.0, 0.35, 0.35))
		if dialogue_text:
			dialogue_text.text = "Dont leave us [color=#00e5ff]" + op_name + "[/color] we need your help!"
			
		play_sound(dialogue_blip, 1.1)
		
		# Shake bottom dialogue box slightly for urgency
		if bottom_dialogue:
			var orig_pos = bottom_dialogue.position
			var shake_tw = create_tween().set_loops(3)
			shake_tw.tween_property(bottom_dialogue, "position", orig_pos + Vector2(randf_range(-6, 6), randf_range(-3, 3)), 0.04)
			shake_tw.tween_property(bottom_dialogue, "position", orig_pos, 0.04)
	else:
		if bottom_dialogue:
			bottom_dialogue.hide()
			
	# Clean non-spoiler confirmation modal in center
	if confirm_title:
		confirm_title.text = "ABORT MISSION?"
		confirm_title.add_theme_color_override("font_color", Color(1.0, 0.35, 0.35))
	if confirm_text:
		confirm_text.text = "Are you sure you want to return to the main menu?"
		
	if confirm_modal:
		confirm_modal.show()


func resume_game():
	get_tree().paused = false
	visible = false
	if confirm_modal:
		confirm_modal.visible = false
	if bottom_dialogue:
		bottom_dialogue.visible = false
	play_sound(click_sound)

func restart_mission():
	get_tree().paused = false
	visible = false
	if confirm_modal:
		confirm_modal.visible = false
	if bottom_dialogue:
		bottom_dialogue.visible = false
	Engine.time_scale = 1.0
	var g = _get_global()
	if g and "score" in g:
		g.score = 0
	play_sound(click_sound)
	get_tree().reload_current_scene.call_deferred()

func _do_quit_to_menu():
	get_tree().paused = false
	visible = false
	if confirm_modal:
		confirm_modal.visible = false
	if bottom_dialogue:
		bottom_dialogue.visible = false
	Engine.time_scale = 1.0
	var ptm = get_tree().root.get_node_or_null("PhantomThemeManager")
	if ptm and ptm.has_method("deactivate_phantom_mode"):
		ptm.deactivate_phantom_mode(true)
	var g = _get_global()
	if g:
		if "score" in g:
			g.score = 0
	play_sound(click_sound)
	get_tree().change_scene_to_file.call_deferred("res://Scenes/main_menu.tscn")

func quit_to_menu():
	_on_menu_button_pressed()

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

	# Special styling for Return to Game button (Cyan accent)
	if back_to_game_btn:
		var green_style = normal_style.duplicate()
		green_style.border_color = Color(0.2, 0.9, 0.7, 0.9)
		green_style.bg_color = Color(0.04, 0.16, 0.12, 0.9)
		var green_hover = green_style.duplicate()
		green_hover.border_color = Color(0.3, 1.0, 0.8, 1.0)
		green_hover.bg_color = Color(0.08, 0.24, 0.18, 0.95)
		back_to_game_btn.add_theme_stylebox_override("normal", green_style)
		back_to_game_btn.add_theme_stylebox_override("hover", green_hover)
		back_to_game_btn.add_theme_stylebox_override("pressed", green_hover)
		back_to_game_btn.add_theme_stylebox_override("focus", green_hover)
		back_to_game_btn.add_theme_color_override("font_color", Color(0.3, 1.0, 0.8))
		if ui_font:
			back_to_game_btn.add_theme_font_override("font", ui_font)

	# Special styling for Exit to Menu button (Crimson accent)
	if confirm_quit_btn:
		var red_style = normal_style.duplicate()
		red_style.border_color = Color(1.0, 0.35, 0.35, 0.8)
		red_style.bg_color = Color(0.18, 0.05, 0.05, 0.9)
		var red_hover = red_style.duplicate()
		red_hover.border_color = Color(1.0, 0.5, 0.5, 1.0)
		red_hover.bg_color = Color(0.28, 0.08, 0.08, 0.95)
		confirm_quit_btn.add_theme_stylebox_override("normal", red_style)
		confirm_quit_btn.add_theme_stylebox_override("hover", red_hover)
		confirm_quit_btn.add_theme_stylebox_override("pressed", red_hover)
		confirm_quit_btn.add_theme_stylebox_override("focus", red_hover)
		confirm_quit_btn.add_theme_color_override("font_color", Color(1.0, 0.45, 0.45))
		if ui_font:
			confirm_quit_btn.add_theme_font_override("font", ui_font)

	if panel:
		var panel_style = panel.get_theme_stylebox("panel")
		if panel_style and panel_style is StyleBoxFlat:
			var new_panel = panel_style.duplicate() as StyleBoxFlat
			new_panel.border_color = Color(0.9, 0.93, 1.0, 0.75)
			new_panel.shadow_size = 0
			panel.add_theme_stylebox_override("panel", new_panel)
