extends Control

const UI_FONT = preload("res://Graphics/Fonts/kenney_future.ttf")

@onready var title_label: Label = $VBox/Header/TitleBox/TitleLabel
@onready var subtitle_label: Label = $VBox/Header/TitleBox/SubtitleLabel
@onready var back_btn: Button = $VBox/Header/NavRow/BackBtn
@onready var callsign_btn: Button = $VBox/Header/NavRow/CallsignBtn
@onready var status_banner: Label = $VBox/StatusBanner

# Card A (LAN)
@onready var host_lan_btn: Button = $VBox/SplitCards/LANCard/Margin/CardVBox/HostSection/HostLANBtn
@onready var refresh_btn: Button = $VBox/SplitCards/LANCard/Margin/CardVBox/ConnectSection/ConnectHeaderRow/RefreshBtn
@onready var room_scroll: ScrollContainer = $VBox/SplitCards/LANCard/Margin/CardVBox/ConnectSection/RoomListBox/Margin/RoomScroll
@onready var lan_room_list: VBoxContainer = $VBox/SplitCards/LANCard/Margin/CardVBox/ConnectSection/RoomListBox/Margin/RoomScroll/RoomList
@onready var lan_empty_label: Label = $VBox/SplitCards/LANCard/Margin/CardVBox/ConnectSection/RoomListBox/Margin/EmptyLANLabel

@onready var direct_ip_input: LineEdit = $VBox/SplitCards/LANCard/Margin/CardVBox/ManualConnectSection/InputRow/DirectIPInput
@onready var direct_join_btn: Button = $VBox/SplitCards/LANCard/Margin/CardVBox/ManualConnectSection/InputRow/DirectJoinBtn

# Card B (Online)
@onready var create_online_btn: Button = $VBox/SplitCards/OnlineCard/Margin/CardVBox/CreateOnlineBtn
@onready var room_code_input: LineEdit = $VBox/SplitCards/OnlineCard/Margin/CardVBox/JoinCodeBox/CodeInput
@onready var join_code_btn: Button = $VBox/SplitCards/OnlineCard/Margin/CardVBox/JoinCodeBox/JoinCodeBtn
@onready var guide_btn: Button = get_node_or_null("VBox/SplitCards/OnlineCard/Margin/CardVBox/GuideBtn")

# Callsign Modal
@onready var callsign_modal: ColorRect = $CallsignModal
@onready var callsign_input: LineEdit = $CallsignModal/Panel/VBox/CallsignInput
@onready var callsign_save_btn: Button = $CallsignModal/Panel/VBox/InputRow/SaveBtn
@onready var callsign_cancel_btn: Button = $CallsignModal/Panel/VBox/InputRow/CancelBtn

var connecting_timer: float = 0.0
var is_connecting: bool = false
var last_attempted_target: String = ""
var discovered_rooms: Dictionary = {}

func _ready():
	_setup_fonts()
	_update_callsign_display()
	status_banner.text = ""
	callsign_modal.visible = false
	
	# Dynamically hint manual connect placeholder with active subnet
	var my_lan = MultiplayerManager.get_local_lan_ip()
	if direct_ip_input:
		direct_ip_input.placeholder_text = "EX. %s:8911" % my_lan
	
	# Online Card controls disabled as Upcoming Feature
	create_online_btn.disabled = true
	join_code_btn.disabled = true
	room_code_input.editable = false
	if guide_btn:
		guide_btn.disabled = true
	
	# Connect UI buttons
	back_btn.pressed.connect(_on_back_btn_pressed)
	callsign_btn.pressed.connect(_on_callsign_btn_pressed)
	host_lan_btn.pressed.connect(_on_host_lan_pressed)
	refresh_btn.pressed.connect(_on_refresh_pressed)
	create_online_btn.pressed.connect(_on_create_online_pressed)
	join_code_btn.pressed.connect(_on_join_code_pressed)
	room_code_input.text_submitted.connect(func(_t): _on_join_code_pressed())
	direct_join_btn.pressed.connect(_on_direct_join_pressed)
	direct_ip_input.text_submitted.connect(func(_t): _on_direct_join_pressed())
	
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
		title_label.add_theme_font_size_override("font_size", 24)
		$VBox/SplitCards/LANCard/Margin/CardVBox/TitleBox/CardTitle.add_theme_font_override("font", UI_FONT)
		$VBox/SplitCards/LANCard/Margin/CardVBox/TitleBox/CardTitle.add_theme_font_size_override("font_size", 18)
		$VBox/SplitCards/OnlineCard/Margin/CardVBox/TitleBox/CardTitle.add_theme_font_override("font", UI_FONT)
		$VBox/SplitCards/OnlineCard/Margin/CardVBox/TitleBox/CardTitle.add_theme_font_size_override("font_size", 18)
		lan_empty_label.add_theme_font_override("font", UI_FONT)
		lan_empty_label.add_theme_font_size_override("font_size", 13)
		status_banner.add_theme_font_override("font", UI_FONT)
		status_banner.add_theme_font_size_override("font_size", 12)

