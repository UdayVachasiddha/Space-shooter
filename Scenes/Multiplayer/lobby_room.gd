extends Control

const UI_FONT = preload("res://Graphics/Fonts/kenney_future.ttf")

# Header Nodes
@onready var leave_btn: Button = $VBox/TopBar/LeaveBtn
@onready var room_badge_label: Label = $VBox/TopBar/RoomBadgeBox/RoomBadgeLabel
@onready var pilot_info_label: Label = $VBox/TopBar/PilotInfoLabel

# Teams
@onready var red_slots_container: VBoxContainer = $VBox/MainSplit/TeamsSplit/RedWingBox/VBox/MarginSlots/SlotsContainer
@onready var blue_slots_container: VBoxContainer = $VBox/MainSplit/TeamsSplit/BlueWingBox/VBox/MarginSlots/SlotsContainer
@onready var spec_list_label: Label = $VBox/MainSplit/TeamsSplit/SpectatorBox/Margin/HBox/SpecListLabel
@onready var join_red_btn: Button = $VBox/MainSplit/TeamsSplit/RedWingBox/VBox/Margin/HeaderRow/JoinRedBtn
@onready var join_blue_btn: Button = $VBox/MainSplit/TeamsSplit/BlueWingBox/VBox/Margin/HeaderRow/JoinBlueBtn
@onready var join_spec_btn: Button = $VBox/MainSplit/TeamsSplit/SpectatorBox/Margin/HBox/JoinSpecBtn

# Address badge
@onready var address_label: Label = $VBox/MainSplit/TeamsSplit/BottomRowLeft/AddressBadge/AddressLabel
@onready var copy_addr_btn: Button = $VBox/MainSplit/TeamsSplit/BottomRowLeft/CopyAddrBtn

# Settings Right Panel
@onready var main_settings_vbox: VBoxContainer = $VBox/MainSplit/SettingsCard/Margin/MainSettingsVBox
@onready var prev_mode_btn: Button = $VBox/MainSplit/SettingsCard/Margin/MainSettingsVBox/ModeRow/CarouselHBox/PrevModeBtn
@onready var next_mode_btn: Button = $VBox/MainSplit/SettingsCard/Margin/MainSettingsVBox/ModeRow/CarouselHBox/NextModeBtn

@onready var card_keep_the_flag: Button = $VBox/MainSplit/SettingsCard/Margin/MainSettingsVBox/ModeRow/CarouselHBox/CardsHBox/CardKeepTheFlag
@onready var card_team_battle: Button = $VBox/MainSplit/SettingsCard/Margin/MainSettingsVBox/ModeRow/CarouselHBox/CardsHBox/CardTeamBattle
@onready var card_deathmatch: Button = $VBox/MainSplit/SettingsCard/Margin/MainSettingsVBox/ModeRow/CarouselHBox/CardsHBox/CardDeathmatch
@onready var card_coop_swarm: Button = $VBox/MainSplit/SettingsCard/Margin/MainSettingsVBox/ModeRow/CarouselHBox/CardsHBox/CardCoopSwarm

@onready var sector_prev_btn: Button = $VBox/MainSplit/SettingsCard/Margin/MainSettingsVBox/SectorRow/SectorSelector/SectorPrevBtn
@onready var sector_next_btn: Button = $VBox/MainSplit/SettingsCard/Margin/MainSettingsVBox/SectorRow/SectorSelector/SectorNextBtn
@onready var sector_label: Label = $VBox/MainSplit/SettingsCard/Margin/MainSettingsVBox/SectorRow/SectorSelector/SectorLabel

@onready var advance_toggle_btn: Button = $VBox/MainSplit/SettingsCard/Margin/MainSettingsVBox/AdvanceToggleBtn
@onready var advance_settings_panel: VBoxContainer = $VBox/MainSplit/SettingsCard/Margin/MainSettingsVBox/AdvanceSettingsPanel

@onready var gameplay_presets_hbox: HBoxContainer = $VBox/MainSplit/SettingsCard/Margin/MainSettingsVBox/AdvanceSettingsPanel/GameplayTimeRow/PresetsHBox
@onready var gameplay_display_label: Label = $VBox/MainSplit/SettingsCard/Margin/MainSettingsVBox/AdvanceSettingsPanel/GameplayTimeRow/DisplayBox/DisplayLabel

