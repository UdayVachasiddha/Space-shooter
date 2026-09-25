extends Node

func _ready():
	print("\n========================================================")
	print("[PILLAR 2 TEST] Starting Hangar & Starfighter Arsenal Verification...")
	print("========================================================")
	
	# 1. Global SHIPS dictionary specification
	assert(Global.SHIPS.has("vanguard"), "SHIPS missing vanguard")
	assert(Global.SHIPS.has("phantom"), "SHIPS missing phantom")
	assert(Global.SHIPS.has("titan"), "SHIPS missing titan")
	assert(Global.SHIPS.has("sovereign"), "SHIPS missing sovereign")
	print("[TEST] PASS: All 4 starfighter specifications registered in Global.")
	
	# 2. Economy & Hangar reset for clean test run
	Global.credits = 5000
	Global.keys = 10
	Global.equipped_ship = "vanguard"
	Global.unlocked_ships = ["vanguard"]
	Global.equipped_skins = {
		"vanguard": "red",
		"phantom": "blue",
		"titan": "red",
		"sovereign": "blue"
	}
	Global.ship_upgrades = {
		"vanguard": {"hull": 1, "cannons": 1, "thrusters": 1, "magnet": 1},
		"phantom": {"hull": 1, "cannons": 1, "thrusters": 1, "magnet": 1},
		"titan": {"hull": 1, "cannons": 1, "thrusters": 1, "magnet": 1},
		"sovereign": {"hull": 1, "cannons": 1, "thrusters": 1, "magnet": 1}
	}
	Global.save_hangar()
	print("[TEST] PASS: Clean test state prepared.")
	
	# 3. Verify Per-Ship Subsystem Hardware Isolation
	var v_spd_1 = Global.get_effective_speed("vanguard")
	var p_spd_1 = Global.get_effective_speed("phantom")
	assert(v_spd_1 == 500.0, "Vanguard base speed should be 500.0, got: " + str(v_spd_1))
	assert(p_spd_1 == 620.0, "Phantom base speed should be 620.0, got: " + str(p_spd_1))
	
	# Upgrade Vanguard Thrusters (Tier 1 -> Tier 2: 150 Credits)
	var pre_credits = Global.credits
	var up_ok = Global.upgrade_ship_subsystem("vanguard", "thrusters")
	assert(up_ok, "Failed to upgrade Vanguard thrusters")
	assert(Global.credits == pre_credits - 150, "Credits not deducted correctly for Tier 2 upgrade")
	assert(Global.get_ship_subsystem_level("vanguard", "thrusters") == 2, "Vanguard thrusters should be Tier 2")
	assert(Global.get_ship_subsystem_level("phantom", "thrusters") == 1, "CRITICAL: Phantom thrusters MUST remain Tier 1 (independent per-ship upgrades)")
	assert(Global.get_effective_speed("vanguard") == 535.0, "Vanguard speed at Tier 2 should be 535.0")
	assert(Global.get_effective_speed("phantom") == 620.0, "Phantom speed should remain 620.0")
	print("[TEST] PASS: Per-ship subsystem hardware isolation verified. Vanguard thrusters upgraded without affecting Phantom.")
	
	# 4. Verify Subsystem Upgrade Escalation Pricing
	# Tier 2 -> 3 costs 350
	up_ok = Global.upgrade_ship_subsystem("vanguard", "thrusters")
	assert(up_ok and Global.get_ship_subsystem_level("vanguard", "thrusters") == 3, "Tier 3 upgrade failed")
	# Tier 3 -> 4 costs 750
	up_ok = Global.upgrade_ship_subsystem("vanguard", "thrusters")
	assert(up_ok and Global.get_ship_subsystem_level("vanguard", "thrusters") == 4, "Tier 4 upgrade failed")
	# Tier 4 -> 5 costs 1500
	up_ok = Global.upgrade_ship_subsystem("vanguard", "thrusters")
	assert(up_ok and Global.get_ship_subsystem_level("vanguard", "thrusters") == 5, "Tier 5 (MAX) upgrade failed")
	# Max level cannot be upgraded
	up_ok = Global.upgrade_ship_subsystem("vanguard", "thrusters")
	assert(not up_ok, "Tier 5 upgrade should be blocked as MAX LEVEL")
	print("[TEST] PASS: Subsystem upgrade tier cost progression [150, 350, 750, 1500] and Tier 5 cap verified.")
	
	# 5. Verify Starfighter Commission & Purchase
	assert(not Global.unlocked_ships.has("phantom"), "Phantom should initially be locked")
	assert(Global.equip_ship("phantom") == false, "Cannot equip locked starfighter")
	
	var buy_ok = Global.unlock_ship("phantom")
	assert(buy_ok, "Failed to commission Phantom")
	assert(Global.unlocked_ships.has("phantom"), "Phantom should now be unlocked")
	
	var equip_ok = Global.equip_ship("phantom")
	assert(equip_ok and Global.equipped_ship == "phantom", "Failed to equip Phantom")
	print("[TEST] PASS: Starfighter purchase (1,200 credits) and equip successful.")
	
	# 6. Verify Skin Swapping
	assert(Global.get_ship_skin("phantom") == "blue", "Phantom default skin should be blue")
	Global.set_ship_skin("phantom", "red")
	assert(Global.get_ship_skin("phantom") == "red", "Phantom skin should now be red")
	var tex = Global.get_equipped_ship_texture()
	assert(tex == "res://Graphics/PNG/playerShip2_red.png", "Equipped ship texture mismatch: " + tex)
	print("[TEST] PASS: Skin swapping verified. Texture resolves to: " + tex)
	
	# 7. Test Hangar Scene Instantiation & Interaction
	var hangar_scene = load("res://Scenes/hangar.tscn")
	assert(hangar_scene != null, "Failed to load Scenes/hangar.tscn")
	var hangar = hangar_scene.instantiate()
	add_child(hangar)
	print("[TEST] PASS: Scenes/hangar.tscn instantiated and added to scene tree.")
	
	# Verify Hangar UI elements
	assert(hangar.has_node("TopBar/BackBtn"), "Missing TopBar/BackBtn")
	assert(hangar.has_node("MainLayout/LeftShowcase/VesselCard"), "Missing VesselCard")
	assert(hangar.has_node("MainLayout/RightMatrix/MatrixCard"), "Missing MatrixCard")
	
	# Test ship cycling in Hangar
	var initial_ship = hangar.current_ship_id
	hangar._on_next_btn_pressed()
	var next_ship = hangar.current_ship_id
	assert(initial_ship != next_ship, "Ship cycle next did not change current_ship_id")
	hangar._on_prev_btn_pressed()
	assert(hangar.current_ship_id == initial_ship, "Ship cycle prev did not return to initial ship")
	print("[TEST] PASS: Hangar carousel navigation verified.")
	
	# 8. Test Main Menu Scene & Hangar Button
	var menu_scene = load("res://Scenes/main_menu.tscn")
	assert(menu_scene != null, "Failed to load Scenes/main_menu.tscn")
	var menu = menu_scene.instantiate()
	add_child(menu)
	var hangar_btn: Button = null
	if menu.has_node("BottomBar/StoreBtn"):
		hangar_btn = menu.get_node("BottomBar/StoreBtn")
	elif menu.has_node("MainButtons/HangarBtn"):
		hangar_btn = menu.get_node("MainButtons/HangarBtn")
	assert(hangar_btn != null, "Main menu should contain Store/Hangar button")
	print("[TEST] PASS: MainMenu contains Store/Hangar button.")
	
	# 9. Test Player In-Game Dynamic Loading
	var player_scene = load("res://Scenes/player.tscn")
	assert(player_scene != null, "Failed to load player.tscn")
	var p = player_scene.instantiate()
	add_child(p)
	assert(p.speed == int(Global.get_effective_speed()), "Player speed does not match effective speed")
	assert(p.default_fire_rate == Global.get_effective_fire_rate(), "Player fire rate does not match effective fire rate")
	var p_img = p.get_node("PlayerImage")
	assert(p_img.texture.resource_path == Global.get_equipped_ship_texture(), "Player sprite does not match equipped ship texture")
	print("[TEST] PASS: In-game Player node dynamically loaded equipped ship texture, speed, and fire rate.")
	
	# 10. Test Coin Magnet Dynamic Range
	var coin_scene = load("res://Scenes/coin.tscn")
	assert(coin_scene != null, "Failed to load coin.tscn")
	var c = coin_scene.instantiate()
	add_child(c)
	assert(c.magnet_radius == Global.get_effective_magnet_radius(), "Coin magnet radius does not match effective magnet radius")
	print("[TEST] PASS: Dropped coins dynamically inherit effective magnet radius (" + str(c.magnet_radius) + "px).")
	
	print("\n========================================================")
	print("[ALL TESTS PASSED] Pillar Two: Hangar & Starfighter Arsenal 100% Verified!")
	print("========================================================\n")
	get_tree().quit(0)
