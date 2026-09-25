extends Node

func _ready():
	print("=== RUNNING UI FIXES & MODE SELECTION POPUP TEST SUITE ===")
	
	# -------------------------------------------------------------
	# TEST 1: Starfighter Hangar (Store) Zero Overlap
	# -------------------------------------------------------------
	print("\n[TEST 1] Verifying Hangar (Store) Layout...")
	var hangar_scene = load("res://Scenes/hangar.tscn")
	var hangar = hangar_scene.instantiate()
	add_child(hangar)
	await get_tree().process_frame
	await get_tree().process_frame
	
	var vessel_card = hangar.get_node("MainLayout/LeftShowcase/VesselCard")
	var right_matrix = hangar.get_node("MainLayout/RightMatrix")
	var matrix_card = hangar.get_node("MainLayout/RightMatrix/MatrixCard")
	
	var vessel_right_edge = vessel_card.global_position.x + vessel_card.size.x
	var matrix_left_edge = matrix_card.global_position.x
	print("  VesselCard right edge: %f, MatrixCard left edge: %f" % [vessel_right_edge, matrix_left_edge])
	assert(matrix_left_edge >= vessel_right_edge, "MatrixCard must NOT overlap VesselCard!")
	assert(matrix_card.position.x >= 0, "MatrixCard pos.x must be >= 0")
	print("  ✓ Hangar VesselCard and MatrixCard sit cleanly side-by-side with 0 overlap!")
	hangar.queue_free()
	
	# -------------------------------------------------------------
	# TEST 2: Multiplayer Menu Zero Edge Clipping
	# -------------------------------------------------------------
	print("\n[TEST 2] Verifying Multiplayer Menu Layout Bounds...")
	var mp_scene = load("res://Scenes/Multiplayer/multiplayer_menu.tscn")
	var mp_menu = mp_scene.instantiate()
	add_child(mp_menu)
	await get_tree().process_frame
	await get_tree().process_frame
	
	var mp_vbox = mp_menu.get_node("VBox")
	print("  Multiplayer VBox position.x: %f, width: %f" % [mp_vbox.position.x, mp_vbox.size.x])
	assert(mp_vbox.position.x >= 0, "VBox position.x must not be negative (no left clipping)!")
	assert(mp_vbox.position.x + mp_vbox.size.x <= 1280.0, "VBox must not exceed 1280px (no right clipping)!")
	print("  ✓ Multiplayer Menu layout is perfectly bounded within viewport with 0 edge clipping!")
	mp_menu.queue_free()
	
	# -------------------------------------------------------------
	# TEST 3: Settings Gear Spin Pivot
	# -------------------------------------------------------------
	print("\n[TEST 3] Verifying Settings Gear Pivot Offset...")
	var menu_scene = load("res://Scenes/main_menu.tscn")
	var menu = menu_scene.instantiate()
	add_child(menu)
	await get_tree().process_frame
	await get_tree().process_frame
	
	var settings_btn = menu.get_node("SettingsBtn")
	print("  SettingsBtn size: %s, pivot_offset: %s" % [settings_btn.size, settings_btn.pivot_offset])
	assert(settings_btn.pivot_offset == Vector2(26, 26), "Pivot offset must be exact center (26, 26)!")
	print("  ✓ SettingsBtn pivot_offset is (26, 26) - spins strictly in place with 0 orbiting!")
	
	# -------------------------------------------------------------
	# TEST 4: Mode Selection Popup & Mode Persistence
	# -------------------------------------------------------------
	print("\n[TEST 4] Verifying Mode Selection Popup & Persistence...")
	var mode_btn = menu.get_node("BottomBar/ModeBtn")
	var mode_popup = menu.get_node("ModeSelectionPopup")
	var overlay = menu.get_node("ModeDismissOverlay")
	
	assert(mode_popup != null, "ModeSelectionPopup must exist in main_menu.tscn")
	assert(mode_popup.visible == false, "ModeSelectionPopup should start hidden")
	
	# Click ModeBtn to open popup
	menu._on_mode_btn_pressed()
	assert(mode_popup.visible == true, "ModeSelectionPopup should be visible after clicking ModeBtn")
	assert(overlay.visible == true, "ModeDismissOverlay should be visible")
	print("  ✓ ModeSelectionPopup opened successfully on mode button click!")
	
	# Select Multiplayer Mode
	menu._select_game_mode("multiplayer")
	await get_tree().create_timer(0.25).timeout
	assert(menu.current_mode == "multiplayer", "current_mode should be multiplayer")
	assert(Global.last_selected_mode == "multiplayer", "Global.last_selected_mode should be multiplayer")
	assert(mode_btn.text == "MULTIPLAYER SQUAD", "ModeBtn text should update to MULTIPLAYER SQUAD")
	assert(mode_popup.visible == false, "ModeSelectionPopup should close after selection")
	print("  ✓ Selected Multiplayer Mode, button text updated, persisted to Global!")
	
	# Select Story Mode
	menu._on_mode_btn_pressed()
	await get_tree().create_timer(0.25).timeout
	assert(mode_popup.visible == true, "ModeSelectionPopup should open again")
	menu._select_game_mode("story")
	await get_tree().create_timer(0.25).timeout
	assert(menu.current_mode == "story", "current_mode should be story")
	assert(Global.last_selected_mode == "story", "Global.last_selected_mode should be story")
	assert(mode_btn.text == "STORY MODE", "ModeBtn text should update to STORY MODE")
	print("  ✓ Selected Story Mode, button text updated, persisted to Global!")
	
	menu.queue_free()
	
	# -------------------------------------------------------------
	# TEST 5: Re-instantiating Main Menu remembers last selected mode!
	# -------------------------------------------------------------
	print("\n[TEST 5] Verifying Main Menu loads last selected mode on start...")
	var menu2 = menu_scene.instantiate()
	add_child(menu2)
	await get_tree().process_frame
	await get_tree().process_frame
	
	var mode_btn2 = menu2.get_node("BottomBar/ModeBtn")
	print("  Reopened Main Menu current_mode: %s, button text: %s" % [menu2.current_mode, mode_btn2.text])
	assert(menu2.current_mode == "story", "Main Menu must remember last selected mode ('story')!")
	assert(mode_btn2.text == "STORY MODE", "Mode button must display STORY MODE!")
	print("  ✓ Last selected mode strictly preserved across game return / restart!")
	menu2.queue_free()
	
	print("\n=======================================================")
	print("=== ALL 5 / 5 UI & POPUP VERIFICATION TESTS PASSED! ===")
	print("=======================================================")
	get_tree().quit(0)
