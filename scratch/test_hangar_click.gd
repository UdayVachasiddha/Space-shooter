extends Node

func _ready():
	var hangar_scene = load("res://Scenes/hangar.tscn")
	var hangar = hangar_scene.instantiate()
	add_child(hangar)
	await get_tree().process_frame
	
	var vbox = hangar.get_node("MainLayout/LeftShowcase/VesselCard/VBox")
	print("VBox children:")
	for c in vbox.get_children():
		if c is Control:
			print(" - ", c.name, " (", c.get_class(), ") rect: ", c.get_global_rect(), " mouse_filter: ", c.mouse_filter)
	
	var btn: Button = hangar.get_node("MainLayout/LeftShowcase/VesselCard/ActionBtn")
	print("ActionBtn rect: ", btn.get_global_rect(), " mouse_filter: ", btn.mouse_filter, " z_index: ", btn.z_index)
	print("VBox rect: ", vbox.get_global_rect(), " mouse_filter: ", vbox.mouse_filter, " z_index: ", vbox.z_index)
	
	# Check the scene tree order:
	print("VesselCard children order:")
	for i in range(hangar.get_node("MainLayout/LeftShowcase/VesselCard").get_child_count()):
		var ch = hangar.get_node("MainLayout/LeftShowcase/VesselCard").get_child(i)
		print("  ", i, ": ", ch.name, " rect: ", ch.get_global_rect())
		
	get_tree().quit()
