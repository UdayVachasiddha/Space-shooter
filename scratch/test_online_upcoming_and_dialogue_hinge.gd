extends Node

func _ready():
	print("==========================================================")
	print("TESTING: ONLINE UPCOMING MARK & PRACTICE DIALOGUE POSITION")
	print("==========================================================")

	# --- TEST 1: Practice Mode Dialogue Hinged at Bottom ---
	print("\n--- [TEST 1] Practice Mode Dialogue Hinged Position ---")
	var prac_scene = load("res://Scenes/practice_mode.tscn")
	assert(prac_scene != null, "practice_mode.tscn must load successfully")
	var prac = prac_scene.instantiate()
	add_child(prac)
	await get_tree().process_frame

	var banner = prac.get_node("AcademyHUD/InstructorBanner") as PanelContainer
	assert(banner != null, "InstructorBanner must exist in AcademyHUD")
	
	print("  InstructorBanner anchor_top: ", banner.anchor_top, " | anchor_bottom: ", banner.anchor_bottom)
	print("  InstructorBanner offset_top: ", banner.offset_top, " | offset_bottom: ", banner.offset_bottom)
	
	# Verify that the banner is anchored to bottom (anchor_top == 1.0, anchor_bottom == 1.0)
	assert(banner.anchor_top == 1.0 and banner.anchor_bottom == 1.0, "InstructorBanner MUST be anchored to bottom (1.0)!")
	# Verify that offset_top is negative (e.g. -105 to -15)
	assert(banner.offset_top < 0.0, "InstructorBanner offset_top must be negative relative to bottom anchor!")
	
	# Verify top half of viewport (Y = 80 to 200) has NO obstruction from dialogue
	var global_rect = banner.get_global_rect()
	print("  InstructorBanner Global Rect: ", global_rect)
	assert(global_rect.position.y >= 550.0, "InstructorBanner Y must be at the bottom (>= 550), not blocking upper corridor (got %f)!" % global_rect.position.y)
	print("  ✓ Practice mode dialogue is hinged at the bottom! Top spawn zone is completely clear for incoming meteors/ships.")

	prac.queue_free()
	await get_tree().process_frame

	# --- TEST 2: Multiplayer Online Room Code Disabled with Upcoming Feature ---
	print("\n--- [TEST 2] Multiplayer Menu Online Section Disabled ---")
	var mp_scene = load("res://Scenes/Multiplayer/multiplayer_menu.tscn")
	assert(mp_scene != null, "multiplayer_menu.tscn must load successfully")
	var mp_menu = mp_scene.instantiate()
	add_child(mp_menu)
	await get_tree().process_frame

	var online_card = mp_menu.get_node("VBox/SplitCards/OnlineCard") as PanelContainer
	assert(online_card != null, "OnlineCard must exist")
	
	var create_btn = mp_menu.get_node("VBox/SplitCards/OnlineCard/CardVBox/CreateOnlineBtn") as Button
	assert(create_btn != null, "CreateOnlineBtn must exist")
	assert(create_btn.disabled == true, "CreateOnlineBtn MUST be disabled!")
	assert("UPCOMING" in create_btn.text.to_upper(), "CreateOnlineBtn text must mention UPCOMING!")
	print("  ✓ CreateOnlineBtn is disabled with text: ", create_btn.text)

	var join_btn = mp_menu.get_node("VBox/SplitCards/OnlineCard/CardVBox/JoinCodeBox/JoinCodeBtn") as Button
	assert(join_btn != null, "JoinCodeBtn must exist")
	assert(join_btn.disabled == true, "JoinCodeBtn MUST be disabled!")
	assert("UPCOMING" in join_btn.text.to_upper(), "JoinCodeBtn text must mention UPCOMING!")
	print("  ✓ JoinCodeBtn is disabled with text: ", join_btn.text)

	var code_input = mp_menu.get_node("VBox/SplitCards/OnlineCard/CardVBox/JoinCodeBox/CodeInput") as LineEdit
	assert(code_input != null, "CodeInput must exist")
	assert(code_input.editable == false, "CodeInput MUST not be editable!")
	assert("UPCOMING" in code_input.placeholder_text.to_upper(), "CodeInput placeholder must mention UPCOMING!")
	print("  ✓ CodeInput is read-only with placeholder: ", code_input.placeholder_text)

	var card_title = mp_menu.get_node("VBox/SplitCards/OnlineCard/CardVBox/Margin/VBox/CardTitle") as Label
	assert("UPCOMING" in card_title.text.to_upper(), "Online card title must mention UPCOMING!")
	print("  ✓ Card title displays: ", card_title.text)

	var upcoming_badge = mp_menu.get_node_or_null("VBox/SplitCards/OnlineCard/CardVBox/UpcomingBadge")
	assert(upcoming_badge != null, "UpcomingBadge must be present inside OnlineCard")
	print("  ✓ Prominent UpcomingBadge container confirmed!")

	mp_menu.queue_free()
	
	print("\n==========================================================")
	print("ALL VERIFICATIONS PASSED 100%!")
	print("==========================================================")
	get_tree().quit(0)
