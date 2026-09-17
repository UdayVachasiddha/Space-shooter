extends Node

func _ready():
	print("--- TESTING SETTINGS EXIT BUTTON BEHAVIOR ---")
	var menu_scene = preload("res://Scenes/main_menu.tscn")
	var menu = menu_scene.instantiate()
	add_child(menu)
	await get_tree().process_frame

	var settings_modal = menu.get_node("SettingsModal")
	assert(settings_modal != null, "SettingsModal should exist")
	var quit_btn = menu.get_node("SettingsModal/Panel/VBoxContainer/SettingsQuitBtn")
	assert(quit_btn != null, "SettingsQuitBtn should exist")
	var back_btn = menu.get_node("SettingsModal/Panel/VBoxContainer/HeaderRow/SettingsBackBtn")
	assert(back_btn != null, "SettingsBackBtn should exist")

	# Test 1: Open settings modal
	menu._on_settings_btn_pressed()
	await get_tree().process_frame
	print("Settings modal visible:", settings_modal.visible)
	assert(settings_modal.visible == true, "Settings modal should be visible after open")

	# Test 2: Verify SettingsQuitBtn handler quits game
	print("Verifying SettingsQuitBtn connection and logic...")
	assert(quit_btn.is_connected("pressed", menu._on_settings_quit_btn_pressed), "SettingsQuitBtn should be connected to _on_settings_quit_btn_pressed")
	
	print("--- TEST PASSED SUCCESSFULLY ---")
	get_tree().quit(0)