@onready var respawn_presets_hbox: HBoxContainer = $VBox/MainSplit/SettingsCard/Margin/MainSettingsVBox/AdvanceSettingsPanel/RespawnRow/PresetsHBox
@onready var respawn_display_label: Label = $VBox/MainSplit/SettingsCard/Margin/MainSettingsVBox/AdvanceSettingsPanel/RespawnRow/DisplayBox/DisplayLabel

@onready var friendly_fire_check: CheckBox = $VBox/MainSplit/SettingsCard/Margin/MainSettingsVBox/AdvanceSettingsPanel/FriendlyFireRow/FriendlyFireCheck

# Mode Detail Modal (Image 2)
@onready var mode_detail_modal: VBoxContainer = $VBox/MainSplit/SettingsCard/Margin/ModeDetailModal
@onready var close_detail_btn: Button = $VBox/MainSplit/SettingsCard/Margin/ModeDetailModal/TopRow/CloseDetailBtn
@onready var detail_mode_title: Label = $VBox/MainSplit/SettingsCard/Margin/ModeDetailModal/ModeTitleLabel
@onready var hold_time_presets_hbox: HBoxContainer = $VBox/MainSplit/SettingsCard/Margin/ModeDetailModal/HoldTimeSection/PresetsHBox
@onready var hold_time_display_label: Label = $VBox/MainSplit/SettingsCard/Margin/ModeDetailModal/HoldTimeSection/DisplayBox/DisplayLabel
@onready var warp_respawn_presets_hbox: HBoxContainer = $VBox/MainSplit/SettingsCard/Margin/ModeDetailModal/RespawnSection/PresetsHBox
@onready var warp_respawn_display_label: Label = $VBox/MainSplit/SettingsCard/Margin/ModeDetailModal/RespawnSection/DisplayBox/DisplayLabel

# Bottom Action Controls
@onready var ready_btn: Button = $VBox/BottomBar/ReadyBtn
@onready var launch_btn: Button = $VBox/BottomBar/LaunchBtn
@onready var event_feed_label: Label = $VBox/BottomBar/EventFeedBox/Margin/EventLabel

const MODES: Array[String] = ["keep_the_flag", "team_battle", "deathmatch", "coop_survival"]
const GAMEPLAY_PRESETS: Array[int] = [15, 20, 30, 40]
const RESPAWN_PRESETS: Array[int] = [2, 3, 5, 8, 10]
const HOLD_TIME_PRESETS: Array[int] = [10, 20, 30, 40, 50, 60, 90]

var current_mode_index: int = 0
var copy_feedback_timer: float = 0.0

func _ready():
	_setup_fonts()
	_setup_presets()
	_update_header_badges()
	_apply_host_permissions()
	
	mode_detail_modal.visible = false
	main_settings_vbox.visible = true
	
	# Connect Button signals
	leave_btn.pressed.connect(_on_leave_pressed)
	copy_addr_btn.pressed.connect(_on_copy_addr_pressed)
	join_red_btn.pressed.connect(func(): MultiplayerManager.request_team_change("red"))
	join_blue_btn.pressed.connect(func(): MultiplayerManager.request_team_change("blue"))
	join_spec_btn.pressed.connect(func(): MultiplayerManager.request_team_change("spectator"))
	ready_btn.pressed.connect(_on_ready_pressed)
	launch_btn.pressed.connect(_on_launch_pressed)
	
	# Carousel Buttons
	prev_mode_btn.pressed.connect(func(): _cycle_mode(-1))
	next_mode_btn.pressed.connect(func(): _cycle_mode(1))
	
	card_keep_the_flag.pressed.connect(func(): _on_mode_card_clicked("keep_the_flag"))
	card_team_battle.pressed.connect(func(): _on_mode_card_clicked("team_battle"))
	card_deathmatch.pressed.connect(func(): _on_mode_card_clicked("deathmatch"))
	card_coop_swarm.pressed.connect(func(): _on_mode_card_clicked("coop_survival"))
	
	# Sector selector
	sector_prev_btn.pressed.connect(func(): _cycle_sector(-1))
	sector_next_btn.pressed.connect(func(): _cycle_sector(1))
	
	# Advance toggle
	advance_toggle_btn.pressed.connect(_on_advance_toggle_pressed)
	friendly_fire_check.toggled.connect(_on_friendly_fire_toggled)
	
	# Detail Modal Close
	close_detail_btn.pressed.connect(func():
		mode_detail_modal.visible = false
		main_settings_vbox.visible = true
	)
	
	# Connect Networking signals
	MultiplayerManager.roster_updated.connect(_render_roster)
	MultiplayerManager.lobby_settings_updated.connect(_sync_settings_to_ui)
	MultiplayerManager.event_feed_posted.connect(_post_event_feed)
	MultiplayerManager.server_disconnected.connect(_on_server_disconnected)
	
	_sync_settings_to_ui(MultiplayerManager.match_settings)
	_render_roster()

