extends Node

func _ready():
	print("\n=======================================================")
	print("=== RUNNING PILLAR 4 MULTIPLAYER COMPLETE TEST SUITE ==")
	print("=======================================================\n")
	
	_test_main_menu_integration()
	_test_lan_and_online_choice()
	_test_lobby_and_settings()
	_test_mode_4_keep_the_flag_complete()
	_test_arena_and_player_mechanics()
	
	print("\n=======================================================")
	print("=== ALL 5 / 5 MULTIPLAYER TEST PHASES PASSED! =========")
	print("=======================================================\n")
	get_tree().quit(0)

func _test_main_menu_integration():
	print("[PHASE 1] Verifying Main Menu Mode Selector & Navigation...")
	Global.set_last_selected_mode("endless")
	var menu_scene = load("res://Scenes/main_menu.tscn")
	assert(menu_scene != null, "Failed to load main_menu.tscn")
	var menu = menu_scene.instantiate()
	add_child(menu)
	
	assert(menu.current_mode == "endless", "Default mode should be endless")
	
	# Open popup
	menu._on_mode_btn_pressed()
	assert(menu.mode_popup != null and menu.mode_popup.visible, "Mode popup should open")
	
	# Select story mode
	menu._select_game_mode("story")
	assert(menu.current_mode == "story", "Current mode should switch to story")
	assert(menu.mode_btn.text == "STORY MODE", "Mode button should display STORY MODE")
	
	# Select multiplayer mode
	menu._select_game_mode("multiplayer")
	assert(menu.current_mode == "multiplayer", "Current mode should switch to multiplayer")
	assert(menu.mode_btn.text in ["MULTIPLAYER", "MULTIPLAYER SQUAD"], "Mode button should display MULTIPLAYER")
	assert(menu.multiplayer_menu_scene != null, "multiplayer_menu_scene must be preloaded")
	
	# Select endless mode
	menu._select_game_mode("endless")
	assert(menu.current_mode == "endless", "Current mode should switch back to endless")
	
	menu.queue_free()
	print("✓ Phase 1 Passed!")

func _test_lan_and_online_choice():
	print("\n[PHASE 2] Verifying Dual Network Architecture (LAN Radar + Online 6/7-char Code)...")
	
	# Test Local LAN Host
	var host_lan_err = MultiplayerManager.host_game(true, "Viper Wing")
	assert(host_lan_err == OK, "Host LAN should return OK")
	assert(MultiplayerManager.is_host == true, "Host flag should be true")
	assert(MultiplayerManager.is_online_mode == false, "Online mode flag should be false for LAN")
	assert(MultiplayerManager.players.has(1), "Host should be registered as Peer 1")
	assert(LANDiscovery.is_broadcasting == true, "LAN Discovery beacon must be broadcasting")
	
	# Test Online Code Host
	MultiplayerManager.disconnect_game()
	var host_online_err = MultiplayerManager.host_game(false)
	assert(host_online_err == OK, "Host Online should return OK")
	assert(MultiplayerManager.is_online_mode == true, "Online mode flag should be true")
	var code = MultiplayerManager.current_room_code
	assert(code.length() >= 6 and code.length() <= 7, "Room code must be 6 or 7 characters! Got: %s" % code)
	assert(not code.begins_with("N"), "Online code must never begin with N!")
	print("  Generated Online Room Code: [%s]" % code)
	
	var resolved_ip = MultiplayerManager.decode_room_code_to_ip(code)
	print("  Decoded Room Code [%s] -> IP: %s" % [code, resolved_ip])
	assert(not resolved_ip.is_empty(), "Decoded IP must not be empty")
	
	MultiplayerManager.disconnect_game()
	print("✓ Phase 2 Passed!")

func _test_lobby_and_settings():
	print("\n[PHASE 3] Verifying 3v3 Squadron Staging Lobby & Custom Inputs...")
	MultiplayerManager.host_game(true)
	
	# Add mock players
	MultiplayerManager.players[2] = {"peer_id": 2, "callsign": "Wing2", "team": "red", "is_ready": false}
	MultiplayerManager.players[3] = {"peer_id": 3, "callsign": "Wing3", "team": "red", "is_ready": true}
	MultiplayerManager.players[4] = {"peer_id": 4, "callsign": "Blue1", "team": "blue", "is_ready": true}
	MultiplayerManager.players[5] = {"peer_id": 5, "callsign": "Blue2", "team": "blue", "is_ready": false}
	
	assert(MultiplayerManager.get_team_count("red") == 3, "Red Wing should have 3 players")
	assert(MultiplayerManager.get_team_count("blue") == 2, "Blue Wing should have 2 players")
	
	# Test Custom Inputs vs Presets
	# Hold Time
	MultiplayerManager.update_match_setting("flag_hold_time", 50) # Preset
	assert(MultiplayerManager.match_settings["flag_hold_time"] == 50, "Hold time preset should be 50s")
	MultiplayerManager.update_match_setting("flag_hold_time", 43) # Custom LineEdit input
	assert(MultiplayerManager.match_settings["flag_hold_time"] == 43, "Custom hold time input should be 43s")
	
	# Respawn Delay
	MultiplayerManager.update_match_setting("respawn_delay", 5) # Preset
	assert(MultiplayerManager.match_settings["respawn_delay"] == 5, "Respawn delay preset should be 5s")
	MultiplayerManager.update_match_setting("respawn_delay", 7) # Custom LineEdit input
	assert(MultiplayerManager.match_settings["respawn_delay"] == 7, "Custom respawn delay input should be 7s")
	
	MultiplayerManager.disconnect_game()
	print("✓ Phase 3 Passed!")

