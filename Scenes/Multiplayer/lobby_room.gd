extends Control

const UI_FONT = preload("res://Graphics/Fonts/kenney_future.ttf")

# Header Nodes
@onready var leave_btn: Button = $VBox/TopBar/LeaveBtn
@onready var room_badge_label: Label = $VBox/TopBar/RoomBadgeBox/RoomBadgeLabel
@onready var pilot_info_btn: Button = $VBox/TopBar/PilotInfoBtn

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
@onready var card_random_mode: Button = $VBox/MainSplit/SettingsCard/Margin/MainSettingsVBox/ModeRow/CarouselHBox/CardsHBox/CardRandomMode
@onready var mode_edit_context_btn: Button = $VBox/MainSplit/SettingsCard/Margin/MainSettingsVBox/ModeRow/ModeEditContextBtn

@onready var sector_selector: HBoxContainer = $VBox/MainSplit/SettingsCard/Margin/MainSettingsVBox/SectorRow/SectorSelector
@onready var sector_prev_btn: Button = $VBox/MainSplit/SettingsCard/Margin/MainSettingsVBox/SectorRow/SectorSelector/SectorPrevBtn
@onready var sector_next_btn: Button = $VBox/MainSplit/SettingsCard/Margin/MainSettingsVBox/SectorRow/SectorSelector/SectorNextBtn
@onready var sector_label: Label = $VBox/MainSplit/SettingsCard/Margin/MainSettingsVBox/SectorRow/SectorSelector/SectorLabel

@onready var advance_toggle_btn: Button = $VBox/MainSplit/SettingsCard/Margin/MainSettingsVBox/AdvanceToggleBtn
@onready var advance_settings_panel: VBoxContainer = $VBox/MainSplit/SettingsCard/Margin/MainSettingsVBox/AdvanceSettingsPanel

@onready var gameplay_presets_hbox: HBoxContainer = $VBox/MainSplit/SettingsCard/Margin/MainSettingsVBox/AdvanceSettingsPanel/GameplayTimeRow/PresetsHBox
@onready var gameplay_time_input: LineEdit = $VBox/MainSplit/SettingsCard/Margin/MainSettingsVBox/AdvanceSettingsPanel/GameplayTimeRow/GameplayTimeInput

@onready var respawn_presets_hbox: HBoxContainer = $VBox/MainSplit/SettingsCard/Margin/MainSettingsVBox/AdvanceSettingsPanel/RespawnRow/PresetsHBox
@onready var respawn_delay_input: LineEdit = $VBox/MainSplit/SettingsCard/Margin/MainSettingsVBox/AdvanceSettingsPanel/RespawnRow/RespawnDelayInput

@onready var friendly_fire_check: CheckBox = $VBox/MainSplit/SettingsCard/Margin/MainSettingsVBox/AdvanceSettingsPanel/FriendlyFireRow/FriendlyFireCheck

# Mode Detail Modal
@onready var mode_detail_modal: VBoxContainer = $VBox/MainSplit/SettingsCard/Margin/ModeDetailModal
@onready var close_detail_btn: Button = $VBox/MainSplit/SettingsCard/Margin/ModeDetailModal/TopRow/CloseDetailBtn
@onready var preview_image: TextureRect = $VBox/MainSplit/SettingsCard/Margin/ModeDetailModal/PreviewImage
@onready var detail_mode_title: Label = $VBox/MainSplit/SettingsCard/Margin/ModeDetailModal/ModeTitleLabel

# Detail Modal Sub-sections
@onready var ktf_section: VBoxContainer = $VBox/MainSplit/SettingsCard/Margin/ModeDetailModal/KTFSection
@onready var hold_presets_hbox: HBoxContainer = $VBox/MainSplit/SettingsCard/Margin/ModeDetailModal/KTFSection/HoldPresetsHBox
@onready var hold_time_input: LineEdit = $VBox/MainSplit/SettingsCard/Margin/ModeDetailModal/KTFSection/HoldTimeInput
@onready var radius_presets_hbox: HBoxContainer = $VBox/MainSplit/SettingsCard/Margin/ModeDetailModal/KTFSection/RadiusPresetsHBox
@onready var radius_input: LineEdit = $VBox/MainSplit/SettingsCard/Margin/ModeDetailModal/KTFSection/RadiusInput