func _setup_fonts():
	if UI_FONT:
		room_badge_label.add_theme_font_override("font", UI_FONT)
		room_badge_label.add_theme_font_size_override("font_size", 14)
		pilot_info_label.add_theme_font_override("font", UI_FONT)
		pilot_info_label.add_theme_font_size_override("font_size", 13)
		address_label.add_theme_font_override("font", UI_FONT)
		address_label.add_theme_font_size_override("font_size", 12)
		$VBox/MainSplit/SettingsCard/Margin/MainSettingsVBox/Header/Title.add_theme_font_override("font", UI_FONT)
		$VBox/MainSplit/SettingsCard/Margin/MainSettingsVBox/Header/Title.add_theme_font_size_override("font_size", 15)
		detail_mode_title.add_theme_font_override("font", UI_FONT)
		detail_mode_title.add_theme_font_size_override("font_size", 16)

func _setup_presets():
	# Gameplay time presets
	for child in gameplay_presets_hbox.get_children():
		child.queue_free()
	for minutes in GAMEPLAY_PRESETS:
		var btn = Button.new()
		btn.text = str(minutes)
		btn.custom_minimum_size = Vector2(38, 26)
		btn.add_theme_font_size_override("font_size", 11)
		btn.pressed.connect(func(): _set_gameplay_time(minutes))
		gameplay_presets_hbox.add_child(btn)
		
	# Respawn Delay presets
	for child in respawn_presets_hbox.get_children():
		child.queue_free()
	for sec in RESPAWN_PRESETS:
		var btn = Button.new()
		btn.text = str(sec)
		btn.custom_minimum_size = Vector2(38, 26)
		btn.add_theme_font_size_override("font_size", 11)
		btn.pressed.connect(func(): _set_respawn_delay(sec))
		respawn_presets_hbox.add_child(btn)
		
	# Flag Hold Time presets (Detail Modal)
	for child in hold_time_presets_hbox.get_children():
		child.queue_free()
	for sec in HOLD_TIME_PRESETS:
		var btn = Button.new()
		btn.text = "%dS" % sec
		btn.custom_minimum_size = Vector2(38, 26)
		btn.add_theme_font_size_override("font_size", 11)
		btn.pressed.connect(func(): _set_hold_time(sec))
		hold_time_presets_hbox.add_child(btn)
		
	# Warp Respawn presets (Detail Modal)
	for child in warp_respawn_presets_hbox.get_children():
		child.queue_free()
	for sec in RESPAWN_PRESETS:
		var btn = Button.new()
		btn.text = "%dS" % sec
		btn.custom_minimum_size = Vector2(38, 26)
		btn.add_theme_font_size_override("font_size", 11)
		btn.pressed.connect(func(): _set_respawn_delay(sec))
		warp_respawn_presets_hbox.add_child(btn)

func _update_header_badges():
	room_badge_label.text = "LOCAL LAN SQUADRON"
	
	var my_ship = Global.equipped_ship.to_upper()
	var my_callsign = MultiplayerManager._get_local_callsign().to_upper()
	pilot_info_label.text = "PILOT: %s %s" % [my_callsign, my_ship]
	
	# Display actual reachable host LAN IP
	var h_ip = MultiplayerManager.host_address
	if h_ip.is_empty() or h_ip == "127.0.0.1":
		h_ip = MultiplayerManager.get_local_lan_ip()
	address_label.text = "ADDRESS: %s:%d" % [h_ip, MultiplayerManager.host_port]

