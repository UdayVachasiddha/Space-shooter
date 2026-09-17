extends Node

func _ready():
	print("=== RUNNING UI & 100% HULL OVERCLOCK VERIFICATION SUITE ===")
	var total_tests = 0
	var passed_tests = 0
	
	# TEST 1: 100% Continuous Hull & Damage Dampening Math
	total_tests += 1
	print("\n[TEST 1] Verifying 100% Hull & Damage Dampening Calculations...")
	var max_hp = Global.get_effective_max_health()
	if is_equal_approx(max_hp, 100.0):
		print("  ✓ max_hp is 100.0%")
	else:
		push_error("FAIL: max_hp expected 100.0, got %f" % max_hp)
		
	# Reset Vanguard upgrades to test Tier 1 to 5
	Global.ship_upgrades["vanguard"]["hull"] = 1
	var v_t1 = Global.get_effective_meteor_damage("vanguard")
	Global.ship_upgrades["vanguard"]["hull"] = 2
	var v_t2 = Global.get_effective_meteor_damage("vanguard")
	Global.ship_upgrades["vanguard"]["hull"] = 3
	var v_t3 = Global.get_effective_meteor_damage("vanguard")
	Global.ship_upgrades["vanguard"]["hull"] = 4
	var v_t4 = Global.get_effective_meteor_damage("vanguard")
	Global.ship_upgrades["vanguard"]["hull"] = 5
	var v_t5 = Global.get_effective_meteor_damage("vanguard")
	
	print("  Vanguard Meteor Damage Progression:")
	print("    Tier 1 (Stock): %.1f%% (Expected: 30.0%%)" % v_t1)
	print("    Tier 2 (Deflectors): %.1f%% (Expected: 25.0%%)" % v_t2)
	print("    Tier 3 (Plating): %.1f%% (Expected: 20.0%%)" % v_t3)
	print("    Tier 4 (Nanites): %.1f%% (Expected: 15.0%%)" % v_t4)
	print("    Tier 5 (Max Overclock): %.1f%% (Expected: 10.0%%)" % v_t5)
	
	assert(is_equal_approx(v_t1, 30.0), "Tier 1 should be 30.0%")
	assert(is_equal_approx(v_t2, 25.0), "Tier 2 should be 25.0%")
	assert(is_equal_approx(v_t3, 20.0), "Tier 3 should be 20.0%")
	assert(is_equal_approx(v_t4, 15.0), "Tier 4 should be 15.0%")
	assert(is_equal_approx(v_t5, 10.0), "Tier 5 should be 10.0%")
	
	# Check Titan heavy armor
	Global.ship_upgrades["titan"]["hull"] = 1
	var t_t1 = Global.get_effective_meteor_damage("titan")
	Global.ship_upgrades["titan"]["hull"] = 5
	var t_t5 = Global.get_effective_meteor_damage("titan")
	print("  Titan Dreadnought Heavy Armor:")
	print("    Tier 1: %.1f%% (Expected: 24.0%%)" % t_t1)
	print("    Tier 5: %.1f%% (Expected: 8.0%%)" % t_t5)
	assert(is_equal_approx(t_t1, 24.0), "Titan Tier 1 should be 24.0%")
	assert(is_equal_approx(t_t5, 8.0), "Titan Tier 5 should be 8.0%")
	
	passed_tests += 1
	print("✓ Test 1 Passed!")
	
	# TEST 2: Main Menu Scene Nodes & Layout
	total_tests += 1
	print("\n[TEST 2] Verifying Main Menu Layout Matching Mockup...")
	Global.set_last_selected_mode("endless")
	var menu_scene = load("res://Scenes/main_menu.tscn")
	var menu = menu_scene.instantiate()
	add_child(menu)
	
	var title_lbl = menu.get_node_or_null("HeaderContainer/TitleLabel")
	var subtitle_lbl = menu.get_node_or_null("HeaderContainer/SubtitleLabel")
	var settings_btn = menu.get_node_or_null("SettingsBtn")
	var ship_prev = menu.get_node_or_null("ShipPreview")
	var bottom_bar = menu.get_node_or_null("BottomBar")
	var store_btn = menu.get_node_or_null("BottomBar/StoreBtn")
	var mode_btn = menu.get_node_or_null("BottomBar/ModeBtn")
	var play_btn = menu.get_node_or_null("BottomBar/PlayBtn")
	
	assert(title_lbl != null and title_lbl.text == "SPACE SHOOTER", "Title must be SPACE SHOOTER")
	assert(subtitle_lbl != null and subtitle_lbl.text == "GALAXY ASSAULT", "Subtitle must be GALAXY ASSAULT")
	assert(settings_btn != null, "SettingsBtn must exist")
	assert(ship_prev != null, "ShipPreview must exist")
	assert(bottom_bar != null, "BottomBar must exist")
	assert(store_btn != null and store_btn.text == "STORE", "StoreBtn must exist with text STORE")
	assert(mode_btn != null and mode_btn.text == "ENDLESS MODE", "ModeBtn must exist with text ENDLESS MODE")
	assert(play_btn != null and play_btn.text == "PLAY", "PlayBtn must exist with text PLAY")
	
	# Verify icon assignments
	assert(store_btn.icon != null, "StoreBtn must have cart icon")
	assert(mode_btn.icon != null, "ModeBtn must have chevron icon")
	assert(play_btn.icon != null, "PlayBtn must have play icon")
	assert(settings_btn.icon != null, "SettingsBtn must have gear icon")
	
	# Verify mode selection & persistence
	menu._select_game_mode("story")
	assert(menu.current_mode == "story" and mode_btn.text == "STORY MODE", "ModeBtn should switch to STORY MODE")
	menu._select_game_mode("multiplayer")
	assert(menu.current_mode == "multiplayer" and mode_btn.text == "MULTIPLAYER SQUAD", "ModeBtn should switch to MULTIPLAYER SQUAD")
	menu._select_game_mode("endless")
	assert(menu.current_mode == "endless" and mode_btn.text == "ENDLESS MODE", "ModeBtn should switch back to ENDLESS MODE")
	
	menu.queue_free()
	passed_tests += 1
	print("✓ Test 2 Passed!")
	
	# TEST 3: In-Game UI HUD Percentage System
	total_tests += 1
	print("\n[TEST 3] Verifying In-Game UI HUD 100% Hull Percentage Display...")
	var ui_scene = load("res://Scenes/ui.tscn")
	var ui = ui_scene.instantiate()
	add_child(ui)
	
	var health_bar = ui.get_node_or_null("PilotStatusPod/VBoxContainer/HealthBar")
	var hull_label = ui.get_node_or_null("PilotStatusPod/VBoxContainer/Header/HullLabel")
	var hull_pct_label = ui.get_node_or_null("PilotStatusPod/VBoxContainer/Header/HullPctLabel")
	
	assert(health_bar != null, "HealthBar must exist")
	assert(hull_label != null and hull_label.text == "HULL INTEGRITY", "HullLabel must say HULL INTEGRITY")
	assert(hull_pct_label != null, "HullPctLabel must exist")
	
	ui._set_health(100.0)
	assert(hull_pct_label.text == "100%", "Health at 100 should display 100%")
	
	ui._set_health(70.0)
	assert(hull_pct_label.text == "70%", "Health at 70 should display 70%")
	
	ui._set_health(25.0)
	assert(hull_pct_label.text == "25%", "Health at 25 should display 25%")
	assert(ui.current_health <= 30.0, "Current health should be <= 30% for critical warning")
	
	ui.queue_free()
	passed_tests += 1
	print("✓ Test 3 Passed!")
	
	# TEST 4: Hangar Armor Dampening Integration
	total_tests += 1
	print("\n[TEST 4] Verifying Hangar Armor Dampening Overclocking Showroom...")
	var hangar_scene = load("res://Scenes/hangar.tscn")
	var hangar = hangar_scene.instantiate()
	add_child(hangar)
	
	Global.equipped_ship = "vanguard"
	Global.ship_upgrades["vanguard"]["hull"] = 1
	hangar._ready()
	
	var armor_val = hangar.get_node_or_null("MainLayout/LeftShowcase/VesselCard/VBox/StatsContainer/ArmorRow/ValueLabel")
	assert(armor_val != null, "Armor stat label must exist in Hangar")
	print("  Hangar Armor Stat Display: %s" % armor_val.text)
	assert("DMG/HIT" in armor_val.text, "Armor label should display DMG/HIT")
	
	hangar.queue_free()
	passed_tests += 1
	print("✓ Test 4 Passed!")
	
	print("\n=== ALL %d / %d TESTS PASSED SUCCESSFULLY! ===" % [passed_tests, total_tests])
	get_tree().quit(0)