@onready var team_battle_section: VBoxContainer = $VBox/MainSplit/SettingsCard/Margin/ModeDetailModal/TeamBattleSection
@onready var team_kill_presets_hbox: HBoxContainer = $VBox/MainSplit/SettingsCard/Margin/ModeDetailModal/TeamBattleSection/TeamKillPresetsHBox
@onready var team_kill_input: LineEdit = $VBox/MainSplit/SettingsCard/Margin/ModeDetailModal/TeamBattleSection/TeamKillInput

@onready var ffa_section: VBoxContainer = $VBox/MainSplit/SettingsCard/Margin/ModeDetailModal/FFASection
@onready var ffa_kill_presets_hbox: HBoxContainer = $VBox/MainSplit/SettingsCard/Margin/ModeDetailModal/FFASection/FFAKillPresetsHBox
@onready var ffa_kill_input: LineEdit = $VBox/MainSplit/SettingsCard/Margin/ModeDetailModal/FFASection/FFAKillInput

@onready var coop_section: VBoxContainer = $VBox/MainSplit/SettingsCard/Margin/ModeDetailModal/CoopSection
@onready var waves_presets_hbox: HBoxContainer = $VBox/MainSplit/SettingsCard/Margin/ModeDetailModal/CoopSection/WavesPresetsHBox
@onready var waves_input: LineEdit = $VBox/MainSplit/SettingsCard/Margin/ModeDetailModal/CoopSection/WavesInput

@onready var modal_respawn_section: VBoxContainer = $VBox/MainSplit/SettingsCard/Margin/ModeDetailModal/RespawnSection
@onready var modal_respawn_presets_hbox: HBoxContainer = $VBox/MainSplit/SettingsCard/Margin/ModeDetailModal/RespawnSection/PresetsHBox
@onready var modal_respawn_input: LineEdit = $VBox/MainSplit/SettingsCard/Margin/ModeDetailModal/RespawnSection/RespawnInput

# Callsign Modal
@onready var callsign_modal: ColorRect = $CallsignModal
@onready var callsign_input: LineEdit = $CallsignModal/Panel/VBox/CallsignInput
@onready var callsign_save_btn: Button = $CallsignModal/Panel/VBox/InputRow/SaveBtn
@onready var callsign_cancel_btn: Button = $CallsignModal/Panel/VBox/InputRow/CancelBtn

# Bottom Action Controls
@onready var ready_btn: Button = $VBox/BottomBar/ReadyBtn
@onready var launch_btn: Button = $VBox/BottomBar/LaunchBtn
@onready var event_feed_label: Label = $VBox/BottomBar/EventFeedBox/Margin/EventLabel

const MODES: Array[String] = ["keep_the_flag", "team_battle", "deathmatch", "coop_survival"]
const GAMEPLAY_PRESETS: Array[int] = [15, 20, 30, 40]
const RESPAWN_PRESETS: Array[int] = [2, 3, 5, 8, 10]
const HOLD_TIME_PRESETS: Array[int] = [10, 20, 30, 40, 50, 60, 90]
const RADIUS_PRESETS: Array[int] = [150, 220, 300, 400]
const KILL_PRESETS: Array[int] = [10, 15, 20, 25, 30]
const WAVES_PRESETS: Array[int] = [5, 10, 15, 20]

var current_mode_index: int = 0
var copy_feedback_timer: float = 0.0
var targeted_edit_mode: String = ""

