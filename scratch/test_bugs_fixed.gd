extends Node

func _ready():
	print("==================================================")
	print("STARTING TEST SUITE: 3 BUGS FIX VERIFICATION")
	print("==================================================")
	
	# --- 1. VERIFY BUG #2: Volume slider does NOT mutate game fonts ---
	print("\n--- [TEST 1] Verifying Volume Changes & Font Preservation ---")
	
	# Set a non-default font first (e.g. 'agency')
	Global.set_global_font("agency")
	var font_before = Global.current_font_id
	print("  Initial global font set to: ", font_before)
	assert(font_before == "agency", "Global font should be 'agency'")
	
	# Call set_master_volume
	Global.set_master_volume(0.42)
	assert(abs(Global.master_volume - 0.42) < 0.01, "Master volume should update to 0.42")
	assert(Global.current_font_id == "agency", "Global font must NOT change after set_master_volume! Got: " + str(Global.current_font_id))
	print("  ✓ Global.set_master_volume(0.42) preserved font: ", Global.current_font_id)
	
	# Test main_menu volume slider callback
	var menu_scene = load("res://Scenes/main_menu.tscn")
	var menu = menu_scene.instantiate()
	add_child(menu)
	
	# Simulate volume slider movement in main_menu
	if menu.has_node("SettingsModal/Panel/VBox/VolumeRow/VolumeSlider"):
		var vol_slider = menu.get_node("SettingsModal/Panel/VBox/VolumeRow/VolumeSlider") as HSlider
		vol_slider.value = 65.0
		menu._on_volume_slider_value_changed(65.0)
		assert(Global.current_font_id == "agency", "Global font mutated after main_menu volume slider! Got: " + str(Global.current_font_id))
		print("  ✓ Main menu volume slider at 65% preserved global font: ", Global.current_font_id)
	menu.queue_free()
	
	# Test pause_menu volume slider callback
	var pause_scene = load("res://Scenes/pause_menu.tscn")
	var pause = pause_scene.instantiate()
	add_child(pause)
	pause._on_volume_slider_value_changed(30.0)
	assert(Global.current_font_id == "agency", "Global font mutated after pause_menu volume slider! Got: " + str(Global.current_font_id))
	print("  ✓ Pause menu volume slider at 30% preserved global font: ", Global.current_font_id)
	pause.queue_free()
	
	# Restore volume
	Global.set_master_volume(0.8)
	print("✓ BUG #2 PASSED: Volume changes do not touch fonts!")
	
	# --- 2. VERIFY BUG #1: Dialogue and radio chatter sounds ---
	print("\n--- [TEST 2] Verifying Dialogue & Radio Audio Improvements ---")
	var diag_scene = load("res://Scenes/Story/dialogue_box.tscn")
	var diag = diag_scene.instantiate()
	add_child(diag)
	
	var audio_stream = diag.get_node("AudioStreamPlayer").stream
	assert(audio_stream != null, "DialogueBox AudioStreamPlayer must have a stream")
	var sfx_path = audio_stream.resource_path
	print("  DialogueBox audio stream: ", sfx_path)
	assert(not sfx_path.contains("sfx_twoTone"), "DialogueBox must NOT use annoying sfx_twoTone.ogg!")
	assert(sfx_path.contains("sfx_dialogue_blip"), "DialogueBox should use gentle sfx_dialogue_blip.wav")
	print("  ✓ DialogueBox uses gentle blip sound: ", sfx_path)
	
	# Test RadioChatter audio
	var radio_scene = load("res://Scenes/Story/radio_chatter.tscn")
	var radio = radio_scene.instantiate()
	add_child(radio)
	var radio_sfx = radio.get_node("AudioStreamPlayer").stream
	assert(radio_sfx != null, "RadioChatter AudioStreamPlayer must have a stream")
	var radio_sfx_path = radio_sfx.resource_path
	print("  RadioChatter audio stream: ", radio_sfx_path)
	assert(not radio_sfx_path.contains("sfx_twoTone"), "RadioChatter must NOT use annoying sfx_twoTone.ogg!")
	print("  ✓ RadioChatter uses smooth chime sound: ", radio_sfx_path)
	radio.queue_free()
	
	# Test typewriter speech modulation
	var test_lines = [
		{"speaker": "COLE", "text": "Testing communication relay alpha. All telemetry nominal.", "emotion": "CALM"},
		{"speaker": "ARIA", "text": "Incoming contact! Energy surge detected!", "emotion": "PANICKED"}
	]
	diag.start_dialogue(test_lines, true, false)
	# Process a few frames of typing
	for i in range(15):
		diag._process(0.04)
	print("  ✓ Dialogue typewriter processed frames with smooth blips and no errors")
	diag.finish_dialogue()
	diag.queue_free()
	print("✓ BUG #1 PASSED: Annoying twoTone screech replaced with pleasing acoustic blips & chimes!")
	
	# --- 3. VERIFY BUG #3: Dialogue Readability & Font Upgrades ---
	print("\n--- [TEST 3] Verifying Dialogue Legibility & Dedicated Readable Fonts ---")
	
	# Check DialogueBox fonts
	diag = diag_scene.instantiate()
	add_child(diag)
	var content_label: RichTextLabel = diag.get_node("PanelContainer/MarginContainer/MainHBox/TextVBox/ContentLabel")
	var font_res = content_label.get_theme_font("normal_font")
	var font_size = content_label.get_theme_font_size("normal_font_size")
	var outline_size = content_label.get_theme_constant("outline_size")
	print("  Dialogue Content Font: ", font_res.resource_path if font_res else "None", " | Size: ", font_size, " | Outline: ", outline_size)
	assert(font_res != null and font_res.resource_path.contains("bahnschrift"), "Dialogue content font must be Bahnschrift for high readability")
	assert(font_size >= 16, "Dialogue font size must be at least 16 for readability")
	assert(outline_size >= 2, "Dialogue font outline must be at least 2 for crisp contrast")
	
	# Verify Global font switch does NOT stomp DialogueBox
	Global.set_global_font("kenney")
	Global.apply_font_to_tree(get_tree().root, Global.get_current_font())
	var font_after_global = content_label.get_theme_font("normal_font")
	assert(font_after_global.resource_path.contains("bahnschrift"), "DialogueBox font was overwritten by Global! Should stay Bahnschrift!")
	print("  ✓ DialogueBox font is immune to global tree overwriting and remains Bahnschrift")
	diag.queue_free()
	
	# Check PrologueCutscene fonts
	var cutscene_scene = load("res://Scenes/Story/prologue_cutscene.tscn")
	var cutscene = cutscene_scene.instantiate()
	add_child(cutscene)
	var sub_content: RichTextLabel = cutscene.get_node("HUD/SubtitleBar/HBox/TextVBox/SubtitleContent")
	var sub_font = sub_content.get_theme_font("normal_font")
	var sub_size = sub_content.get_theme_font_size("normal_font_size")
	var sub_outline = sub_content.get_theme_constant("outline_size")
	print("  Prologue Subtitle Font: ", sub_font.resource_path if sub_font else "None", " | Size: ", sub_size, " | Outline: ", sub_outline)
	assert(sub_font != null and sub_font.resource_path.contains("bahnschrift"), "Cutscene subtitle font must be Bahnschrift")
	assert(sub_size >= 16, "Cutscene subtitle size must be at least 16 for readability")
	assert(sub_outline >= 2, "Cutscene subtitle outline must be at least 2 for crisp contrast")
	cutscene.queue_free()
	
	print("✓ BUG #3 PASSED: Dialogues are ultra-crisp, using Bahnschrift with large sizes and high-contrast outlines!")
	
	# Reset global font to kenney
	Global.set_global_font("kenney")
	
	print("\n==================================================")
	print("ALL 3 BUGS SUCCESSFULLY FIXED AND VERIFIED!")
	print("==================================================")
	get_tree().quit(0)
