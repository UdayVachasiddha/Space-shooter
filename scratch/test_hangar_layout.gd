extends Node

func _ready():
	var hangar_scene = load("res://Scenes/hangar.tscn")
	var inst = hangar_scene.instantiate()
	add_child(inst)
	
	# Wait two frames for layout to settle
	await get_tree().process_frame
	await get_tree().process_frame
	
	var main_layout = inst.get_node("MainLayout")
	var left_showcase = inst.get_node("MainLayout/LeftShowcase")
	var vessel_card = inst.get_node("MainLayout/LeftShowcase/VesselCard")
	var right_matrix = inst.get_node("MainLayout/RightMatrix")
	var matrix_card = inst.get_node("MainLayout/RightMatrix/MatrixCard")
	
	print("--- MainLayout ---")
	print("MainLayout size: ", main_layout.size)
	print("--- LeftShowcase ---")
	print("LeftShowcase pos: ", left_showcase.position, " size: ", left_showcase.size)
	print("VesselCard pos: ", vessel_card.position, " size: ", vessel_card.size)
	print("--- RightMatrix ---")
	print("RightMatrix pos: ", right_matrix.position, " size: ", right_matrix.size)
	print("MatrixCard pos: ", matrix_card.position, " size: ", matrix_card.size)
	
	# Also test at 1908x1008 window size
	print("\nSimulating window resize to 1908x1008...")
	DisplayServer.window_set_size(Vector2i(1908, 1008))
	await get_tree().process_frame
	await get_tree().process_frame
	
	print("After resize MainLayout size: ", main_layout.size)
	print("LeftShowcase pos: ", left_showcase.position, " size: ", left_showcase.size)
	print("VesselCard pos: ", vessel_card.position, " size: ", vessel_card.size)
	print("RightMatrix pos: ", right_matrix.position, " size: ", right_matrix.size)
	print("MatrixCard pos: ", matrix_card.position, " size: ", matrix_card.size)
	
	inst.queue_free()
	get_tree().quit(0)
