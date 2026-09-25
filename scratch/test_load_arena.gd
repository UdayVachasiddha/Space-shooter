extends Node

func _ready():
	print("Loading arena_level scene...")
	# Setup mock players
	MultiplayerManager.players.clear()
	MultiplayerManager.players[1] = {
		"peer_id": 1,
		"callsign": "HostRed",
		"ship_id": "vanguard",
		"skin_id": "red",
		"team": "red",
		"is_ready": true,
		"is_host": true
	}
	MultiplayerManager.players[2] = {
		"peer_id": 2,
		"callsign": "WingBlue",
		"ship_id": "phantom",
		"skin_id": "blue",
		"team": "blue",
		"is_ready": true,
		"is_host": false
	}
	MultiplayerManager.match_settings["game_mode"] = "keep_the_flag"
	MultiplayerManager.match_settings["sector"] = 1
	MultiplayerManager.match_settings["flag_hold_time"] = 40
	
	var scene = load("res://Scenes/Multiplayer/arena_level.tscn")
	assert(scene != null, "Failed to load arena_level.tscn")
	var inst = scene.instantiate()
	add_child(inst)
	print("✓ arena_level.tscn instantiated successfully!")
	
	# Verify flag and players
	var players = get_tree().get_nodes_in_group("multiplayer_players")
	print("  Multiplayer players spawned: %d" % players.size())
	assert(players.size() == 2, "Expected 2 players spawned")
	assert(inst.flag_instance != null, "Expected flag_instance spawned in Keep the Flag mode")
	
	inst.queue_free()
	MultiplayerManager.disconnect_game()
	print("✓ All Arena Level initialization tests passed!")
	get_tree().quit(0)
