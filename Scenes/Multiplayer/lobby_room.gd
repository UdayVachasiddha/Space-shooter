extends Control

const UI_FONT = preload("res://Graphics/Fonts/kenney_future.ttf")

# Header Nodes
@onready var leave_btn: Button = $VBox/TopBar/LeaveBtn
@onready var room_badge_label: Label = $VBox/TopBar/RoomBadgeBox/RoomBadgeLabel
@onready var copy_code_btn: Button = $VBox/TopBar/RoomBadgeBox/CopyCodeBtn
@onready var pilot_info_label: Label = $VBox/TopBar/PilotInfoLabel

# Teams
@onready var red_slots_container: VBoxContainer = $VBox/MainSplit/TeamsSplit/RedWingBox/VBox/SlotsContainer
@onready var blue_slots_container: VBoxContainer = $VBox/MainSplit/TeamsSplit/BlueWingBox/VBox/SlotsContainer
@onready var spec_list_label: Label = $VBox/MainSplit/TeamsSplit/SpectatorBox/HBox/SpecListLabel
@onready var join_red_btn: Button = $VBox/MainSplit/TeamsSplit/RedWingBox/VBox/Margin/HeaderRow/JoinRedBtn
@onready var join_blue_btn: Button = $VBox/MainSplit/TeamsSplit/BlueWingBox/VBox/Margin/HeaderRow/JoinBlueBtn
@onready var join_spec_btn: Button = $VBox/MainSplit/TeamsSplit/SpectatorBox/HBox/JoinSpecBtn

# Settings Panel
@onready var settings_panel: PanelContainer = $VBox/MainSplit/SettingsCard
@onready var mode_btn: Button = $VBox/MainSplit/SettingsCard/VBox/ModeRow/ModeBtn
@onready var sector_btn: Button = $VBox/MainSplit/SettingsCard/VBox/SectorRow/SectorBtn
@onready var hold_time_input: LineEdit = $VBox/MainSplit/SettingsCard/VBox/HoldTimeRow/CustomInput
@onready var hold_preset_container: HBoxContainer = $VBox/MainSplit/SettingsCard/VBox/HoldTimeRow/PresetsHBox
@onready var respawn_input: LineEdit = $VBox/MainSplit/SettingsCard/VBox/RespawnRow/CustomInput
@onready var respawn_preset_container: HBoxContainer = $VBox/MainSplit/SettingsCard/VBox/RespawnRow/PresetsHBox
@onready var friendly_fire_check: CheckBox = $VBox/MainSplit/SettingsCard/VBox/FriendlyFireRow/FriendlyFireCheck
@onready var host_badge: Label = $VBox/MainSplit/SettingsCard/VBox/Margin/Header/HostBadge

# Bottom Action Controls
@onready var ready_btn: Button = $VBox/BottomBar/ReadyBtn
@onready var launch_btn: Button = $VBox/BottomBar/LaunchBtn
@onready var event_feed_label: Label = $VBox/BottomBar/EventFeedBox/EventLabel

const HOLD_TIME_PRESETS: Array[int] = [10, 20, 30, 40, 50, 60, 90]
const RESPAWN_PRESETS: Array[int] = [2, 3, 5, 8, 10]
const MODES: Array[String] = ["keep_the_flag", "team_battle", "deathmatch", "coop_survival"]

var current_mode_index: int = 0
var copy_feedback_timer: float = 0.0

func _ready():
	_setup_fonts()
	_setup_presets()
	_update_header_badges()
	_apply_host_permissions()
	
	# Connect Button signals
	leave_btn.pressed.connect(_on_leave_pressed)
	copy_code_btn.pressed.connect(_on_copy_code_pressed)
	join_red_btn.pressed.connect(func(): MultiplayerManager.request_team_change("red"))
	join_blue_btn.pressed.connect(func(): MultiplayerManager.request_team_change("blue"))
	join_spec_btn.pressed.connect(func(): MultiplayerManager.request_team_change("spectator"))
	ready_btn.pressed.connect(_on_ready_pressed)
	launch_btn.pressed.connect(_on_launch_pressed)
	
	mode_btn.pressed.connect(_on_cycle_mode_pressed)
	sector_btn.pressed.connect(_on_cycle_sector_pressed)
	friendly_fire_check.toggled.connect(_on_friendly_fire_toggled)
	
	hold_time_input.text_changed.connect(_on_hold_time_input_changed)
	respawn_input.text_changed.connect(_on_respawn_input_changed)
	
	# Connect Networking signals
	MultiplayerManager.roster_updated.connect(_render_roster)
	MultiplayerManager.lobby_settings_updated.connect(_sync_settings_to_ui)
	MultiplayerManager.event_feed_posted.connect(_post_event_feed)
	MultiplayerManager.server_disconnected.connect(_on_server_disconnected)
	
	_sync_settings_to_ui(MultiplayerManager.match_settings)
	_render_roster()