func _apply_host_permissions():
	var is_host = MultiplayerManager.is_host
	prev_mode_btn.disabled = not is_host
	next_mode_btn.disabled = not is_host
	card_keep_the_flag.disabled = not is_host
	card_team_battle.disabled = not is_host
	card_deathmatch.disabled = not is_host
	card_coop_swarm.disabled = not is_host
	sector_prev_btn.disabled = not is_host
	sector_next_btn.disabled = not is_host
	friendly_fire_check.disabled = not is_host
	launch_btn.visible = is_host
	
	for c in gameplay_presets_hbox.get_children():
		if c is Button: c.disabled = not is_host
	for c in respawn_presets_hbox.get_children():
		if c is Button: c.disabled = not is_host
	for c in hold_time_presets_hbox.get_children():
		if c is Button: c.disabled = not is_host
	for c in warp_respawn_presets_hbox.get_children():
		if c is Button: c.disabled = not is_host

func _process(delta: float):
	if copy_feedback_timer > 0.0:
		copy_feedback_timer -= delta
		if copy_feedback_timer <= 0.0:
			copy_addr_btn.text = "📋"

# --- Roster Rendering (3v3 Grid) ---

func _render_roster():
	_render_team_slots("red", red_slots_container)
	_render_team_slots("blue", blue_slots_container)
	_render_spectators()
	_update_ready_button_state()

func _render_team_slots(team_name: String, container: VBoxContainer):
	for c in container.get_children():
		c.queue_free()
	
	var team_players = []
	for p in MultiplayerManager.players.values():
		if p.get("team", "") == team_name:
			team_players.append(p)
	
	for i in range(3):
		var slot_panel = PanelContainer.new()
		var sb = StyleBoxFlat.new()
		sb.corner_radius_bottom_left = 6
		sb.corner_radius_bottom_right = 6
		sb.corner_radius_top_left = 6
		sb.corner_radius_top_right = 6
		sb.content_margin_bottom = 6
		sb.content_margin_top = 6
		sb.content_margin_left = 10
		sb.content_margin_right = 10
		
		var hbox = HBoxContainer.new()
		hbox.add_theme_constant_override("separation", 10)
		
		if i < team_players.size():
			var p = team_players[i]
			var is_p_ready = p.get("is_ready", false)
			var is_p_host = p.get("is_host", false)
			
			if team_name == "red":
				sb.bg_color = Color(0.24, 0.06, 0.08, 0.9)
				sb.border_color = Color(0.9, 0.25, 0.25, 0.85)
			else:
				sb.bg_color = Color(0.06, 0.14, 0.26, 0.9)
				sb.border_color = Color(0.25, 0.55, 0.95, 0.85)
			sb.border_width_bottom = 1
			sb.border_width_top = 1
			sb.border_width_left = 1
			sb.border_width_right = 1
			
			# Ship icon preview
			var ship_tex_rect = TextureRect.new()
			ship_tex_rect.custom_minimum_size = Vector2(36, 36)
			ship_tex_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			ship_tex_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			var ship_id = p.get("ship_id", "vanguard")
			var skin_id = p.get("skin_id", "red")
			var ship_data = Global.SHIPS.get(ship_id, Global.SHIPS["vanguard"])
			var skin_path = ship_data["skins"].get(skin_id, ship_data["skins"].values()[0])
			if ResourceLoader.exists(skin_path):
				ship_tex_rect.texture = load(skin_path)
			hbox.add_child(ship_tex_rect)
			
			# Callsign & Subsystem info
			var vbox = VBoxContainer.new()
			vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			
			var name_lbl = Label.new()
			var crown = " 👑" if is_p_host else ""
			name_lbl.text = p.get("callsign", "Pilot") + crown
			name_lbl.add_theme_font_size_override("font_size", 13)
			name_lbl.add_theme_color_override("font_color", Color(0.95, 0.98, 1))
			vbox.add_child(name_lbl)
			
			var class_lbl = Label.new()
			class_lbl.text = "%s [%s]" % [ship_data.get("name", "STARFIGHTER").to_upper(), skin_id.to_upper()]
			class_lbl.add_theme_font_size_override("font_size", 10)
			class_lbl.add_theme_color_override("font_color", Color(0.8, 0.5, 0.5) if team_name == "red" else Color(0.4, 0.7, 0.9))
			vbox.add_child(class_lbl)
			hbox.add_child(vbox)
			
			# Ready badge
			var ready_lbl = Label.new()
			ready_lbl.text = "READY ✨" if is_p_ready else "PREPARING..."
			ready_lbl.add_theme_font_size_override("font_size", 11)
			ready_lbl.add_theme_color_override("font_color", Color(0.3, 0.95, 0.5) if is_p_ready else Color(0.65, 0.7, 0.78))
			hbox.add_child(ready_lbl)
		else:
			# Vacant berth
			sb.bg_color = Color(0.04, 0.06, 0.1, 0.45)
			sb.border_color = Color(0.16, 0.24, 0.38, 0.5)
			sb.border_width_bottom = 1
			sb.border_width_top = 1
			sb.border_width_left = 1
			sb.border_width_right = 1
			
			var empty_lbl = Label.new()
			empty_lbl.text = "VACANT FIGHTER BERTH (SLOT %d)" % (i + 1)
			empty_lbl.add_theme_font_size_override("font_size", 12)
			empty_lbl.add_theme_color_override("font_color", Color(0.4, 0.52, 0.65))
			hbox.add_child(empty_lbl)
		
		slot_panel.add_theme_stylebox_override("panel", sb)
		slot_panel.add_child(hbox)
		container.add_child(slot_panel)

