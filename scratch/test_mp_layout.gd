extends Node

func _ready():
	var mp_scene = load("res://Scenes/Multiplayer/multiplayer_menu.tscn")
	var inst = mp_scene.instantiate()
	add_child(inst)
	
	await get_tree().process_frame
	await get_tree().process_frame
	
	var vbox = inst.get_node("VBox")
	var split_cards = inst.get_node("VBox/SplitCards")
	var lan_card = inst.get_node("VBox/SplitCards/LANCard")
	var online_card = inst.get_node("VBox/SplitCards/OnlineCard")
	var bottom_bar = inst.get_node("VBox/BottomBar")
	
	print("--- MultiplayerMenu at default 1280x720 ---")
	print("VBox size: ", vbox.size)
	print("SplitCards size: ", split_cards.size)
	print("LANCard size: ", lan_card.size)
	print("OnlineCard size: ", online_card.size)
	print("BottomBar size: ", bottom_bar.size)
	
	# Test at 1908x1008
	print("\n--- Simulating 1908x1008 ---")
	DisplayServer.window_set_size(Vector2i(1908, 1008))
	await get_tree().process_frame
	await get_tree().process_frame
	
	print("Window size: ", DisplayServer.window_get_size())
	print("Viewport size: ", inst.get_viewport_rect().size)
	print("VBox pos: ", vbox.position, " size: ", vbox.size)
	print("SplitCards pos: ", split_cards.position, " size: ", split_cards.size)
	print("LANCard pos: ", lan_card.position, " size: ", lan_card.size)
	print("OnlineCard pos: ", online_card.position, " size: ", online_card.size)
	
	inst.queue_free()
	get_tree().quit(0)
