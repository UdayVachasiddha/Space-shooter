extends Control

const UI_FONT = preload("res://Graphics/Fonts/kenney_future.ttf")

@onready var title_label: Label = $VBox/Header/TitleBox/TitleLabel
@onready var subtitle_label: Label = $VBox/Header/TitleBox/SubtitleLabel
@onready var back_btn: Button = $VBox/Header/NavRow/BackBtn
@onready var callsign_btn: Button = $VBox/Header/NavRow/CallsignBtn
@onready var status_banner: Label = $VBox/StatusBanner

# Card A (LAN)
@onready var host_lan_btn: Button = $VBox/SplitCards/LANCard/CardVBox/HostLANBtn
@onready var lan_room_list: VBoxContainer = $VBox/SplitCards/LANCard/CardVBox/RoomScroll/RoomList
@onready var lan_empty_label: Label = $VBox/SplitCards/LANCard/CardVBox/RoomScroll/EmptyLANLabel
@onready var radar_pulse_icon: Label = $VBox/SplitCards/LANCard/CardVBox/RadarHeader/RadarIcon

# Card B (Online)
@onready var create_online_btn: Button = $VBox/SplitCards/OnlineCard/CardVBox/CreateOnlineBtn
@onready var room_code_input: LineEdit = $VBox/SplitCards/OnlineCard/CardVBox/JoinCodeBox/CodeInput
@onready var join_code_btn: Button = $VBox/SplitCards/OnlineCard/CardVBox/JoinCodeBox/JoinCodeBtn
@onready var guide_btn: Button = get_node_or_null("VBox/SplitCards/OnlineCard/CardVBox/GuideBtn")

# Guide Modal
@onready var guide_modal: ColorRect = get_node_or_null("GuideModal")
@onready var close_guide_btn: Button = get_node_or_null("GuideModal/Panel/VBox/CloseGuideBtn")

# Callsign Modal
@onready var callsign_modal: ColorRect = $CallsignModal
@onready var callsign_input: LineEdit = $CallsignModal/Panel/VBox/CallsignInput
@onready var callsign_save_btn: Button = $CallsignModal/Panel/VBox/InputRow/SaveBtn
@onready var callsign_cancel_btn: Button = $CallsignModal/Panel/VBox/InputRow/CancelBtn

# Direct IP foldout
@onready var direct_ip_input: LineEdit = $VBox/BottomBar/DirectBox/DirectIPInput
@onready var direct_join_btn: Button = $VBox/BottomBar/DirectBox/DirectJoinBtn

var connecting_timer: float = 0.0
var is_connecting: bool = false
var last_attempted_code: String = ""
var discovered_rooms: Dictionary = {}

func _ready():
	_setup_fonts()
	_update_callsign_display()
	status_banner.text = ""
	callsign_modal.visible = false
	if guide_modal:
		guide_modal.visible = false
	
	# Pre-fetch public IP in background
	MultiplayerManager.fetch_public_ip()
	
	# Connect UI buttons
	back_btn.pressed.connect(_on_back_btn_pressed)
	callsign_btn.pressed.connect(_on_callsign_btn_pressed)
	host_lan_btn.pressed.connect(_on_host_lan_pressed)
	create_online_btn.pressed.connect(_on_create_online_pressed)
	join_code_btn.pressed.connect(_on_join_code_pressed)
	room_code_input.text_submitted.connect(func(_t): _on_join_code_pressed())
	direct_join_btn.pressed.connect(_on_direct_join_pressed)
	
	if guide_btn:
		guide_btn.pressed.connect(func(): if guide_modal: guide_modal.visible = true)
	if close_guide_btn:
		close_guide_btn.pressed.connect(func(): if guide_modal: guide_modal.visible = false)
	
	callsign_save_btn.pressed.connect(_on_save_callsign_pressed)
	callsign_cancel_btn.pressed.connect(func(): callsign_modal.visible = false)
	
	# Connect networking signals
	if not MultiplayerManager.connection_succeeded.is_connected(_on_connection_succeeded):
		MultiplayerManager.connection_succeeded.connect(_on_connection_succeeded)
	if not MultiplayerManager.connection_failed.is_connected(_on_connection_failed):
		MultiplayerManager.connection_failed.connect(_on_connection_failed)
	
	if LANDiscovery:
		if not LANDiscovery.room_discovered.is_connected(_on_lan_room_discovered):
			LANDiscovery.room_discovered.connect(_on_lan_room_discovered)
		if not LANDiscovery.room_expired.is_connected(_on_lan_room_expired):
			LANDiscovery.room_expired.connect(_on_lan_room_expired)
		LANDiscovery.start_listening()
	
	_render_lan_rooms()