func _render_spectators():
	var specs = []
	for p in MultiplayerManager.players.values():
		if p.get("team", "") == "spectator":
			specs.append(p.get("callsign", "Pilot"))
	
	if specs.is_empty():
		spec_list_label.text = "NO PILOTS IN RESERVE SPECTATOR ORBIT."
	else:
		spec_list_label.text = "RESERVE: " + ", ".join(specs)

func _update_ready_button_state():
	var my_id = multiplayer.get_unique_id()
	if MultiplayerManager.players.has(my_id):
		var am_ready = MultiplayerManager.players[my_id].get("is_ready", false)
		ready_btn.text = "READY ✨" if am_ready else "READY UP"
		if am_ready:
			ready_btn.add_theme_color_override("font_color", Color(0.3, 0.95, 0.5))
		else:
			ready_btn.add_theme_color_override("font_color", Color(1, 1, 1))

# --- Settings Synchronization & Carousel ---

func _sync_settings_to_ui(settings: Dictionary):
	var m = settings.get("game_mode", "keep_the_flag")
	current_mode_index = MODES.find(m)
	if current_mode_index == -1:
		current_mode_index = 0
	_highlight_selected_mode_card(m)
	
	var sec = settings.get("sector", 4)
	sector_label.text = "SECTOR %d" % sec
	
	var g_time = settings.get("gameplay_time", 20)
	gameplay_display_label.text = "%d MIN" % g_time
	
	var respawn = settings.get("respawn_delay", 2)
	respawn_display_label.text = "%d SEC" % respawn
	warp_respawn_display_label.text = str(respawn)
	
	var hold = settings.get("flag_hold_time", 40)
	hold_time_display_label.text = str(hold)
	
	friendly_fire_check.button_pressed = settings.get("friendly_fire", false)

