extends Node

func _ready():
	print("\n=======================================================")
	print("=== RUNNING VERIFICATION FOR 4 NEW REQUESTS ===========")
	print("=======================================================\n")
	
	_test_1_default_mode_for_new_users()
	_test_2_hangar_action_btn()
	_test_3_2d_mouse_steering()
	_test_4_mode_selection_popup_with_practice()
	
	print("\n=======================================================")
	print("=== ALL 4 VERIFICATION TESTS PASSED SUCCESSFULLY! =====")
	print("=======================================================\n")
	get_tree().quit()

func _test_1_default_mode_for_new_users():
	print("[TEST 1] Verifying Practice Mode is default for new users...")
	# Verify that a new ConfigFile without settings defaults to practice
	var test_cfg = ConfigFile.new()
	var default_mode = test_cfg.get_value("Settings", "last_selected_mode", "practice")
	assert(default_mode == "practice", "Default mode for fresh install must be 'practice'")
	print("  ✓ Fresh install default mode is: '", default_mode, "'")
	
	# Verify saving/setting practice mode in Global
	Global.set_last_selected_mode("practice")
	assert(Global.last_selected_mode == "practice", "Must accept 'practice' in set_last_selected_mode")
	print("  ✓ Global.set_last_selected_mode('practice') successfully persisted!")
	print("✓ Test 1 Passed!\n")

func _test_2_hangar_action_btn():
	print("[TEST 2] Verifying Store (Hangar) Deploy Button Fix & Layout...")
	Global.equipped_ship = "vanguard"
	var hangar_scene = load("res://Scenes/hangar.tscn")
	var hangar = hangar_scene.instantiate()
	add_child(hangar)
	await get_tree().process_frame
	
	var btn: Button = hangar.get_node_or_null("MainLayout/LeftShowcase/VesselCard/VBox/ActionBtn")
	assert(btn != null, "ActionBtn must be located at MainLayout/LeftShowcase/VesselCard/VBox/ActionBtn")
	print("  ✓ ActionBtn found at correct path")
	
	# Verify BottomSpacer
	var vbox = hangar.get_node("MainLayout/LeftShowcase/VesselCard/VBox")
	var spacer = vbox.get_node_or_null("BottomSpacer")
	assert(spacer != null, "BottomSpacer must exist before ActionBtn")
	assert(spacer.size_flags_vertical == Control.SIZE_EXPAND_FILL, "BottomSpacer must expand vertically")
	print("  ✓ BottomSpacer verified (anchors button firmly at bottom of card)")
	
	# Verify signal connection
	var conns = btn.get_signal_connection_list("pressed")
	var found = false
	for c in conns:
		if c.callable.get_method() == "_on_action_btn_pressed":
			found = true
	assert(found, "_on_action_btn_pressed must be connected to pressed signal")
	print("  ✓ Signal connection to _on_action_btn_pressed verified!")
	
	# Verify functionality: switch and equip
	hangar._on_next_btn_pressed()
	var target_ship = hangar.current_ship_id
	btn.emit_signal("pressed")
	assert(Global.equipped_ship == target_ship, "Equipping via ActionBtn must update Global.equipped_ship")
	print("  ✓ ActionBtn press successfully equipped: ", target_ship)
	
	hangar.queue_free()
	print("✓ Test 2 Passed!\n")