func _ready():
	_setup_fonts()
	_setup_presets()
	_update_header_badges()
	_apply_host_permissions()
	
	mode_detail_modal.visible = false
	main_settings_vbox.visible = true
	mode_edit_context_btn.visible = false
	callsign_modal.visible = false
	
	# Connect Button signals
	leave_btn.pressed.connect(_on_leave_pressed)
	copy_addr_btn.pressed.connect(_on_copy_addr_pressed)
	join_red_btn.pressed.connect(func(): MultiplayerManager.request_team_change("red"))
	join_blue_btn.pressed.connect(func(): MultiplayerManager.request_team_change("blue"))
	join_spec_btn.pressed.connect(func(): MultiplayerManager.request_team_change("spectator"))
	ready_btn.pressed.connect(_on_ready_pressed)
	launch_btn.pressed.connect(_on_launch_pressed)
	pilot_info_btn.pressed.connect(_on_pilot_info_pressed)
	
	# Callsign Modal
	callsign_save_btn.pressed.connect(_on_save_callsign_pressed)
	callsign_cancel_btn.pressed.connect(func(): callsign_modal.visible = false)
	callsign_input.text_submitted.connect(func(_t): _on_save_callsign_pressed())
	
	# Carousel Buttons
	prev_mode_btn.pressed.connect(func(): _cycle_mode(-1))
	next_mode_btn.pressed.connect(func(): _cycle_mode(1))
	
	# Mode Cards left vs right click
	_setup_card_input(card_keep_the_flag, "keep_the_flag")
	_setup_card_input(card_team_battle, "team_battle")
	_setup_card_input(card_deathmatch, "deathmatch")
	_setup_card_input(card_coop_swarm, "coop_survival")
	_setup_card_input(card_random_mode, "random")
	
	mode_edit_context_btn.pressed.connect(_on_mode_edit_context_pressed)
	
	# Sector selector buttons and half-click
	sector_prev_btn.pressed.connect(func(): _cycle_sector(-1))
	sector_next_btn.pressed.connect(func(): _cycle_sector(1))
	sector_label.gui_input.connect(_on_sector_label_gui_input)
	sector_label.mouse_filter = Control.MOUSE_FILTER_STOP
	
	# Advance toggle & editable inputs
	advance_toggle_btn.pressed.connect(_on_advance_toggle_pressed)
	friendly_fire_check.toggled.connect(_on_friendly_fire_toggled)
	
	gameplay_time_input.text_submitted.connect(_on_gameplay_time_submitted)
	gameplay_time_input.focus_exited.connect(func(): _on_gameplay_time_submitted(gameplay_time_input.text))
	
	respawn_delay_input.text_submitted.connect(_on_respawn_delay_submitted)
	respawn_delay_input.focus_exited.connect(func(): _on_respawn_delay_submitted(respawn_delay_input.text))
	
	# Detail Modal Inputs
	close_detail_btn.pressed.connect(func():
		mode_detail_modal.visible = false
		main_settings_vbox.visible = true
	)
	
	hold_time_input.text_submitted.connect(_on_hold_time_submitted)
	radius_input.text_submitted.connect(_on_radius_submitted)
	team_kill_input.text_submitted.connect(_on_team_kill_submitted)
	ffa_kill_input.text_submitted.connect(_on_ffa_kill_submitted)
	waves_input.text_submitted.connect(_on_waves_submitted)
	modal_respawn_input.text_submitted.connect(_on_respawn_delay_submitted)
	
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
		pilot_info_btn.add_theme_font_override("font", UI_FONT)
		pilot_info_btn.add_theme_font_size_override("font_size", 13)
		address_label.add_theme_font_override("font", UI_FONT)
		address_label.add_theme_font_size_override("font_size", 12)
		$VBox/MainSplit/SettingsCard/Margin/MainSettingsVBox/Header/Title.add_theme_font_override("font", UI_FONT)
		$VBox/MainSplit/SettingsCard/Margin/MainSettingsVBox/Header/Title.add_theme_font_size_override("font_size", 15)
		detail_mode_title.add_theme_font_override("font", UI_FONT)
		detail_mode_title.add_theme_font_size_override("font_size", 15)

