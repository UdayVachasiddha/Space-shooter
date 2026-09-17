extends Node

func _ready():
	print("--- DIAGNOSING HANGAR ACTION BUTTON ---")
	var hangar_scene = load("res://Scenes/hangar.tscn")
	var hangar = hangar_scene.instantiate()
	add_child(hangar)
	
	# Give it a frame
	await get_tree().process_frame
	
	var btn: Button = hangar.get_node_or_null("MainLayout/LeftShowcase/VesselCard/ActionBtn")
	print("Button found: ", btn != null)
	if btn:
		print("Button text: ", btn.text)
		print("Button disabled: ", btn.disabled)
		print("Button mouse_filter: ", btn.mouse_filter)
		print("Button visible: ", btn.visible)
		print("Button parent: ", btn.get_parent().name)
		print("Button size: ", btn.size)
		print("Button position: ", btn.position)
		print("Button global_position: ", btn.global_position)
		print("VBox size: ", hangar.get_node("MainLayout/LeftShowcase/VesselCard/VBox").size)
		print("VesselCard size: ", hangar.get_node("MainLayout/LeftShowcase/VesselCard").size)
		
		# Check signals
		var conns = btn.get_signal_connection_list("pressed")
		print("Pressed connections: ", conns.size())
		for c in conns:
			print("  -> target: ", c.callable.get_object(), " method: ", c.callable.get_method())
			
		# Check next ship (phantom or titan)
		hangar._on_next_btn_pressed()
		print("After next ship (Phantom):")
		print("  current_ship_id: ", hangar.current_ship_id)
		print("  btn text: ", btn.text)
		print("  btn disabled: ", btn.disabled)
		
		# Test pressing it
		var equipped_before = Global.equipped_ship
		print("Equipped before press: ", equipped_before)
		btn.emit_signal("pressed")
		print("Equipped after press: ", Global.equipped_ship)
		
		# Next ship to Titan
		hangar._on_next_btn_pressed()
		print("After next ship (Titan):")
		print("  current_ship_id: ", hangar.current_ship_id)
		print("  btn text: ", btn.text)
		print("  btn disabled: ", btn.disabled)
		btn.emit_signal("pressed")
		print("Equipped after Titan press: ", Global.equipped_ship)

	get_tree().quit()