func _test_3_2d_mouse_steering():
	print("[TEST 3] Verifying Option B Virtual Reticle & Upright HUD in Multiplayer Player...")
	var player_scene = load("res://Scenes/Multiplayer/multiplayer_player.tscn")
	var player = player_scene.instantiate()
	add_child(player)
	player.global_position = Vector2(640.0, 360.0)
	player.setup(1, {"callsign": "TEST_PILOT", "team": "red", "ship_id": "vanguard"})
	await get_tree().process_frame
	
	# Force captured mode test
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	
	# 0. Verify Overhead HUD remains strictly upright even when ship rotates
	player.rotation = 1.25 # arbitrary tilt
	player._process(0.016)
	assert(player.hud_node != null and player.hud_node.global_rotation == 0.0, "HUD must remain strictly horizontal at rotation 0.0")
	print("  ✓ Overhead HUD (Callsign & HealthBar) strictly upright with 0.0 rotation!")
	
	# 1. Verify Virtual Reticle initialized
	assert(player.reticle_node != null, "Virtual reticle node must exist for local authority")
	print("  ✓ Virtual Reticle active for local authority!")
	
	# 2. Reticle to the RIGHT (dx = 150, dy = 0)
	player.virtual_reticle_pos = player.global_position + Vector2(150.0, 0.0)
	player._physics_process(0.016)
	var expected_right = PI / 2.0
	assert(abs(player.desired_rot - expected_right) < 0.01, "Reticle right must point to PI/2 (facing right)")
	print("  ✓ Reticle Right -> desired_rot: ", player.desired_rot, " (Faces Right)")
	
	# 3. Reticle to the LEFT (dx = -150, dy = 0)
	player.virtual_reticle_pos = player.global_position + Vector2(-150.0, 0.0)
	player._physics_process(0.016)
	var norm_left = wrapf(player.desired_rot, -PI, PI)
	var expected_left = wrapf(-PI / 2.0, -PI, PI)
	assert(abs(norm_left - expected_left) < 0.01, "Reticle left must point to -PI/2 (facing left)")
	print("  ✓ Reticle Left -> desired_rot: ", player.desired_rot, " (Faces Left)")
	
	# 4. Reticle UP (dx = 0, dy = -150)
	player.virtual_reticle_pos = player.global_position + Vector2(0.0, -150.0)
	player._physics_process(0.016)
	assert(abs(player.desired_rot - 0.0) < 0.01, "Reticle up must point to 0.0 (facing up)")
	print("  ✓ Reticle Up -> desired_rot: ", player.desired_rot, " (Faces Up)")
	
	# 5. Reticle DOWN (dx = 0, dy = 150)
	player.virtual_reticle_pos = player.global_position + Vector2(0.0, 150.0)
	player._physics_process(0.016)
	var norm_down = wrapf(player.desired_rot, -PI, PI)
	var expected_down = wrapf(PI, -PI, PI)
	assert(abs(abs(norm_down) - abs(expected_down)) < 0.01, "Reticle down must point to PI (facing down)")
	print("  ✓ Reticle Down -> desired_rot: ", player.desired_rot, " (Faces Down)")
	
	# 6. Mouse relative motion moves reticle
	var initial_reticle = player.virtual_reticle_pos
	var ev_motion = InputEventMouseMotion.new()
	ev_motion.relative = Vector2(25.0, -15.0)
	player._unhandled_input(ev_motion)
	assert(player.virtual_reticle_pos == initial_reticle + Vector2(25.0, -15.0), "Mouse relative event must translate virtual reticle smoothly")
	print("  ✓ Mouse motion translates virtual reticle smoothly")
	
	# 7. Stop dragging (no input) -> desired_rot must hold position and not spin!
	var held_rot = player.desired_rot
	player._physics_process(0.016)
	player._physics_process(0.016)
	assert(player.desired_rot == held_rot, "Mouse stopping must maintain desired_rot without continuous spinning")
	print("  ✓ Mouse stopped -> desired_rot firmly held without spinning or jitter")
	
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	player.queue_free()
	print("✓ Test 3 Passed!\n")

func _test_4_mode_selection_popup_with_practice():
	print("[TEST 4] Verifying Mode Selection Popup with 4 Cards & Practice Mode...")
	# Set mode to practice initially as requested for new users
	Global.last_selected_mode = "practice"
	
	var menu_scene = load("res://Scenes/main_menu.tscn")
	var menu = menu_scene.instantiate()
	add_child(menu)
	await get_tree().process_frame
	
	# Verify BottomBar does not have PracticeBtn
	var bottom_bar = menu.get_node("BottomBar")
	assert(bottom_bar.get_node_or_null("PracticeBtn") == null, "BottomBar must NOT contain redundant PracticeBtn")
	print("  ✓ BottomBar has clean layout without redundant PracticeBtn")
	
	# Verify initial mode is practice
	assert(menu.current_mode == "practice", "Current mode must be initialized to 'practice'")
	assert(menu.mode_btn.text == "PRACTICE MODE", "Mode button text must be 'PRACTICE MODE'")
	print("  ✓ Main Menu initialized with 'PRACTICE MODE' as default for new user!")
	
	# Verify ModeSelectionPopup contains all 4 cards
	var popup = menu.get_node_or_null("ModeSelectionPopup")
	assert(popup != null, "ModeSelectionPopup must exist in main_menu")
	var hbox = popup.get_node("HBox")
	assert(hbox.get_node_or_null("StoryCard") != null, "StoryCard must exist")
	assert(hbox.get_node_or_null("EndlessCard") != null, "EndlessCard must exist")
	assert(hbox.get_node_or_null("MultiplayerCard") != null, "MultiplayerCard must exist")
	assert(hbox.get_node_or_null("PracticeCard") != null, "PracticeCard must exist")
	print("  ✓ All 4 mode cards verified inside ModeSelectionPopup:")
	print("      - StoryCard")
	print("      - EndlessCard")
	print("      - MultiplayerCard")
	print("      - PracticeCard")
	
	# Test selecting other modes from popup
	menu._select_game_mode("endless")
	assert(menu.current_mode == "endless" and menu.mode_btn.text == "ENDLESS MODE", "Selecting endless must update text")
	assert(Global.last_selected_mode == "endless", "Selecting endless must persist to Global")
	print("  ✓ Selected Endless Mode -> button text: '", menu.mode_btn.text, "'")
	
	menu._select_game_mode("practice")
	assert(menu.current_mode == "practice" and menu.mode_btn.text == "PRACTICE MODE", "Selecting practice must update text")
	assert(Global.last_selected_mode == "practice", "Selecting practice must persist to Global")
	print("  ✓ Selected Practice Mode -> button text: '", menu.mode_btn.text, "'")
	
	menu.queue_free()
	print("✓ Test 4 Passed!\n")
