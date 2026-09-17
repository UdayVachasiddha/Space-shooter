extends Node

func _ready():
	run_all.call_deferred()

func run_all():
	print("--- STARTING TEST UI IMAGES REDESIGN VERIFICATION ---")
	await test_image_1_main_menu_default()
	await test_image_2_mode_selection_popup()
	await test_image_3_settings_exit_confirmation()
	print("\n*** ALL UI REDESIGN TESTS PASSED PERFECTLY! ***")
	get_tree().quit()

func test_image_1_main_menu_default():
	print("\n[TEST 1] Verifying Image 1 (Main Menu Default UI Layout)...")
	var menu_scene = load("res://Scenes/main_menu.tscn")
	var menu = menu_scene.instantiate()
	add_child(menu)
	await get_tree().process_frame
	
	# Verify Top-Left Store Button
	var store_btn = menu.get_node_or_null("BottomBar/StoreBtn")
	assert(store_btn != null, "StoreBtn must exist under BottomBar for backward compatibility")
	assert(store_btn.top_level == true, "StoreBtn should have top_level=true to position freely at top-left")
	assert(store_btn.icon != null, "StoreBtn must have shopping cart icon")
	assert(store_btn.position.x < 100 and store_btn.position.y < 100, "StoreBtn must be positioned at top-left")
	print("  ✓ Top-Left Store/Cart button positioned correctly at: ", store_btn.position)
	
	# Verify Top-Right Settings Button
	var settings_btn = menu.get_node_or_null("SettingsBtn")
	assert(settings_btn != null, "SettingsBtn must exist")
	assert(settings_btn.icon != null, "SettingsBtn must have gear icon")
	print("  ✓ Top-Right Settings button verified")
	
	# Verify Title and Subtitle
	var title = menu.get_node_or_null("HeaderContainer/TitleLabel")
	var subtitle = menu.get_node_or_null("HeaderContainer/SubtitleLabel")
	assert(title != null and title.text == "SPACE SHOOTER", "Title must be SPACE SHOOTER")
	assert(subtitle != null and subtitle.text == "GALAXY ASSAULT", "Subtitle must be GALAXY ASSAULT")
	print("  ✓ Title 'SPACE SHOOTER' and Subtitle 'GALAXY ASSAULT' verified")
	
	# Verify Center Ship Preview
	var ship_preview = menu.get_node_or_null("ShipPreview")
	assert(ship_preview != null, "ShipPreview must exist")
	assert(ship_preview.visible == true, "ShipPreview must be visible on default main menu")
	print("  ✓ Center ShipPreview verified")
	
	# Verify Bottom Pill Capsule Widget
	var bottom_bar = menu.get_node_or_null("BottomBar")
	assert(bottom_bar != null, "BottomBar must exist")
	var capsule_hbox = bottom_bar.get_node_or_null("CapsuleHBox")
	assert(capsule_hbox != null, "CapsuleHBox must exist inside BottomBar")
	
	var mode_btn = capsule_hbox.get_node_or_null("ModeBtn")
	assert(mode_btn != null, "ModeBtn must exist inside CapsuleHBox")
	assert(mode_btn.icon != null, "ModeBtn must have chevron icon")
	
	var divider = capsule_hbox.get_node_or_null("VerticalDivider")
	assert(divider != null, "VerticalDivider must exist separating ModeBtn and PlayBtn")
	
	var play_btn = capsule_hbox.get_node_or_null("PlayBtn")
	assert(play_btn != null, "PlayBtn must exist inside CapsuleHBox")
	assert(play_btn.icon != null, "PlayBtn must have play icon")
	print("  ✓ Pill widget structure [ ModeBtn | Divider | PlayBtn ] verified")
	
	menu.queue_free()
	await get_tree().process_frame
	print("✓ Test 1 Passed!")