func _setup_fonts():
	if UI_FONT:
		title_label.add_theme_font_override("font", UI_FONT)
		title_label.add_theme_font_size_override("font_size", 26)

func _update_callsign_display():
	var callsign = MultiplayerManager._get_local_callsign()
	callsign_btn.text = "CALLSIGN: %s ✏️" % callsign.to_upper()

func _process(delta: float):
	if is_connecting:
		connecting_timer += delta
		var dots = ".".repeat(int(connecting_timer * 3.0) % 4)
		status_banner.text = "CONNECTING TO SQUADRON%s" % dots
		if connecting_timer > 10.0:
			_on_connection_failed()

# --- LAN Discovery Handler ---

func _on_lan_room_discovered(room_data: Dictionary):
	var key = "%s:%d" % [room_data.get("host_ip", ""), room_data.get("port", 8911)]
	discovered_rooms[key] = room_data
	_render_lan_rooms()

func _on_lan_room_expired(room_key: String):
	if discovered_rooms.has(room_key):
		discovered_rooms.erase(room_key)
		_render_lan_rooms()

func _render_lan_rooms():
	for c in lan_room_list.get_children():
		c.queue_free()
	
	if discovered_rooms.is_empty():
		lan_empty_label.visible = true
		return
	
	lan_empty_label.visible = false
	for key in discovered_rooms.keys():
		var room = discovered_rooms[key]
		var item = _create_lan_room_item(room)
		lan_room_list.add_child(item)

func _create_lan_room_item(room: Dictionary) -> PanelContainer:
	var panel = PanelContainer.new()
	var sb = StyleBoxFlat.new()
	sb.bg_color = Color(0.08, 0.12, 0.22, 0.9)
	sb.border_width_bottom = 2
	sb.border_width_left = 2
	sb.border_width_right = 2
	sb.border_width_top = 2
	sb.border_color = Color(0.2, 0.45, 0.7, 0.6)
	sb.corner_radius_bottom_left = 8
	sb.corner_radius_bottom_right = 8
	sb.corner_radius_top_left = 8
	sb.corner_radius_top_right = 8
	sb.content_margin_bottom = 8
	sb.content_margin_left = 12
	sb.content_margin_right = 12
	sb.content_margin_top = 8
	panel.add_theme_stylebox_override("panel", sb)
	
	var hbox = HBoxContainer.new()
	hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	hbox.add_theme_constant_override("separation", 14)
	
	var vbox = VBoxContainer.new()
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	
	var title = Label.new()
	title.text = room.get("room_name", "Squadron Wing")
	title.add_theme_font_size_override("font_size", 16)
	title.add_theme_color_override("font_color", Color(0.9, 0.95, 1.0))
	vbox.add_child(title)
	
	var sub = Label.new()
	var mode_name = MultiplayerManager.MODE_NAMES.get(room.get("mode", "keep_the_flag"), "KEEP THE FLAG (3v3)")
	sub.text = "%s • SECTOR %d • HOST: %s" % [mode_name, room.get("sector", 1), room.get("host_name", "Host")]
	sub.add_theme_font_size_override("font_size", 12)
	sub.add_theme_color_override("font_color", Color(0.4, 0.75, 0.95))
	vbox.add_child(sub)
	
	hbox.add_child(vbox)
	
	# Capacity badge
	var count_lbl = Label.new()
	count_lbl.text = "%d / %d PILOTS" % [room.get("players_count", 1), room.get("max_players", 6)]
	count_lbl.add_theme_font_size_override("font_size", 13)
	count_lbl.add_theme_color_override("font_color", Color(0.3, 0.9, 0.6))
	hbox.add_child(count_lbl)
	
	# Join button
	var j_btn = Button.new()
	j_btn.text = "JOIN ➔"
	j_btn.custom_minimum_size = Vector2(85, 36)
	var btn_sb = StyleBoxFlat.new()
	btn_sb.bg_color = Color(0.06, 0.35, 0.55, 0.9)
	btn_sb.corner_radius_bottom_left = 6
	btn_sb.corner_radius_bottom_right = 6
	btn_sb.corner_radius_top_left = 6
	btn_sb.corner_radius_top_right = 6
	j_btn.add_theme_stylebox_override("normal", btn_sb)
	
	var target_ip = room.get("host_ip", "")
	var target_port = room.get("port", 8911)
	j_btn.pressed.connect(func(): _join_lan_target(target_ip, target_port))
	hbox.add_child(j_btn)
	
	panel.add_child(hbox)
	return panel