func _update_callsign_display():
	var callsign = MultiplayerManager._get_local_callsign()
	callsign_btn.text = "CALLSIGN: %s ✏️" % callsign.to_upper()

var scan_dot_timer: float = 0.0
var scan_dots: int = 1

func _process(delta: float):
	if is_connecting:
		connecting_timer += delta
		var dots = ".".repeat((int(connecting_timer * 3.0) % 3) + 1)
		status_banner.visible = true
		status_banner.text = "CONNECTING TO %s%s" % [last_attempted_target, dots]
		if lan_empty_label.visible:
			lan_empty_label.text = "CONNECTING TO %s%s" % [last_attempted_target, dots]
		if connecting_timer > 6.0:
			_on_connection_failed()
	elif discovered_rooms.is_empty():
		scan_dot_timer += delta
		if scan_dot_timer >= 0.45:
			scan_dot_timer = 0.0
			scan_dots = (scan_dots % 3) + 1
			lan_empty_label.text = "SCANNING LOCAL RADAR " + ".".repeat(scan_dots)

# --- LAN Discovery & Refresh ---

func _on_refresh_pressed():
	scan_dots = 1
	scan_dot_timer = 0.0
	lan_empty_label.text = "SCANNING LOCAL RADAR ."
	lan_empty_label.modulate.a = 0.1
	var tw = create_tween()
	tw.tween_property(lan_empty_label, "modulate:a", 1.0, 0.35).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	
	if LANDiscovery:
		LANDiscovery.refresh()
	discovered_rooms.clear()
	_render_lan_rooms()

func _on_lan_room_discovered(room_data: Dictionary):
	var key = "%s:%d" % [room_data.get("host_ip", ""), room_data.get("port", 8911)]
	var existing = discovered_rooms.get(key)
	var changed = (existing == null 
		or existing.get("players_count") != room_data.get("players_count") 
		or existing.get("room_name") != room_data.get("room_name")
		or existing.get("mode") != room_data.get("mode"))
	discovered_rooms[key] = room_data
	if changed and not is_connecting:
		_render_lan_rooms()

func _on_lan_room_expired(room_key: String):
	if discovered_rooms.has(room_key):
		discovered_rooms.erase(room_key)
		if not is_connecting:
			_render_lan_rooms()

func _render_lan_rooms():
	for c in lan_room_list.get_children():
		c.queue_free()
	
	if discovered_rooms.is_empty():
		lan_empty_label.text = "SCANNING LOCAL RADAR " + ".".repeat(scan_dots)
		lan_empty_label.visible = true
		room_scroll.visible = false
		return
	
	lan_empty_label.visible = false
	room_scroll.visible = true
	
	for key in discovered_rooms.keys():
		var room = discovered_rooms[key]
		var item = _create_lan_room_item(room)
		lan_room_list.add_child(item)

