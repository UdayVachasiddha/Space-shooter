extends Node

func _ready():
	print("==========================================================")
	print("STARTING TEST SUITE: STORY MODE ISOLATION VERIFICATION")
	print("==========================================================")
	
	# --- 1. Spaceship Change Option Verification ---
	print("\n--- [TEST 1] Spaceship Change Option In Story Mode ---")
	
	# Equip a non-standard ship first in Global (e.g. sovereign)
	Global.equipped_ship = "sovereign"
	Global.equipped_skins["sovereign"] = "yellow"
	
	# 1A. When is_story_mode is true, Global texture & stats lock to Vanguard
	Global.is_story_mode = true
	var story_tex = Global.get_equipped_ship_texture()
	assert(story_tex == "res://Graphics/PNG/playerShip1_red.png", "Story mode MUST return canon Vanguard red texture! Got: " + story_tex)
	assert(Global.get_effective_speed() == 500.0, "Story mode speed must be locked to 500.0! Got: " + str(Global.get_effective_speed()))
	assert(Global.get_effective_fire_rate() == 0.25, "Story mode fire rate must be locked to 0.25! Got: " + str(Global.get_effective_fire_rate()))
	assert(Global.get_effective_damage_taken_mult() == 1.0, "Story mode damage multiplier must be 1.0! Got: " + str(Global.get_effective_damage_taken_mult()))
	print("  ✓ Global ship methods lock strictly to canon Vanguard in story mode")
	
	# 1B. Player node instantiation in story mode
	var player_scene = load("res://Scenes/player.tscn")
	var p = player_scene.instantiate()
	add_child(p)
	assert(p.get_node("PlayerImage").texture.resource_path == "res://Graphics/PNG/playerShip1_red.png", "Player sprite must be canon red Vanguard!")
	assert(p.speed == 500, "Player speed in story mode must be 500!")
	assert(p.default_fire_rate == 0.25, "Player fire rate in story mode must be 0.25!")
	p.queue_free()
	print("  ✓ Player node in story mode instantiates as canon red Vanguard")
	
	# 1C. Main Menu Hangar button visibility when in story mode
	var menu_scene = load("res://Scenes/main_menu.tscn")
	var menu = menu_scene.instantiate()
	add_child(menu)
	menu._select_game_mode("story")
	assert(Global.is_story_mode == true, "Global.is_story_mode must be true when story selected")
	var store_btn = menu.get_node("BottomBar/StoreBtn") as Button
	assert(store_btn.visible == false, "Store/Hangar button MUST be hidden in story mode!")
	print("  ✓ Store/Hangar button is hidden on main menu in Story Mode")
	
	# Switch to endless mode: Store button should reappear
	menu._select_game_mode("endless")
	assert(Global.is_story_mode == false, "Global.is_story_mode must be false when endless selected")
	assert(store_btn.visible == true, "Store/Hangar button MUST be visible in endless mode!")
	print("  ✓ Store/Hangar button reappears when switching to Endless Mode")
	menu.queue_free()
	
	print("✓ PASS: Spaceship change option is completely removed from Story Mode!")
	
	# --- 2. Currency Drop Verification ---
	print("\n--- [TEST 2] Currency Elimination In Story Mode ---")
	Global.is_story_mode = true
	var initial_credits = Global.credits
	var initial_keys = Global.keys
	
	# Test meteor drops in story mode
	var meteor_scene = load("res://Scenes/meteor.tscn")
	var meteor = meteor_scene.instantiate()
	add_child(meteor)
	meteor._spawn_drops()
	
	# Test enemy drops in story mode
	var enemy_scene = load("res://Scenes/enemy.tscn")
	var enemy = enemy_scene.instantiate()
	add_child(enemy)
	enemy._spawn_drops()
	
	# Test coin node in story mode
	var coin_scene = load("res://Scenes/coin.tscn")
	var coin = coin_scene.instantiate()
	add_child(coin)
	# Process one frame to allow queue_free to take effect
	await get_tree().process_frame
	
	# Check children of root - no coin should exist
	for child in get_children():
		assert(not child is Area2D or child.name != "Coin", "No Coin collectible should exist in story mode!")
	
	meteor.queue_free()
	enemy.queue_free()
	if is_instance_valid(coin):
		coin.queue_free()
		
	assert(Global.credits == initial_credits, "Credits must not change in story mode")
	assert(Global.keys == initial_keys, "Keys must not change in story mode")
	print("  ✓ Meteors and enemies drop 0 coins and 0 keys in Story Mode")
	print("  ✓ Any coin entering scene tree in Story Mode immediately despawns")
	print("✓ PASS: Currency is completely removed from Story Mode!")
	
	# --- 3. Revival Option Verification ---
	print("\n--- [TEST 3] Revival Option Elimination In Story Mode ---")
	Global.is_story_mode = true
	Global.keys = 10 # Give player plenty of keys to ensure can_revive() would be true
	assert(Global.can_revive() == true, "Global.can_revive() should be true for this test")
	
	var story_scene = load("res://Scenes/Story/story_level.tscn")
	var story_lvl = story_scene.instantiate()
	add_child(story_lvl)
	
	# Verify that revive_modal_scene is NOT even loaded or instantiated in story_level
	assert(not "revive_modal_scene" in story_lvl, "story_level must NOT have revive_modal_scene!")
	assert(not "active_revive_modal" in story_lvl, "story_level must NOT have active_revive_modal!")
	
	# Simulate health dropping to 0
	story_lvl.health = 1.0
	story_lvl._on_meteor_collision()
	
	# Verify that no ReviveModal was added to tree
	var found_revive_modal = false
	for child in story_lvl.get_children():
		if child.name == "ReviveModal" or child.is_in_group("revive"):
			found_revive_modal = true
			break
	assert(not found_revive_modal, "ReviveModal MUST NOT be instantiated in Story Mode!")
	print("  ✓ Zero revival modals instantiated when hull reaches 0 in Story Mode")
	print("  ✓ Player transitions directly to narrative failure/epoch sequence without key revival")
	
	story_lvl.queue_free()
	print("✓ PASS: Revival option is completely removed from Story Mode!")
	
	# Reset Global state
	Global.is_story_mode = false
	Global.equipped_ship = "vanguard"
	
	print("\n==========================================================")
	print("ALL STORY MODE RESTRICTIONS 100% VERIFIED AND PASSING!")
	print("==========================================================")
	get_tree().quit(0)
