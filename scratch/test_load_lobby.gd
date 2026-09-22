extends Node

func _ready():
	print("--- Testing LobbyRoom Scene Instantiation ---")
	var scene = load("res://Scenes/Multiplayer/lobby_room.tscn")
	assert(scene != null, "Failed to load lobby_room.tscn")
	var lobby = scene.instantiate()
	add_child(lobby)
	await get_tree().process_frame
	
	# Test node existence
	assert(lobby.get_node_or_null("VBox/TopBar/LeaveBtn") != null, "LeaveBtn missing")
	assert(lobby.get_node_or_null("VBox/TopBar/RoomBadgeBox/RoomBadgeLabel") != null, "RoomBadgeLabel missing")
	assert(lobby.get_node_or_null("VBox/TopBar/PilotInfoLabel") != null, "PilotInfoLabel missing")
	
	assert(lobby.get_node_or_null("VBox/MainSplit/TeamsSplit/RedWingBox") != null, "RedWingBox missing")
	assert(lobby.get_node_or_null("VBox/MainSplit/TeamsSplit/BlueWingBox") != null, "BlueWingBox missing")
	assert(lobby.get_node_or_null("VBox/MainSplit/TeamsSplit/SpectatorBox") != null, "SpectatorBox missing")
	assert(lobby.get_node_or_null("VBox/MainSplit/TeamsSplit/BottomRowLeft/AddressBadge/AddressLabel") != null, "AddressLabel missing")
	
	assert(lobby.get_node_or_null("VBox/MainSplit/SettingsCard/Margin/MainSettingsVBox/ModeRow/CarouselHBox/CardsHBox/CardKeepTheFlag") != null, "CardKeepTheFlag missing")
	assert(lobby.get_node_or_null("VBox/MainSplit/SettingsCard/Margin/MainSettingsVBox/ModeRow/CarouselHBox/CardsHBox/CardTeamBattle") != null, "CardTeamBattle missing")
	assert(lobby.get_node_or_null("VBox/MainSplit/SettingsCard/Margin/MainSettingsVBox/ModeRow/CarouselHBox/CardsHBox/CardDeathmatch") != null, "CardDeathmatch missing")
	assert(lobby.get_node_or_null("VBox/MainSplit/SettingsCard/Margin/MainSettingsVBox/ModeRow/CarouselHBox/CardsHBox/CardCoopSwarm") != null, "CardCoopSwarm missing")
	
	assert(lobby.get_node_or_null("VBox/MainSplit/SettingsCard/Margin/MainSettingsVBox/SectorRow/SectorSelector/SectorLabel") != null, "SectorLabel missing")
	assert(lobby.get_node_or_null("VBox/MainSplit/SettingsCard/Margin/MainSettingsVBox/AdvanceToggleBtn") != null, "AdvanceToggleBtn missing")
	assert(lobby.get_node_or_null("VBox/MainSplit/SettingsCard/Margin/ModeDetailModal") != null, "ModeDetailModal missing")
	
	assert(lobby.get_node_or_null("VBox/BottomBar/ReadyBtn") != null, "ReadyBtn missing")
	assert(lobby.get_node_or_null("VBox/BottomBar/LaunchBtn") != null, "LaunchBtn missing")
	
	print("  ✓ All LobbyRoom nodes and references verified successfully!")
	
	# Test mode detail modal toggle
	lobby.card_keep_the_flag.emit_signal("pressed")
	assert(lobby.mode_detail_modal.visible == true, "Mode detail modal should open on Keep The Flag click")
	assert(lobby.main_settings_vbox.visible == false, "Main settings should be hidden when detail modal open")
	print("  ✓ Mode detail modal open on card click verified!")
	
	lobby.close_detail_btn.emit_signal("pressed")
	assert(lobby.mode_detail_modal.visible == false, "Mode detail modal should close on close btn")
	assert(lobby.main_settings_vbox.visible == true, "Main settings should be visible after close")
	print("  ✓ Mode detail modal close verified!")
	
	# Test advance settings toggle
	var cur_vis = lobby.advance_settings_panel.visible
	lobby.advance_toggle_btn.emit_signal("pressed")
	assert(lobby.advance_settings_panel.visible != cur_vis, "Advance settings should toggle")
	print("  ✓ Advance settings toggle verified!")
	
	print("--- ALL LOBBY TESTS PASSED! ---")
	get_tree().quit()