func _setup_fonts():
	if UI_FONT:
		$VBox/TopBar/RoomBadgeBox/Title.add_theme_font_override("font", UI_FONT)
		$VBox/TopBar/RoomBadgeBox/Title.add_theme_font_size_override("font_size", 20)

func _setup_presets():
	# Flag Hold Time presets
	for child in hold_preset_container.get_children():
		child.queue_free()
	for sec in HOLD_TIME_PRESETS:
		var btn = Button.new()
		btn.text = "%ds" % sec
		btn.custom_minimum_size = Vector2(40, 26)
		btn.add_theme_font_size_override("font_size", 11)
		btn.pressed.connect(func(): _set_hold_time(sec))
		hold_preset_container.add_child(btn)
	
	# Respawn Delay presets
	for child in respawn_preset_container.get_children():
		child.queue_free()
	for sec in RESPAWN_PRESETS:
		var btn = Button.new()
		btn.text = "%ds" % sec
		btn.custom_minimum_size = Vector2(40, 26)
		btn.add_theme_font_size_override("font_size", 11)
		btn.pressed.connect(func(): _set_respawn_delay(sec))
		respawn_preset_container.add_child(btn)

func _update_header_badges():
	if MultiplayerManager.is_online_mode:
		room_badge_label.text = "ROOM CODE: [ %s ]" % MultiplayerManager.current_room_code
		copy_code_btn.visible = true
	else:
		room_badge_label.text = "🛰️ LOCAL LAN SQUADRON (PORT %d)" % MultiplayerManager.host_port
		copy_code_btn.visible = false
	
	var my_ship = Global.equipped_ship.to_upper()
	var my_callsign = MultiplayerManager._get_local_callsign().to_upper()
	pilot_info_label.text = "PILOT: %s | %s" % [my_callsign, my_ship]

func _apply_host_permissions():
	var is_host = MultiplayerManager.is_host
	mode_btn.disabled = not is_host
	sector_btn.disabled = not is_host
	hold_time_input.editable = is_host
	respawn_input.editable = is_host
	friendly_fire_check.disabled = not is_host
	launch_btn.visible = is_host
	
	for c in hold_preset_container.get_children():
		if c is Button:
			c.disabled = not is_host
	for c in respawn_preset_container.get_children():
		if c is Button:
			c.disabled = not is_host
			
	host_badge.text = "TACTICAL SETTINGS (HOST OVERRIDE)" if is_host else "TACTICAL SETTINGS (CONTROLLED BY HOST)"