func _setup_presets():
	# Advance panel Gameplay time presets
	for child in gameplay_presets_hbox.get_children():
		child.queue_free()
	for minutes in GAMEPLAY_PRESETS:
		var btn = Button.new()
		btn.text = str(minutes)
		btn.custom_minimum_size = Vector2(36, 26)
		btn.add_theme_font_size_override("font_size", 11)
		btn.pressed.connect(func(): _set_gameplay_time(minutes))
		gameplay_presets_hbox.add_child(btn)
		
	# Advance panel Respawn Delay presets
	for child in respawn_presets_hbox.get_children():
		child.queue_free()
	for sec in RESPAWN_PRESETS:
		var btn = Button.new()
		btn.text = str(sec)
		btn.custom_minimum_size = Vector2(36, 26)
		btn.add_theme_font_size_override("font_size", 11)
		btn.pressed.connect(func(): _set_respawn_delay(sec))
		respawn_presets_hbox.add_child(btn)
		
	# Detail Modal: KTF Hold Time presets
	for child in hold_presets_hbox.get_children():
		child.queue_free()
	for sec in HOLD_TIME_PRESETS:
		var btn = Button.new()
		btn.text = "%dS" % sec
		btn.custom_minimum_size = Vector2(36, 24)
		btn.add_theme_font_size_override("font_size", 10)
		btn.pressed.connect(func(): _set_hold_time(sec))
		hold_presets_hbox.add_child(btn)
		
	# Detail Modal: KTF Radius presets
	for child in radius_presets_hbox.get_children():
		child.queue_free()
	for rad in RADIUS_PRESETS:
		var btn = Button.new()
		btn.text = "%dPX" % rad
		btn.custom_minimum_size = Vector2(44, 24)
		btn.add_theme_font_size_override("font_size", 10)
		btn.pressed.connect(func(): _set_flag_radius(rad))
		radius_presets_hbox.add_child(btn)
		
	# Detail Modal: Team Kill presets
	for child in team_kill_presets_hbox.get_children():
		child.queue_free()
	for k in KILL_PRESETS:
		var btn = Button.new()
		btn.text = str(k)
		btn.custom_minimum_size = Vector2(36, 24)
		btn.add_theme_font_size_override("font_size", 10)
		btn.pressed.connect(func(): _set_team_target_kills(k))
		team_kill_presets_hbox.add_child(btn)
		
	# Detail Modal: FFA Kill presets
	for child in ffa_kill_presets_hbox.get_children():
		child.queue_free()
	for k in KILL_PRESETS:
		var btn = Button.new()
		btn.text = str(k)
		btn.custom_minimum_size = Vector2(36, 24)
		btn.add_theme_font_size_override("font_size", 10)
		btn.pressed.connect(func(): _set_ffa_target_kills(k))
		ffa_kill_presets_hbox.add_child(btn)
		
	# Detail Modal: Coop Waves presets
	for child in waves_presets_hbox.get_children():
		child.queue_free()
	for w in WAVES_PRESETS:
		var btn = Button.new()
		btn.text = str(w)
		btn.custom_minimum_size = Vector2(36, 24)
		btn.add_theme_font_size_override("font_size", 10)
		btn.pressed.connect(func(): _set_coop_waves(w))
		waves_presets_hbox.add_child(btn)
		
	# Detail Modal: Warp Respawn presets
	for child in modal_respawn_presets_hbox.get_children():
		child.queue_free()
	for sec in RESPAWN_PRESETS:
		var btn = Button.new()
		btn.text = "%dS" % sec
		btn.custom_minimum_size = Vector2(36, 24)
		btn.add_theme_font_size_override("font_size", 10)
		btn.pressed.connect(func(): _set_respawn_delay(sec))
		modal_respawn_presets_hbox.add_child(btn)

func _update_header_badges():
	room_badge_label.text = "LOCAL LAN SQUADRON"
	
	var my_ship = Global.equipped_ship.to_upper()
	var my_callsign = MultiplayerManager._get_local_callsign().to_upper()
	pilot_info_btn.text = "PILOT: %s %s ✏️" % [my_callsign, my_ship]
	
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
	card_random_mode.disabled = not is_host
	sector_prev_btn.disabled = not is_host
	sector_next_btn.disabled = not is_host
	friendly_fire_check.disabled = not is_host
	launch_btn.visible = is_host
	
	gameplay_time_input.editable = is_host
	respawn_delay_input.editable = is_host
	hold_time_input.editable = is_host
	radius_input.editable = is_host
	team_kill_input.editable = is_host
	ffa_kill_input.editable = is_host
	waves_input.editable = is_host
	modal_respawn_input.editable = is_host

func _process(delta: float):
	if copy_feedback_timer > 0.0:
		copy_feedback_timer -= delta
		if copy_feedback_timer <= 0.0:
			copy_addr_btn.text = "📋"

# --- Callsign Editing ---

func _on_pilot_info_pressed():
	callsign_input.text = MultiplayerManager._get_local_callsign()
	callsign_modal.visible = true
	callsign_input.grab_focus()

func _on_save_callsign_pressed():
	var new_name = callsign_input.text.strip_edges()
	if not new_name.is_empty():
		MultiplayerManager.set_local_callsign(new_name)
		_update_header_badges()
	callsign_modal.visible = false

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
			
			var ready_lbl = Label.new()
			ready_lbl.text = "READY ✨" if is_p_ready else "PREPARING..."
			ready_lbl.add_theme_font_size_override("font_size", 11)
			ready_lbl.add_theme_color_override("font_color", Color(0.3, 0.95, 0.5) if is_p_ready else Color(0.65, 0.7, 0.78))
			hbox.add_child(ready_lbl)
		else:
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

# --- Sector Selection ---