func _highlight_selected_mode_card(mode_key: String):
	var cards = {
		"keep_the_flag": card_keep_the_flag,
		"team_battle": card_team_battle,
		"deathmatch": card_deathmatch,
		"coop_survival": card_coop_swarm
	}
	for k in cards.keys():
		var btn: Button = cards[k]
		if k == mode_key:
			var sb = StyleBoxFlat.new()
			sb.bg_color = Color(0.08, 0.16, 0.28, 0.9)
			sb.border_width_bottom = 2
			sb.border_width_top = 2
			sb.border_width_left = 2
			sb.border_width_right = 2
			sb.border_color = Color(1.0, 0.8, 0.2, 0.9)
			sb.corner_radius_bottom_left = 6
			sb.corner_radius_bottom_right = 6
			sb.corner_radius_top_left = 6
			sb.corner_radius_top_right = 6
			btn.add_theme_stylebox_override("normal", sb)
		else:
			var sb = StyleBoxFlat.new()
			sb.bg_color = Color(0.04, 0.07, 0.12, 0.7)
			sb.border_width_bottom = 1
			sb.border_width_top = 1
			sb.border_width_left = 1
			sb.border_width_right = 1
			sb.border_color = Color(0.2, 0.32, 0.48, 0.5)
			sb.corner_radius_bottom_left = 6
			sb.corner_radius_bottom_right = 6
			sb.corner_radius_top_left = 6
			sb.corner_radius_top_right = 6
			btn.add_theme_stylebox_override("normal", sb)

func _cycle_mode(direction: int):
	if not MultiplayerManager.is_host:
		return
	current_mode_index = (current_mode_index + direction + MODES.size()) % MODES.size()
	var new_mode = MODES[current_mode_index]
	MultiplayerManager.update_match_setting("game_mode", new_mode)

func _on_mode_card_clicked(mode_key: String):
	if MultiplayerManager.is_host:
		MultiplayerManager.update_match_setting("game_mode", mode_key)
	
	# Open mode detail modal (matching Image 2)
	detail_mode_title.text = MultiplayerManager.MODE_NAMES.get(mode_key, mode_key.to_upper())
	main_settings_vbox.visible = false
	mode_detail_modal.visible = true

func _cycle_sector(direction: int):
	if not MultiplayerManager.is_host:
		return
	var cur_sec = MultiplayerManager.match_settings.get("sector", 4)
	var next_sec = ((cur_sec - 1 + direction + 4) % 4) + 1
	MultiplayerManager.update_match_setting("sector", next_sec)

func _on_advance_toggle_pressed():
	advance_settings_panel.visible = not advance_settings_panel.visible
	advance_toggle_btn.text = "ADVANCE SETTING ⌵" if advance_settings_panel.visible else "ADVANCE SETTING ›"

func _set_gameplay_time(minutes: int):
	if not MultiplayerManager.is_host:
		return
	MultiplayerManager.update_match_setting("gameplay_time", minutes)

func _set_respawn_delay(sec: int):
	if not MultiplayerManager.is_host:
		return
	MultiplayerManager.update_match_setting("respawn_delay", sec)

func _set_hold_time(sec: int):
	if not MultiplayerManager.is_host:
		return
	MultiplayerManager.update_match_setting("flag_hold_time", sec)

func _on_friendly_fire_toggled(toggled_on: bool):
	if not MultiplayerManager.is_host:
		return
	MultiplayerManager.update_match_setting("friendly_fire", toggled_on)

# --- Button Actions ---

func _on_copy_addr_pressed():
	var h_ip = MultiplayerManager.host_address
	if h_ip.is_empty() or h_ip == "127.0.0.1":
		h_ip = MultiplayerManager.get_local_lan_ip()
	var addr_str = "%s:%d" % [h_ip, MultiplayerManager.host_port]
	DisplayServer.clipboard_set(addr_str)
	copy_addr_btn.text = "✓"
	copy_feedback_timer = 2.0

func _on_ready_pressed():
	MultiplayerManager.toggle_ready()

func _on_launch_pressed():
	if not MultiplayerManager.is_host:
		return
	MultiplayerManager.start_match()

func _on_leave_pressed():
	MultiplayerManager.disconnect_game()
	get_tree().change_scene_to_file("res://Scenes/Multiplayer/multiplayer_menu.tscn")

func _on_server_disconnected():
	get_tree().change_scene_to_file("res://Scenes/Multiplayer/multiplayer_menu.tscn")

func _post_event_feed(msg: String, col_hex: String):
	event_feed_label.text = msg
	event_feed_label.add_theme_color_override("font_color", Color.from_string(col_hex, Color.WHITE))
