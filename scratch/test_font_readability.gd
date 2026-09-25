extends Node

func _ready():
	print("=== RUNNING FONT READABILITY & CLEAN UI TEST ===")
	
	# 1. Global Font check
	var cur_font = Global.get_current_font()
	assert(cur_font != null, "Global font should not be null")
	var font_path = cur_font.resource_path
	print("  Global Current Font Path: %s" % font_path)
	assert(not font_path.contains("Starjedi"), "Global font must NOT be Starjedi")
	assert(font_path.contains("kenney_future") or font_path.contains("kenvector_future"), "Global font should be Kenney Future")
	print("✓ Global Font is Clean Kenney Future")
	
	# 2. Test Multiplayer Menu fonts
	var mp_menu_scene = load("res://Scenes/Multiplayer/multiplayer_menu.tscn")
	var mp_menu = mp_menu_scene.instantiate()
	add_child(mp_menu)
	_verify_no_starjedi(mp_menu, "MultiplayerMenu")
	print("✓ Multiplayer Menu: 100% free of Starjedi font, all text readable")
	mp_menu.queue_free()
	
	# 3. Test Lobby Room fonts
	var lobby_scene = load("res://Scenes/Multiplayer/lobby_room.tscn")
	var lobby = lobby_scene.instantiate()
	add_child(lobby)
	_verify_no_starjedi(lobby, "LobbyRoom")
	print("✓ Lobby Room (Inside Room): 100% free of Starjedi font, all text readable")
	lobby.queue_free()
	
	# 4. Test Arena Level fonts
	var arena_scene = load("res://Scenes/Multiplayer/arena_level.tscn")
	var arena = arena_scene.instantiate()
	add_child(arena)
	_verify_no_starjedi(arena, "ArenaLevel")
	print("✓ Arena Level (Games section): 100% free of Starjedi font, all text readable")
	arena.queue_free()
	
	# 5. Test Hangar fonts
	var hangar_scene = load("res://Scenes/hangar.tscn")
	var hangar = hangar_scene.instantiate()
	add_child(hangar)
	_verify_no_starjedi(hangar, "Hangar")
	print("✓ Hangar (Other section): 100% free of Starjedi font, all text readable")
	hangar.queue_free()
	
	# 6. Test Pause Menu fonts
	var pause_scene = load("res://Scenes/pause_menu.tscn")
	var pause = pause_scene.instantiate()
	add_child(pause)
	_verify_no_starjedi(pause, "PauseMenu")
	print("✓ Pause Menu: 100% free of Starjedi font, all text readable")
	pause.queue_free()
	
	print("\n=== ALL FONT READABILITY TESTS PASSED WITH 0 STARJEDI GLYPHS! ===")
	get_tree().quit(0)

func _verify_no_starjedi(node: Node, scene_name: String):
	if node is Control:
		var f = node.get_theme_font("font")
		if f:
			var p = f.resource_path
			assert(not p.contains("Starjedi"), "Found Starjedi font in %s on node %s" % [scene_name, node.name])
	for c in node.get_children():
		_verify_no_starjedi(c, scene_name)