func _test_mode_4_keep_the_flag_complete():
	print("\n[PHASE 4] Verifying Mode 4 Keep the Flag Mechanics...")
	MultiplayerManager.host_game(true)
	MultiplayerManager.match_settings["game_mode"] = "keep_the_flag"
	MultiplayerManager.match_settings["flag_hold_time"] = 30
	MultiplayerManager.team_remaining_hold = {"red": 30.0, "blue": 30.0}
	MultiplayerManager.is_match_running = true
	MultiplayerManager.is_ceasefire_active = true
	
	# 1. Neutral Center State
	assert(MultiplayerManager.flag_state == "neutral_center", "Initial flag state should be neutral_center")
	assert(MultiplayerManager.is_ceasefire_active == true, "Ceasefire should be active while flag is neutral")
	
	# 2. Flag Scooped -> Ceasefire Ends Permanently
	MultiplayerManager.scoop_flag(1)
	assert(MultiplayerManager.flag_state == "carried", "Flag state should be carried")
	assert(MultiplayerManager.current_flag_carrier_peer == 1, "Carrier should be Peer 1")
	assert(MultiplayerManager.is_ceasefire_active == false, "Ceasefire must terminate permanently when flag is scooped")
	
	# 3. Carrier -15% Speed Penalty Check
	var base_spd = 600.0
	var carrier_spd = base_spd * MultiplayerManager.flag_carrier_speed_penalty
	assert(is_equal_approx(carrier_spd, 510.0), "Carrier speed must be base * 0.85 (-15% penalty)")
	
	# 4. Timer Countdown while carrying
	MultiplayerManager._process(10.0)
	assert(is_equal_approx(MultiplayerManager.team_remaining_hold["red"], 20.0), "Red hold time should count down to 20.0s")
	assert(is_equal_approx(MultiplayerManager.team_remaining_hold["blue"], 30.0), "Blue hold time should remain 30.0s")
	
	# 5. Manual Drop (Shift key)
	MultiplayerManager.drop_flag(Vector2(600, 350), false)
	assert(MultiplayerManager.flag_state == "dropped", "Flag state should be dropped")
	assert(MultiplayerManager.current_flag_carrier_peer == 0, "Carrier peer should be 0")
	assert(MultiplayerManager.flag_drop_immunity_carrier == 1, "Peer 1 should have drop cooldown")
	assert(MultiplayerManager.flag_drop_immunity_timer > 0.0, "Cooldown timer should be active")
	
	# Immediate re-scoop by same peer prevented
	MultiplayerManager.scoop_flag(1)
	assert(MultiplayerManager.flag_state == "dropped", "Immediate re-scoop by dropper must be blocked")
	
	# Other team player scoops
	MultiplayerManager.players[4] = {"peer_id": 4, "callsign": "BlueWing", "team": "blue"}
	MultiplayerManager.scoop_flag(4)
	assert(MultiplayerManager.flag_state == "carried", "Blue player can scoop dropped flag")
	assert(MultiplayerManager.current_flag_carrier_peer == 4, "Carrier is now Peer 4")
	
	# 6. Countdown to Victory
	MultiplayerManager._process(30.0)
	assert(MultiplayerManager.team_remaining_hold["blue"] <= 0.0, "Blue hold time reached 0.0s")
	assert(MultiplayerManager.is_match_running == false, "Match should end upon reaching 0s")
	
	MultiplayerManager.disconnect_game()
	print("✓ Phase 4 Passed!")

func _test_arena_and_player_mechanics():
	print("\n[PHASE 5] Verifying Arena Level Spawning & Player Visual Modulate...")
	MultiplayerManager.host_game(true)
	MultiplayerManager.players[1] = {"peer_id": 1, "callsign": "RedAce", "ship_id": "vanguard", "skin_id": "red", "team": "red"}
	MultiplayerManager.players[2] = {"peer_id": 2, "callsign": "BluePhantom", "ship_id": "phantom", "skin_id": "blue", "team": "blue"}
	
	var arena_scene = load("res://Scenes/Multiplayer/arena_level.tscn")
	assert(arena_scene != null, "arena_level.tscn must exist")
	var arena = arena_scene.instantiate()
	add_child(arena)
	
	var players = get_tree().get_nodes_in_group("multiplayer_players")
	assert(players.size() == 2, "Both red and blue players should be spawned")
	
	var p1 = players[0]
	# Test distance to center (640, 360)
	# Initial red spawn is at x = 160.0 (outside 220px radius)
	MultiplayerManager.is_ceasefire_active = true
	p1._update_ceasefire_modulate()
	assert(p1.is_vulnerable == false, "Player outside 220px radius must be invulnerable during ceasefire")
	assert(p1.modulate.a == 0.5, "Player outside radius must be semi-transparent (a = 0.5)")
	
	# Move player inside radius
	p1.global_position = Vector2(640, 360)
	p1._update_ceasefire_modulate()
	assert(p1.is_vulnerable == true, "Player inside radius must be vulnerable")
	assert(p1.modulate.a == 1.0, "Player inside radius must have full color (a = 1.0)")
	
	# Ceasefire broken: player moves outside radius
	MultiplayerManager.is_ceasefire_active = false
	p1.global_position = Vector2(100, 100)
	p1._update_ceasefire_modulate()
	assert(p1.is_vulnerable == true, "Player must remain vulnerable everywhere once ceasefire is broken")
	assert(p1.modulate.a == 1.0, "Player must have full color everywhere once ceasefire is broken")
	
	arena.queue_free()
	MultiplayerManager.disconnect_game()
	print("✓ Phase 5 Passed!")