func _join_lan_target(ip: String, port: int):
	_set_connecting("JOINING LAN SQUADRON AT %s:%d..." % [ip, port])
	var err = MultiplayerManager.join_game(ip, port)
	if err != OK:
		_show_error("Could not initiate connection (Err: %d)" % err)

# --- Button Callbacks ---

func _safe_change_scene(path: String):
	if get_tree():
		get_tree().call_deferred("change_scene_to_file", path)

func _on_host_lan_pressed():
	_show_status("INITIALIZING LOCAL LAN SQUADRON SERVER...", Color(0.4, 0.8, 1.0))
	var err = MultiplayerManager.host_game(true)
	if err == OK:
		_safe_change_scene("res://Scenes/Multiplayer/lobby_room.tscn")
	else:
		_show_error("Failed to host LAN server on port %d (Err: %d)" % [MultiplayerManager.DEFAULT_PORT, err])

func _on_create_online_pressed():
	_show_status("INITIALIZING SECURE ONLINE ROOM (UPNP & PUBLIC WAN)...", Color(0.4, 0.8, 1.0))
	var err = MultiplayerManager.host_game(false)
	if err == OK:
		_safe_change_scene("res://Scenes/Multiplayer/lobby_room.tscn")
	else:
		_show_error("Could not host online room. Check your internet connection or use Local LAN.")

func _on_join_code_pressed():
	var code = room_code_input.text.strip_edges().to_upper()
	if code.is_empty():
		_show_error("Please enter a valid sector room code or IP address.")
		return
	
	last_attempted_code = code
	_set_connecting("AUTHENTICATING SECTOR CODE [%s]..." % code)
	var err = MultiplayerManager.join_by_room_code(code)
	if err != OK:
		_show_error("Failed to resolve sector code (Err: %d)" % err)

func _on_direct_join_pressed():
	var addr = direct_ip_input.text.strip_edges()
	if addr.is_empty():
		_show_error("Enter a valid IP address:port")
		return
	last_attempted_code = addr
	_set_connecting("CONNECTING TO %s..." % addr)
	var err = MultiplayerManager.join_game(addr)
	if err != OK:
		_show_error("Failed to connect to %s" % addr)

func _set_connecting(msg: String):
	is_connecting = true
	connecting_timer = 0.0
	status_banner.text = msg
	status_banner.add_theme_color_override("font_color", Color(0.38, 0.76, 0.98))

func _show_status(msg: String, col: Color):
	status_banner.text = msg
	status_banner.add_theme_color_override("font_color", col)

func _show_error(msg: String):
	is_connecting = false
	status_banner.text = "⚠️ " + msg
	status_banner.add_theme_color_override("font_color", Color(0.95, 0.35, 0.35))

func _on_connection_succeeded():
	is_connecting = false
	_show_status("SQUADRON CONNECTION ESTABLISHED! ENTERING LOBBY...", Color(0.3, 0.95, 0.5))
	_safe_change_scene("res://Scenes/Multiplayer/lobby_room.tscn")

func _on_connection_failed():
	is_connecting = false
	if last_attempted_code.begins_with("N") or last_attempted_code.begins_with("A") or last_attempted_code.begins_with("B"):
		_show_error("Connection timed out. Note: Code '%s' is a Local LAN room. Both pilots must be on the same Wi-Fi/Hotspot or use Tailscale/Radmin." % last_attempted_code)
	else:
		_show_error("Connection timed out. Verify host availability and room code, or click 'Internet Play Guide'.")

func _on_back_btn_pressed():
	if LANDiscovery:
		LANDiscovery.stop_all()
	MultiplayerManager.disconnect_game()
	_safe_change_scene("res://Scenes/main_menu.tscn")

func _on_callsign_btn_pressed():
	callsign_input.text = MultiplayerManager._get_local_callsign()
	callsign_modal.visible = true
	callsign_input.grab_focus()

func _on_save_callsign_pressed():
	var new_name = callsign_input.text.strip_edges()
	if not new_name.is_empty():
		MultiplayerManager.set_local_callsign(new_name)
		_update_callsign_display()
	callsign_modal.visible = false
