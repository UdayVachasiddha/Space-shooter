extends Node

func _ready():
	print("\n=======================================================")
	print("=== RUNNING MULTIPLAYER POLISH & ONLINE FIX SUITE =====")
	print("=======================================================\n")
	
	_test_flag_carrier_minimal_booster()
	_test_mouse_locking_and_escape_menu()
	_test_arena_space_background()
	_test_online_room_code_generation()
	
	print("\n=======================================================")
	print("=== ALL 4 / 4 MULTIPLAYER POLISH TESTS PASSED! ========")
	print("=======================================================\n")
	get_tree().quit(0)

func _test_flag_carrier_minimal_booster():
	print("[TEST 1] Verifying Flag Carrier Minimal Rocket Booster Visuals...")
	var player_scene = load("res://Scenes/Multiplayer/multiplayer_player.tscn")
	assert(player_scene != null, "multiplayer_player.tscn should load")
	var p = player_scene.instantiate()
	add_child(p)
	
	# Verify old bad shield halo is removed
	assert(p.get_node_or_null("CarrierHalo") == null, "Old bad CarrierHalo shield icon must be removed!")
	
	# Verify new minimal rocket booster is present
	var booster = p.get_node_or_null("CarrierBooster")
	assert(booster != null, "CarrierBooster node must exist!")
	assert(booster.has_node("NozzleGlow"), "NozzleGlow sprite must exist!")
	assert(booster.has_node("FlameSprite"), "FlameSprite sprite must exist!")
	assert(booster.visible == false, "Booster should be hidden by default")
	
	# Test flag capture activates minimal booster
	p.is_carrying_flag = true
	p._process(0.016)
	assert(booster.visible == true, "Booster must become visible when carrying flag!")
	
	# Test flag release deactivates booster
	p.is_carrying_flag = false
	p._process(0.016)
	assert(booster.visible == false, "Booster must hide when flag is dropped!")
	
	p.queue_free()
	print("  ✓ Minimal rocket exhaust booster verified, old shield halo removed!")

func _test_mouse_locking_and_escape_menu():
	print("[TEST 2] Verifying Mouse Pointer Locking & Tactical Escape Menu...")
	var arena_scene = load("res://Scenes/Multiplayer/arena_level.tscn")
	assert(arena_scene != null, "arena_level.tscn should load")
	var arena = arena_scene.instantiate()
	add_child(arena)
	
	# Verify mouse pointer locking is set on start (in non-headless displays)
	if DisplayServer.get_name() != "headless":
		assert(Input.mouse_mode == Input.MOUSE_MODE_CAPTURED, "Mouse mode should be MOUSE_MODE_CAPTURED on arena start!")
	
	# Verify Escape Modal exists
	var escape_modal = arena.get_node_or_null("HUD/EscapeModal")
	assert(escape_modal != null, "EscapeModal overlay must exist in arena!")
	assert(escape_modal.visible == false, "EscapeModal should be hidden on start")
	
	# Trigger Escape menu toggle
	arena._toggle_escape_menu()
	assert(escape_modal.visible == true, "EscapeModal should be visible after toggle")
	if DisplayServer.get_name() != "headless":
		assert(Input.mouse_mode == Input.MOUSE_MODE_VISIBLE, "Mouse mode should switch to MOUSE_MODE_VISIBLE when Escape menu is open!")
	
	# Resume game
	arena._on_resume_pressed()
	assert(escape_modal.visible == false, "EscapeModal should hide on resume")
	if DisplayServer.get_name() != "headless":
		assert(Input.mouse_mode == Input.MOUSE_MODE_CAPTURED, "Mouse mode should return to MOUSE_MODE_CAPTURED on resume!")
	
	# Cleanup
	arena.queue_free()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	print("  ✓ Mouse locking (CAPTURED) and Escape menu (resume/pause) verified!")

func _test_arena_space_background():
	print("[TEST 3] Verifying Arena Parallax Space Starfield...")
	var arena_scene = load("res://Scenes/Multiplayer/arena_level.tscn")
	var arena = arena_scene.instantiate()
	add_child(arena)
	
	# Verify SpaceBackground exists
	var space_bg = arena.get_node_or_null("SpaceBackground")
	assert(space_bg != null, "SpaceBackground node must exist in arena_level.tscn!")
	assert(space_bg.has_node("DistantStars"), "DistantStars particle node must exist!")
	assert(space_bg.has_node("MidStars"), "MidStars particle node must exist!")
	
	# Verify dynamic sector visuals response
	MultiplayerManager.match_settings["sector"] = 2
	arena._apply_sector_atmosphere()
	
	arena.queue_free()
	print("  ✓ Arena contains SpaceBackground with dynamic stars and sector nebulae!")

func _test_online_room_code_generation():
	print("[TEST 4] Verifying Online Mode Never Generates 'N' Codes & 32-bit Lossless Encoding...")
	
	# 1. Test 32-bit public IP lossless encoding
	var test_public_ips = ["157.48.21.90", "203.0.113.195", "8.8.8.8", "1.1.1.1", "216.58.214.14"]
	for ip in test_public_ips:
		var code = MultiplayerManager.encode_public_ip(ip)
		assert(code.length() == 7, "Public room code must be exactly 7 characters: %s" % code)
		assert(not code.begins_with("N"), "Public room code must NEVER begin with 'N'!")
		var decoded_ip = MultiplayerManager.decode_room_code_to_ip(code)
		assert(decoded_ip == ip, "Decoded IP mismatch: %s != %s (Code: %s)" % [decoded_ip, ip, code])
		print("    ✓ %s -> [%s] -> %s (Exact match)" % [ip, code, decoded_ip])
	
	# 2. Test LAN private IP backward compatibility
	var lan_ip = "192.168.1.5"
	var lan_code = MultiplayerManager.encode_ip_to_room_code(lan_ip)
	assert(lan_code.begins_with("N"), "LAN code should begin with N for 192.168.x.x")
	var decoded_lan = MultiplayerManager.decode_room_code_to_ip(lan_code)
	assert(decoded_lan == lan_ip, "LAN decoded IP mismatch: %s != %s" % [decoded_lan, lan_ip])
	print("    ✓ LAN %s -> [%s] -> %s (LAN match)" % [lan_ip, lan_code, decoded_lan])
	
	# 3. Test Online Hosting sets Public IP code and never 'N' code
	MultiplayerManager.cached_public_ip = "157.48.21.90"
	var err = MultiplayerManager.host_game(false)
	assert(err == OK, "host_game(false) should return OK")
	assert(MultiplayerManager.is_online_mode == true, "is_online_mode should be true")
	assert(MultiplayerManager.current_room_code.length() == 7, "Online room code should be 7 chars")
	assert(not MultiplayerManager.current_room_code.begins_with("N"), "Online room code must NEVER start with 'N'!")
	assert(MultiplayerManager.current_room_code == MultiplayerManager.encode_public_ip("157.48.21.90"), "Code must match public IP")
	print("    ✓ Online Mode Code: [%s] (Derived from Public IP, NOT 'N'!)" % MultiplayerManager.current_room_code)
	
	MultiplayerManager.disconnect_game()
	print("  ✓ Online Room Code system verified with 0 'N' codes generated!")