func _on_sector_label_gui_input(event: InputEvent):
	if not MultiplayerManager.is_host:
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if event.position.x < sector_label.size.x / 2.0:
			_cycle_sector(-1)
		else:
			_cycle_sector(1)

func _cycle_sector(direction: int):
	if not MultiplayerManager.is_host:
		return
	var cur_sec = MultiplayerManager.match_settings.get("sector", 4)
	var next_sec = ((cur_sec - 1 + direction + 4) % 4) + 1
	MultiplayerManager.update_match_setting("sector", next_sec)

# --- Mode Cards Interaction (Left / Right Click) ---

func _setup_card_input(btn: Button, mode_key: String):
	btn.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton and event.pressed:
			if event.button_index == MOUSE_BUTTON_LEFT:
				_on_card_left_clicked(mode_key)
			elif event.button_index == MOUSE_BUTTON_RIGHT:
				_on_card_right_clicked(mode_key)
	)

func _on_card_left_clicked(mode_key: String):
	mode_edit_context_btn.visible = false
	if mode_key == "random":
		_on_random_mode_selected()
		return
	if MultiplayerManager.is_host:
		MultiplayerManager.update_match_setting("game_mode", mode_key)

func _on_card_right_clicked(mode_key: String):
	if mode_key == "random":
		return
	targeted_edit_mode = mode_key
	var friendly = MultiplayerManager.MODE_NAMES.get(mode_key, mode_key.to_upper())
	mode_edit_context_btn.text = "⚙️ EDIT %s SETTINGS" % friendly
	mode_edit_context_btn.visible = true

func _on_mode_edit_context_pressed():
	if targeted_edit_mode.is_empty():
		targeted_edit_mode = MultiplayerManager.match_settings.get("game_mode", "keep_the_flag")
	_open_mode_detail_modal(targeted_edit_mode)

func _on_random_mode_selected():
	var pool = ["keep_the_flag", "team_battle", "deathmatch", "coop_survival"]
	var chosen_mode = pool[randi() % pool.size()]
	var chosen_sector = (randi() % 4) + 1
	
	if MultiplayerManager.is_host:
		MultiplayerManager.update_match_setting("game_mode", chosen_mode)
		MultiplayerManager.update_match_setting("sector", chosen_sector)
		# Directly start random match!
		MultiplayerManager.start_match()

func _cycle_mode(direction: int):
	if not MultiplayerManager.is_host:
		return
	current_mode_index = (current_mode_index + direction + MODES.size()) % MODES.size()
	var new_mode = MODES[current_mode_index]
	MultiplayerManager.update_match_setting("game_mode", new_mode)
	mode_edit_context_btn.visible = false

# --- Tailored Mode Detail Modal ---

func _open_mode_detail_modal(mode_key: String):
	mode_edit_context_btn.visible = false
	detail_mode_title.text = MultiplayerManager.MODE_NAMES.get(mode_key, mode_key.to_upper())
	
	match mode_key:
		"keep_the_flag":
			preview_image.texture = preload("res://Graphics/UI/mode_keep_the_flag.png")
			ktf_section.visible = true
			team_battle_section.visible = false
			ffa_section.visible = false
			coop_section.visible = false
			modal_respawn_section.visible = true
		"team_battle":
			preview_image.texture = preload("res://Graphics/UI/mode_team_battle.png")
			ktf_section.visible = false
			team_battle_section.visible = true
			ffa_section.visible = false
			coop_section.visible = false
			modal_respawn_section.visible = true
		"deathmatch":
			preview_image.texture = preload("res://Graphics/UI/mode_deathmatch.png")
			ktf_section.visible = false
			team_battle_section.visible = false
			ffa_section.visible = true
			coop_section.visible = false
			modal_respawn_section.visible = true
		"coop_survival":
			preview_image.texture = preload("res://Graphics/UI/mode_coop_swarm.png")
			ktf_section.visible = false
			team_battle_section.visible = false
			ffa_section.visible = false
			coop_section.visible = true
			modal_respawn_section.visible = false
	
	_sync_settings_to_ui(MultiplayerManager.match_settings)
	main_settings_vbox.visible = false
	mode_detail_modal.visible = true

# --- Settings Synchronization ---

