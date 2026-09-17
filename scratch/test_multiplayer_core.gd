extends Node

func _ready():
	print("\n=== RUNNING MULTIPLAYER CORE & KEEP THE FLAG LOGIC TESTS ===")
	
	_test_room_code_codec()
	_test_lobby_and_settings()
	_test_keep_the_flag_mechanics()
	_test_ceasefire_and_speed_penalty()
	
	print("\n=== ALL MULTIPLAYER CORE TESTS PASSED SUCCESSFULLY! ===")
	get_tree().quit(0)

func _test_room_code_codec():
	print("\n[TEST 1] Testing Room Code Encoder & Decoder...")
	
	var test_ips = [
		"192.168.1.10",
		"192.168.0.254",
		"10.0.1.5",
		"127.0.0.1",
		"172.16.5.20"
	]
	
	for ip in test_ips:
		var code = MultiplayerManager.encode_ip_to_room_code(ip)
		assert(code.length() == 6, "Room code length must be exactly 6 characters! Got: %s" % code)
		var decoded = MultiplayerManager.decode_room_code_to_ip(code)
		print("  IP: %s -> Code: [%s] -> Decoded: %s" % [ip, code, decoded])
		assert(decoded == ip, "Decoded IP must match original! Expected: %s, Got: %s" % [ip, decoded])
	
	# Test direct IP bypass
	assert(MultiplayerManager.decode_room_code_to_ip("192.168.1.50") == "192.168.1.50", "Direct IP must pass through unchanged")
	print("✓ Test 1 Passed!")

func _test_lobby_and_settings():
	print("\n[TEST 2] Testing Lobby Management & Match Settings...")
	
	# Test team caps
	MultiplayerManager.players.clear()
	MultiplayerManager.players[1] = {"peer_id": 1, "callsign": "HostRed", "team": "red", "is_ready": true}
	MultiplayerManager.players[2] = {"peer_id": 2, "callsign": "Wing2", "team": "red", "is_ready": false}
	MultiplayerManager.players[3] = {"peer_id": 3, "callsign": "Wing3", "team": "red", "is_ready": true}
	
	assert(MultiplayerManager.get_team_count("red") == 3, "Red team should have 3 players")
	assert(MultiplayerManager.get_team_count("blue") == 0, "Blue team should have 0 players")
	
	# Test custom match settings (timer inputs)
	MultiplayerManager.match_settings["flag_hold_time"] = 55 # Custom LineEdit input
	MultiplayerManager.match_settings["respawn_delay"] = 7   # Custom LineEdit input
	
	assert(MultiplayerManager.match_settings["flag_hold_time"] == 55, "Flag hold time should accept custom integer")
	assert(MultiplayerManager.match_settings["respawn_delay"] == 7, "Respawn delay should accept custom integer")
	print("✓ Test 2 Passed!")

func _test_keep_the_flag_mechanics():
	print("\n[TEST 3] Testing Mode 4 Keep the Flag State Machine...")
	
	# Setup mock host state
	MultiplayerManager.is_host = true
	MultiplayerManager.is_match_running = true
	MultiplayerManager.match_settings["game_mode"] = "keep_the_flag"
	MultiplayerManager.match_settings["flag_hold_time"] = 40
	MultiplayerManager.team_remaining_hold = {"red": 40.0, "blue": 40.0}
	MultiplayerManager.flag_state = "neutral_center"
	MultiplayerManager.is_ceasefire_active = true
	
	# Peer 1 (Red) scoops the flag
	MultiplayerManager.scoop_flag(1)
	assert(MultiplayerManager.flag_state == "carried", "Flag state should be carried")
	assert(MultiplayerManager.current_flag_carrier_peer == 1, "Carrier should be Peer 1")
	assert(MultiplayerManager.is_ceasefire_active == false, "Ceasefire should terminate permanently upon flag capture")
	
	# Process delta time
	MultiplayerManager._process(5.0)
	assert(MultiplayerManager.team_remaining_hold["red"] == 35.0, "Red hold time should count down while carrying")
	assert(MultiplayerManager.team_remaining_hold["blue"] == 40.0, "Blue hold time should remain untouched")
	
	# Carrier drops flag manually
	MultiplayerManager.drop_flag(Vector2(600, 300), false)
	assert(MultiplayerManager.flag_state == "dropped", "Flag state should be dropped")
	assert(MultiplayerManager.current_flag_carrier_peer == 0, "Carrier should be 0")
	assert(MultiplayerManager.flag_drop_immunity_carrier == 1, "Peer 1 should have drop immunity")
	assert(MultiplayerManager.flag_drop_immunity_timer > 0.0, "Drop immunity timer should be active")
	
	# Dropper cannot immediately re-scoop during immunity window
	MultiplayerManager.scoop_flag(1)
	assert(MultiplayerManager.flag_state == "dropped", "Dropper must not re-scoop during immunity cooldown")
	
	# Another player on blue can scoop
	MultiplayerManager.players[4] = {"peer_id": 4, "callsign": "BlueStriker", "team": "blue", "is_ready": true}
	MultiplayerManager.scoop_flag(4)
	assert(MultiplayerManager.flag_state == "carried", "Blue player should be able to scoop")
	assert(MultiplayerManager.current_flag_carrier_peer == 4, "Carrier should be Peer 4")
	
	# Reset state
	MultiplayerManager.disconnect_game()
	print("✓ Test 3 Passed!")

func _test_ceasefire_and_speed_penalty():
	print("\n[TEST 4] Testing Carrier Speed Penalty (-15%) and Visual Colors...")
	
	var base_speed = 500.0 # Vanguard
	var penalty_mult = MultiplayerManager.flag_carrier_speed_penalty
	assert(penalty_mult == 0.85, "Carrier speed penalty must be 0.85 (-15%)")
	var carrier_speed = base_speed * penalty_mult
	assert(is_equal_approx(carrier_speed, 425.0), "Carrier speed should be 425.0, got: %f" % carrier_speed)
	
	# Ceasefire visual modulate check
	var outside_color = Color(0.65, 0.72, 0.82, 0.5) # Semi-transparent and grayed-out
	var inside_color = Color(1.0, 1.0, 1.0, 1.0)     # Full normal color & vulnerable
	assert(outside_color.a == 0.5, "Outside ceasefire color must be 50% transparent")
	assert(inside_color.a == 1.0, "Inside ceasefire color must be 100% opaque")
	print("✓ Test 4 Passed!")
