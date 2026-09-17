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

	# Test 2: Click exit button in settings
	print("Simulating SettingsQuitBtn press...")
	quit_btn.emit_signal("pressed")
	
	# Wait for close tween (0.15s + margin)
	await get_tree().create_timer(0.25).timeout
	
	print("Settings modal visible after exit click:", settings_modal.visible)
	assert(settings_modal.visible == false, "Settings modal should be hidden after exit clicked")
	
	# Test 3: Ensure scene tree is still alive and main menu is intact
	assert(is_instance_valid(menu), "MainMenu instance should still be alive")
	print("Scene tree is alive and running!")
	
	print("--- TEST PASSED SUCCESSFULLY ---")
	get_tree().quit(0)