func test_image_2_mode_selection_popup():
	print("\n[TEST 2] Verifying Image 2 (Mode Selection Popup Layout & Order)...")
	var menu_scene = load("res://Scenes/main_menu.tscn")
	var menu = menu_scene.instantiate()
	add_child(menu)
	await get_tree().process_frame
	
	var popup = menu.get_node_or_null("ModeSelectionPopup")
	assert(popup != null, "ModeSelectionPopup must exist")
	var hbox = popup.get_node_or_null("HBox")
	assert(hbox != null, "HBox must exist inside ModeSelectionPopup")
	
	# Verify card order: Story, Endless, Practice, Multiplayer
	var children = hbox.get_children()
	assert(children.size() == 4, "Popup HBox must contain exactly 4 mode cards")
	assert(children[0].name == "StoryCard", "Card 1 must be StoryCard")
	assert(children[1].name == "EndlessCard", "Card 2 must be EndlessCard")
	assert(children[2].name == "PracticeCard", "Card 3 must be PracticeCard")
	assert(children[3].name == "MultiplayerCard", "Card 4 must be MultiplayerCard")
	
	# Verify card labels
	var c0_btn = children[0].get_node("VBox/Btn")
	var c1_btn = children[1].get_node("VBox/Btn")
	var c2_btn = children[2].get_node("VBox/Btn")
	var c3_btn = children[3].get_node("VBox/Btn")
	assert(c0_btn.text == "STORY MODE", "StoryCard button text must be STORY MODE")
	assert(c1_btn.text == "ENDLESS MODE", "EndlessCard button text must be ENDLESS MODE")
	assert(c2_btn.text == "PRACTICE", "PracticeCard button text must be PRACTICE")
	assert(c3_btn.text == "MULTIPLAYER", "MultiplayerCard button text must be MULTIPLAYER")
	print("  ✓ 4 Cards ordered correctly: [STORY MODE, ENDLESS MODE, PRACTICE, MULTIPLAYER]")
	
	# Test Opening Mode Popup hides Ship Preview
	menu._open_mode_popup()
	var ship_preview = menu.get_node_or_null("ShipPreview")
	assert(popup.visible == true, "Popup should be visible when opened")
	assert(ship_preview.visible == false, "ShipPreview should be hidden when popup is open")
	print("  ✓ Ship preview correctly hides when popup is opened")
	
	# Test selecting PRACTICE mode
	menu._select_game_mode("practice")
	assert(menu.current_mode == "practice", "Selected mode should be practice")
	assert(menu.mode_btn.text == "PRACTICE", "Bottom pill ModeBtn text must reflect 'PRACTICE'")
	assert(ship_preview.visible == true, "ShipPreview should be visible again after popup closes")
	print("  ✓ Selecting PRACTICE updates pill text to 'PRACTICE' and restores ShipPreview")
	
	menu.queue_free()
	await get_tree().process_frame
	print("✓ Test 2 Passed!")

func test_image_3_settings_exit_confirmation():
	print("\n[TEST 3] Verifying Image 3 (Settings Modal & Exit Confirmation Modal)...")
	var menu_scene = load("res://Scenes/main_menu.tscn")
	var menu = menu_scene.instantiate()
	add_child(menu)
	await get_tree().process_frame
	
	var settings_modal = menu.get_node_or_null("SettingsModal")
	var exit_confirm_modal = menu.get_node_or_null("ExitConfirmationModal")
	assert(settings_modal != null, "SettingsModal must exist")
	assert(exit_confirm_modal != null, "ExitConfirmationModal must exist")
	assert(exit_confirm_modal.visible == false, "ExitConfirmationModal should start hidden")
	
	# Open Settings Modal
	menu._on_settings_btn_pressed()
	assert(settings_modal.visible == true, "SettingsModal should be open")
	
	# Press Settings Quit Button -> should open Exit Confirmation Modal
	menu._on_settings_quit_btn_pressed()
	assert(exit_confirm_modal.visible == true, "ExitConfirmationModal should be visible")
	
	# Verify Dialog Content
	var title = exit_confirm_modal.get_node_or_null("Panel/Margin/VBox/Title")
	var subtitle = exit_confirm_modal.get_node_or_null("Panel/Margin/VBox/Subtitle")
	var yes_btn = exit_confirm_modal.get_node_or_null("Panel/Margin/VBox/ButtonRow/ExitYesBtn")
	var no_btn = exit_confirm_modal.get_node_or_null("Panel/Margin/VBox/ButtonRow/ExitNoBtn")
	
	assert(title != null and title.text == "EXIT GAME?", "Exit dialog title must be 'EXIT GAME?'")
	assert(subtitle != null and subtitle.text == "Are you sure you want to quit?", "Exit dialog subtitle must be 'Are you sure you want to quit?'")
	assert(yes_btn != null and yes_btn.text == "YES", "ExitYesBtn must exist with text 'YES'")
	assert(no_btn != null and no_btn.text == "NO", "ExitNoBtn must exist with text 'NO'")
	print("  ✓ Exit Confirmation Modal UI elements verified: Title, Subtitle, YES, NO buttons")
	
	# Test Pressing NO -> closes confirmation modal and stays in settings
	menu._on_exit_confirm_no_pressed()
	await get_tree().create_timer(0.25).timeout
	assert(exit_confirm_modal.visible == false, "ExitConfirmationModal should close when NO is pressed")
	assert(settings_modal.visible == true, "SettingsModal should remain open when NO is pressed")
	print("  ✓ Pressing 'NO' closes Exit Confirmation Modal and preserves Settings")
	
	menu.queue_free()
	await get_tree().process_frame
	print("✓ Test 3 Passed!")