func _create_lan_room_item(room: Dictionary) -> PanelContainer:
	var panel = PanelContainer.new()
	var sb = StyleBoxFlat.new()
	sb.bg_color = Color(0.06, 0.09, 0.16, 0.95)
	sb.border_width_bottom = 1
	sb.border_width_left = 1
	sb.border_width_right = 1
	sb.border_width_top = 1
	sb.border_color = Color(0.2, 0.38, 0.6, 0.7)
	sb.corner_radius_bottom_left = 6
	sb.corner_radius_bottom_right = 6
	sb.corner_radius_top_left = 6
	sb.corner_radius_top_right = 6
	sb.content_margin_bottom = 6
	sb.content_margin_left = 10
	sb.content_margin_right = 10
	sb.content_margin_top = 6
	panel.add_theme_stylebox_override("panel", sb)
	
	var hbox = HBoxContainer.new()
	hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	hbox.add_theme_constant_override("separation", 10)
	
	var vbox = VBoxContainer.new()
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	
	var title = Label.new()
	title.text = room.get("room_name", "Squadron Wing")
	title.add_theme_font_size_override("font_size", 14)
	title.add_theme_color_override("font_color", Color(0.9, 0.95, 1.0))
	vbox.add_child(title)
	
	var sub = Label.new()
	var mode_name = MultiplayerManager.MODE_NAMES.get(room.get("mode", "keep_the_flag"), "KEEP THE FLAG (3V3)")
	sub.text = "%s • SECTOR %d • HOST: %s" % [mode_name, room.get("sector", 4), room.get("host_name", "Host")]
	sub.add_theme_font_size_override("font_size", 11)
	sub.add_theme_color_override("font_color", Color(0.4, 0.75, 0.95))
	vbox.add_child(sub)
	hbox.add_child(vbox)
	
	var count_lbl = Label.new()
	count_lbl.text = "%d / %d PILOTS" % [room.get("players_count", 1), room.get("max_players", 6)]
	count_lbl.add_theme_font_size_override("font_size", 12)
	count_lbl.add_theme_color_override("font_color", Color(0.3, 0.9, 0.6))
	hbox.add_child(count_lbl)
	
	var j_btn = Button.new()
	j_btn.text = "CONNECT"
	j_btn.custom_minimum_size = Vector2(85, 32)
	var btn_sb = StyleBoxFlat.new()
	btn_sb.bg_color = Color(0.35, 0.49, 0.65, 1.0)
	btn_sb.corner_radius_bottom_left = 6
	btn_sb.corner_radius_bottom_right = 6
	btn_sb.corner_radius_top_left = 6
	btn_sb.corner_radius_top_right = 6
	j_btn.add_theme_stylebox_override("normal", btn_sb)
	
	var target_ip = room.get("host_ip", "")
	var target_port = room.get("port", 8911)
	var room_target = "%s:%d" % [target_ip, target_port]
	
	if is_connecting:
		j_btn.disabled = true
		if last_attempted_target == room_target:
			j_btn.text = "CONNECTING..."
			btn_sb.bg_color = Color(0.2, 0.6, 0.85, 1.0)
	
	j_btn.pressed.connect(func():
		j_btn.text = "CONNECTING..."
		j_btn.disabled = true
		btn_sb.bg_color = Color(0.2, 0.6, 0.85, 1.0)
		_join_lan_target(target_ip, target_port)
	)
	hbox.add_child(j_btn)
	
	panel.add_child(hbox)
	return panel

func _join_lan_target(ip: String, port: int):
	last_attempted_target = "%s:%d" % [ip, port]
	_set_connecting("CONNECTING TO %s..." % last_attempted_target)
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
	_show_status("ONLINE CLOUD MATCHMAKING IS AN UPCOMING FEATURE. PLEASE USE LOCAL LAN SQUADRON!", Color(1.0, 0.78, 0.28))

func _on_join_code_pressed():
	_show_status("ONLINE CLOUD MATCHMAKING IS AN UPCOMING FEATURE. PLEASE USE LOCAL LAN SQUADRON!", Color(1.0, 0.78, 0.28))

func _on_direct_join_pressed():
	var addr = direct_ip_input.text.strip_edges()
	if addr.is_empty():
		_show_error("Enter a valid Host IP address (e.g. 192.168.1.5:8911)")
		return
	last_attempted_target = addr
	_set_connecting("CONNECTING TO %s..." % addr)
	var err = MultiplayerManager.join_game(addr)
	if err != OK:
		_show_error("Failed to initiate connection to %s" % addr)

func _set_connecting(msg: String):
	is_connecting = true
	connecting_timer = 0.0
	status_banner.visible = true
	status_banner.text = msg
	status_banner.add_theme_color_override("font_color", Color(0.38, 0.76, 0.98))
	if host_lan_btn: host_lan_btn.disabled = true
	if direct_join_btn: direct_join_btn.disabled = true
	if refresh_btn: refresh_btn.disabled = true

func _show_status(msg: String, col: Color):
	status_banner.visible = true
	status_banner.text = msg
	status_banner.add_theme_color_override("font_color", col)

func _show_error(msg: String):
	is_connecting = false
	status_banner.visible = true
	status_banner.text = "⚠️ " + msg
	status_banner.add_theme_color_override("font_color", Color(0.95, 0.35, 0.35))
	if host_lan_btn: host_lan_btn.disabled = false
	if direct_join_btn: direct_join_btn.disabled = false
	if refresh_btn: refresh_btn.disabled = false
	_render_lan_rooms()

func _on_connection_succeeded():
	is_connecting = false
	if LANDiscovery:
		LANDiscovery.stop_all()
	_show_status("SQUADRON CONNECTION ESTABLISHED! ENTERING LOBBY...", Color(0.3, 0.95, 0.5))
	_safe_change_scene("res://Scenes/Multiplayer/lobby_room.tscn")

func _on_connection_failed():
	is_connecting = false
	if host_lan_btn: host_lan_btn.disabled = false
	if direct_join_btn: direct_join_btn.disabled = false
	if refresh_btn: refresh_btn.disabled = false
	_show_error("Connection timed out to %s. Ensure both devices are connected to the same Wi-Fi/Hotspot." % last_attempted_target)
	_render_lan_rooms()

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