func _process(delta: float):
	if copy_feedback_timer > 0.0:
		copy_feedback_timer -= delta
		if copy_feedback_timer <= 0.0:
			copy_code_btn.text = "📋 COPY"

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
	
	# Render 3 fixed slots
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
				sb.bg_color = Color(0.22, 0.06, 0.08, 0.85)
				sb.border_color = Color(0.85, 0.25, 0.25, 0.8)
			else:
				sb.bg_color = Color(0.06, 0.14, 0.26, 0.85)
				sb.border_color = Color(0.25, 0.55, 0.95, 0.8)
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
			name_lbl.add_theme_font_size_override("font_size", 14)
			name_lbl.add_theme_color_override("font_color", Color(0.95, 0.98, 1))
			vbox.add_child(name_lbl)
			
			var class_lbl = Label.new()
			class_lbl.text = "%s [%s]" % [ship_data.get("name", "STARFIGHTER"), skin_id.to_upper()]
			class_lbl.add_theme_font_size_override("font_size", 11)
			class_lbl.add_theme_color_override("font_color", Color(0.55, 0.7, 0.85))
			vbox.add_child(class_lbl)
			hbox.add_child(vbox)
			
			# Ready badge
			var ready_lbl = Label.new()
			ready_lbl.text = "READY ✓" if is_p_ready else "PREPARING..."
			ready_lbl.add_theme_font_size_override("font_size", 11)
			ready_lbl.add_theme_color_override("font_color", Color(0.3, 0.95, 0.45) if is_p_ready else Color(0.7, 0.75, 0.8))
			hbox.add_child(ready_lbl)
		else:
			# Vacant berth
			sb.bg_color = Color(0.04, 0.06, 0.1, 0.4)
			sb.border_color = Color(0.15, 0.22, 0.35, 0.4)
			sb.border_width_bottom = 1
			sb.border_width_top = 1
			sb.border_width_left = 1
			sb.border_width_right = 1
			
			var empty_lbl = Label.new()
			empty_lbl.text = "VACANT FIGHTER BERTH [SLOT %d]" % (i + 1)
			empty_lbl.add_theme_font_size_override("font_size", 12)
			empty_lbl.add_theme_color_override("font_color", Color(0.35, 0.45, 0.58))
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
		spec_list_label.text = "No pilots in reserve spectator orbit."
	else:
		spec_list_label.text = "Reserve: " + ", ".join(specs)

func _update_ready_button_state():
	var my_id = multiplayer.get_unique_id()
	if MultiplayerManager.players.has(my_id):
		var am_ready = MultiplayerManager.players[my_id].get("is_ready", false)
		ready_btn.text = "READY ✓" if am_ready else "READY UP"
		if am_ready:
			ready_btn.add_theme_color_override("font_color", Color(0.3, 0.95, 0.5))
		else:
			ready_btn.add_theme_color_override("font_color", Color(1, 1, 1))

# --- Settings Synchronization ---

func _sync_settings_to_ui(settings: Dictionary):
	var m = settings.get("game_mode", "keep_the_flag")
	current_mode_index = MODES.find(m)
	if current_mode_index == -1:
		current_mode_index = 0
	mode_btn.text = MultiplayerManager.MODE_NAMES.get(m, m.to_upper())
	
	var sec = settings.get("sector", 1)
	sector_btn.text = "SECTOR %d" % sec
	
	var hold = settings.get("flag_hold_time", 40)
	hold_time_input.text = str(hold)
	
	var respawn = settings.get("respawn_delay", 3)
	respawn_input.text = str(respawn)
	
	friendly_fire_check.button_pressed = settings.get("friendly_fire", false)

func _on_cycle_mode_pressed():
	if not MultiplayerManager.is_host:
		return
	current_mode_index = (current_mode_index + 1) % MODES.size()
	var new_mode = MODES[current_mode_index]
	MultiplayerManager.update_match_setting("game_mode", new_mode)

func _on_cycle_sector_pressed():
	if not MultiplayerManager.is_host:
		return
	var cur_sec = MultiplayerManager.match_settings.get("sector", 1)
	var next_sec = (cur_sec % 4) + 1
	MultiplayerManager.update_match_setting("sector", next_sec)

func _set_hold_time(sec: int):
	if not MultiplayerManager.is_host:
		return
	hold_time_input.text = str(sec)
	MultiplayerManager.update_match_setting("flag_hold_time", sec)

func _on_hold_time_input_changed(new_text: String):
	if not MultiplayerManager.is_host:
		return
	var val = new_text.to_int()
	if val > 0:
		MultiplayerManager.update_match_setting("flag_hold_time", val)

func _set_respawn_delay(sec: int):
	if not MultiplayerManager.is_host:
		return
	respawn_input.text = str(sec)
	MultiplayerManager.update_match_setting("respawn_delay", sec)

func _on_respawn_input_changed(new_text: String):
	if not MultiplayerManager.is_host:
		return
	var val = new_text.to_int()
	if val >= 0:
		MultiplayerManager.update_match_setting("respawn_delay", val)

func _on_friendly_fire_toggled(toggled_on: bool):
	if not MultiplayerManager.is_host:
		return
	MultiplayerManager.update_match_setting("friendly_fire", toggled_on)

# --- Button Actions ---

func _on_copy_code_pressed():
	DisplayServer.clipboard_set(MultiplayerManager.current_room_code)
	copy_code_btn.text = "COPIED! ✓"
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
