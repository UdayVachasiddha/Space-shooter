extends Node

func _ready():
	print("--- TESTING FIXED HANGAR ACTION BUTTON ---")
	Global.equipped_ship = "vanguard"
	var hangar_scene = load("res://Scenes/hangar.tscn")
	var hangar = hangar_scene.instantiate()
	add_child(hangar)
	await get_tree().process_frame
	
	var btn: Button = hangar.get_node_or_null("MainLayout/LeftShowcase/VesselCard/VBox/ActionBtn")
	assert(btn != null, "ActionBtn must be found under VBox")
	print("✓ ActionBtn found at MainLayout/LeftShowcase/VesselCard/VBox/ActionBtn")
	
	# Verify signal connection
	var conns = btn.get_signal_connection_list("pressed")
	print("  Signal connections count: ", conns.size())
	assert(conns.size() >= 1, "Must have pressed signal connection")
	var found_handler = false
	for c in conns:
		print("  -> target: ", c.callable.get_object().name, " method: ", c.callable.get_method())
		if c.callable.get_method() == "_on_action_btn_pressed":
			found_handler = true
	assert(found_handler, "_on_action_btn_pressed must be connected")
	print("✓ _on_action_btn_pressed is properly connected!")
	
	# Verify spacer exists before button
	var vbox = hangar.get_node("MainLayout/LeftShowcase/VesselCard/VBox")
	var spacer = vbox.get_node_or_null("BottomSpacer")
	assert(spacer != null, "BottomSpacer must exist in VBox")
	assert(spacer.size_flags_vertical == Control.SIZE_EXPAND_FILL, "BottomSpacer must expand")
	print("✓ BottomSpacer exists and expands vertically to stick ActionBtn at bottom!")
	
	# Switch to Phantom
	hangar._on_next_btn_pressed()
	print("Current ship: ", hangar.current_ship_id)
	print("Btn text: ", btn.text)
	print("Btn disabled: ", btn.disabled)
	
	# Test pressing it
	var equipped_before = Global.equipped_ship
	print("Equipped before press: ", equipped_before)
	btn.emit_signal("pressed")
	print("Equipped after press: ", Global.equipped_ship)
	assert(Global.equipped_ship == hangar.current_ship_id, "Equipping current ship must succeed")
	print("✓ Pressing ActionBtn successfully equips: ", Global.equipped_ship)
	
	print("\nALL HANGAR ACTION BUTTON TESTS PASSED!")
	get_tree().quit()
