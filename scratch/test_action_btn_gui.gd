extends Node

func _ready():
	var hangar_scene = load("res://Scenes/hangar.tscn")
	var hangar = hangar_scene.instantiate()
	add_child(hangar)
	await get_tree().process_frame
	
	# Select phantom (unlocked)
	hangar._on_next_btn_pressed()
	
	var btn: Button = hangar.get_node("MainLayout/LeftShowcase/VesselCard/ActionBtn")
	print("Current ship: ", hangar.current_ship_id)
	print("Btn text: ", btn.text)
	print("Btn disabled: ", btn.disabled)
	print("Btn visible: ", btn.is_visible_in_tree())
	print("Btn global_rect: ", btn.get_global_rect())
	
	# Try sending GUI input directly to button
	var ev_press = InputEventMouseButton.new()
	ev_press.button_index = MOUSE_BUTTON_LEFT
	ev_press.pressed = true
	ev_press.position = btn.size / 2
	
	var ev_release = InputEventMouseButton.new()
	ev_release.button_index = MOUSE_BUTTON_LEFT
	ev_release.pressed = false
	ev_release.position = btn.size / 2
	
	print("Equipped before GUI input: ", Global.equipped_ship)
	btn._gui_input(ev_press)
	btn._gui_input(ev_release)
	print("Equipped after GUI input: ", Global.equipped_ship)
	
	get_tree().quit()