func _sync_settings_to_ui(settings: Dictionary):
	var m = settings.get("game_mode", "keep_the_flag")
	current_mode_index = MODES.find(m)
	if current_mode_index == -1:
		current_mode_index = 0
	_highlight_selected_mode_card(m)
	
	var sec = settings.get("sector", 4)
	sector_label.text = "SECTOR %d" % sec
	
	var g_time = settings.get("gameplay_time", 20)
	if not gameplay_time_input.has_focus():
		gameplay_time_input.text = str(g_time)
	
	var respawn = settings.get("respawn_delay", 2)
	if not respawn_delay_input.has_focus():
		respawn_delay_input.text = str(respawn)
	if not modal_respawn_input.has_focus():
		modal_respawn_input.text = str(respawn)
	
	var hold = settings.get("flag_hold_time", 40)
	if not hold_time_input.has_focus():
		hold_time_input.text = str(hold)
	
	var radius = int(settings.get("flag_damage_radius", 220.0))
	if not radius_input.has_focus():
		radius_input.text = str(radius)
		
	var team_kills = settings.get("team_target_kills", 20)
	if not team_kill_input.has_focus():
		team_kill_input.text = str(team_kills)
		
	var ffa_kills = settings.get("ffa_target_kills", 15)
	if not ffa_kill_input.has_focus():
		ffa_kill_input.text = str(ffa_kills)
		
	var waves = settings.get("coop_waves", 10)
	if not waves_input.has_focus():
		waves_input.text = str(waves)
	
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

func _on_advance_toggle_pressed():
	advance_settings_panel.visible = not advance_settings_panel.visible
	advance_toggle_btn.text = "ADVANCE SETTING ⌵" if advance_settings_panel.visible else "ADVANCE SETTING ›"

# --- Setting Change Handlers ---

func _set_gameplay_time(minutes: int):
	if not MultiplayerManager.is_host:
		return
	MultiplayerManager.update_match_setting("gameplay_time", minutes)
	gameplay_time_input.text = str(minutes)

func _on_gameplay_time_submitted(text: String):
	if not MultiplayerManager.is_host:
		return
	var val = text.strip_edges().to_int()
	if val > 0:
		_set_gameplay_time(val)

func _set_respawn_delay(sec: int):
	if not MultiplayerManager.is_host:
		return
	MultiplayerManager.update_match_setting("respawn_delay", sec)
	respawn_delay_input.text = str(sec)
	modal_respawn_input.text = str(sec)

func _on_respawn_delay_submitted(text: String):
	if not MultiplayerManager.is_host:
		return
	var val = text.strip_edges().to_int()
	if val >= 0:
		_set_respawn_delay(val)

func _set_hold_time(sec: int):
	if not MultiplayerManager.is_host:
		return
	MultiplayerManager.update_match_setting("flag_hold_time", sec)
	hold_time_input.text = str(sec)

func _on_hold_time_submitted(text: String):
	if not MultiplayerManager.is_host:
		return
	var val = text.strip_edges().to_int()
	if val > 0:
		_set_hold_time(val)

func _set_flag_radius(rad: int):
	if not MultiplayerManager.is_host:
		return
	MultiplayerManager.update_match_setting("flag_damage_radius", float(rad))
	radius_input.text = str(rad)

func _on_radius_submitted(text: String):
	if not MultiplayerManager.is_host:
		return
	var val = text.strip_edges().to_int()
	if val > 0:
		_set_flag_radius(val)

func _set_team_target_kills(kills: int):
	if not MultiplayerManager.is_host:
		return
	MultiplayerManager.update_match_setting("team_target_kills", kills)
	team_kill_input.text = str(kills)

func _on_team_kill_submitted(text: String):
	if not MultiplayerManager.is_host:
		return
	var val = text.strip_edges().to_int()
	if val > 0:
		_set_team_target_kills(val)

func _set_ffa_target_kills(kills: int):
	if not MultiplayerManager.is_host:
		return
	MultiplayerManager.update_match_setting("ffa_target_kills", kills)
	ffa_kill_input.text = str(kills)

func _on_ffa_kill_submitted(text: String):
	if not MultiplayerManager.is_host:
		return
	var val = text.strip_edges().to_int()
	if val > 0:
		_set_ffa_target_kills(val)

func _set_coop_waves(waves: int):
	if not MultiplayerManager.is_host:
		return
	MultiplayerManager.update_match_setting("coop_waves", waves)
	waves_input.text = str(waves)

func _on_waves_submitted(text: String):
	if not MultiplayerManager.is_host:
		return
	var val = text.strip_edges().to_int()
	if val > 0:
		_set_coop_waves(val)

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
