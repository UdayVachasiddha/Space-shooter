extends Node

func _ready():
	print("--- TESTING MAIN MENU EXIT BUTTON ---")
	var menu_scene = load("res://Scenes/main_menu.tscn")
	assert(menu_scene != null, "main_menu.tscn must load")
	var menu = menu_scene.instantiate()
	add_child(menu)
	await get_tree().process_frame

	var quit_btn = menu.get_node_or_null("BottomBar/QuitBtn") as Button
	assert(quit_btn != null, "BottomBar/QuitBtn must exist")
	assert(quit_btn.text == "EXIT", "QuitBtn text must be 'EXIT'!")
	assert(quit_btn.visible == true, "QuitBtn must be visible!")
	print("  ✓ BottomBar/QuitBtn confirmed with text: ", quit_btn.text)
	
	menu.queue_free()
	print("--- MAIN MENU EXIT BUTTON TEST PASSED 100% ---")
	get_tree().quit(0)
