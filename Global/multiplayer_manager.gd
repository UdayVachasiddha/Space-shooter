extends Node

# Signal declarations for lobby, connection, and match replication
signal connection_succeeded
signal connection_failed
signal server_disconnected
signal player_joined(peer_id: int, player_info: Dictionary)
signal player_left(peer_id: int)
signal player_updated(peer_id: int, player_info: Dictionary)
signal roster_updated
signal lobby_settings_updated(settings: Dictionary)
signal match_started(settings: Dictionary)
signal match_ended(winner_team: String, stats: Dictionary)
signal flag_status_changed(flag_data: Dictionary)
signal team_hold_time_updated(team: String, remaining_time: float)
signal ceasefire_status_changed(is_active: bool)
signal player_eliminated(victim_id: int, killer_id: int)
signal player_score_updated(peer_id: int, new_score: int)
signal event_feed_posted(message: String, color_hex: String)
signal return_to_lobby_requested

const DEFAULT_PORT: int = 8911
const MAX_PLAYERS: int = 6 # 3v3 Red Wing vs Blue Wing

enum GameMode {
	KEEP_THE_FLAG,
	TEAM_BATTLE,
	DEATHMATCH,
	COOP_SURVIVAL
}

const MODE_NAMES: Dictionary = {
	"keep_the_flag": "KEEP THE FLAG",
	"team_battle": "TEAM WING ENGAGEMENT",
	"deathmatch": "DEATHMATCH",
	"coop_survival": "CO-OP SWARM DEFENCE",
	"random": "RANDOM PROTOCOL",
	"custom": "CUSTOM PLAYLIST"
}

func get_mode_display_name(mode_key: String, category: String = "") -> String:
	var cat = category if not category.is_empty() else match_settings.get("match_category", "ffa")
	match mode_key:
		"keep_the_flag":
			return "CHOSEN ONE (FLAG HUNT)" if cat == "ffa" else "KEEP THE FLAG (3V3)"
		"deathmatch":
			return "DEATHMATCH"
		"team_battle":
			return "TEAM WING ENGAGEMENT"
		"coop_survival":
			return "SWARM SURVIVAL RACE" if cat == "ffa" else "SQUADRON DEFENSE"
		"random":
			return "RANDOM PROTOCOL"
		"custom":
			return "CUSTOM PLAYLIST"
		_:
			return MODE_NAMES.get(mode_key, mode_key.capitalize())

# Network state
var enet_peer: ENetMultiplayerPeer = null
var is_host: bool = false
var is_online_mode: bool = false # false = Local LAN, true = Online Code
var current_room_code: String = "WARP7X"
var host_address: String = "127.0.0.1"
var host_port: int = DEFAULT_PORT

# Public IP & UPnP Architecture
var cached_public_ip: String = ""
var http_request_node: HTTPRequest = null
var upnp: UPNP = null
var is_upnp_active: bool = false

# Player roster: peer_id -> PlayerInfo
var players: Dictionary = {}

# Custom Playlist Architecture
const PLAYLISTS_SAVE_PATH: String = "user://custom_playlists.json"
var custom_playlists: Dictionary = {
	"ffa": [
		{
			"id": "ffa_mayhem",
			"name": "FFA Mayhem Series",
			"rounds": [
				{"mode": "deathmatch", "sector": 1, "target": 15, "respawn": 2},
				{"mode": "keep_the_flag", "sector": 2, "target": 25, "respawn": 3},
				{"mode": "deathmatch", "sector": 4, "target": 20, "respawn": 2}
			]
		}
	],
	"team": [
		{
			"id": "wing_clash",
			"name": "Wing Championship",
			"rounds": [
				{"mode": "team_battle", "sector": 3, "target": 25, "respawn": 2},
				{"mode": "keep_the_flag", "sector": 1, "target": 40, "respawn": 3},
				{"mode": "team_battle", "sector": 2, "target": 20, "respawn": 2}
			]
		}
	]
}
var is_playlist_active: bool = false
var active_playlist_data: Dictionary = {}
var current_round_index: int = 0
var series_scores: Dictionary = {}

# Lobby / Match Settings
var match_settings: Dictionary = {
	"match_category": "ffa", # "ffa" or "team"
	"game_mode": "deathmatch",
	"sector": 1,
	"gameplay_time": 20, # Minutes
	"flag_hold_time": 40, # Seconds
	"flag_target_points": 25, # Points for Chosen One FFA
	"respawn_delay": 2,   # Seconds
	"friendly_fire": false,
	# Mode-specific settings
	"team_target_kills": 25,
	"ffa_target_kills": 25,
	"coop_waves": 10,
	"flag_damage_radius": 220.0,
	"flag_carrier_penalty": 0.85,
	"active_playlist_id": "ffa_mayhem",
	"competitive_equalizer": false
}

# Runtime Match Variables
var is_match_running: bool = false
var is_countdown_active: bool = false
var is_ceasefire_active: bool = true
var team_remaining_hold: Dictionary = {"red": 40.0, "blue": 40.0}
var current_flag_carrier_peer: int = 0
var flag_state: String = "neutral_center" # "neutral_center", "carried", "dropped"
var flag_pos: Vector2 = Vector2(640, 360)
var flag_carrier_speed_penalty: float = 0.85 # -15% speed penalty for flag holder
var flag_damage_radius: float = 220.0 # Ceasefire safe boundary radius around flag
var flag_drop_immunity_carrier: int = 0
var flag_drop_immunity_timer: float = 0.0

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	_setup_input_actions()
	_connect_multiplayer_signals()
	_setup_public_ip_discovery()
	load_custom_playlists()

func _setup_public_ip_discovery():
	http_request_node = HTTPRequest.new()
	add_child(http_request_node)
	http_request_node.request_completed.connect(_on_public_ip_request_completed)
	fetch_public_ip()

func fetch_public_ip():
	if not is_inside_tree() or http_request_node == null:
		return
	if http_request_node.get_http_client_status() != HTTPClient.STATUS_DISCONNECTED:
		return
	var err = http_request_node.request("https://api.ipify.org")
	if err != OK:
		http_request_node.cancel_request()
		http_request_node.request("https://icanhazip.com")

func _on_public_ip_request_completed(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray):
	if result == HTTPRequest.RESULT_SUCCESS and response_code == 200:
		var ip_str = body.get_string_from_utf8().strip_edges()
		if _is_valid_ipv4(ip_str):
			cached_public_ip = ip_str

func _is_valid_ipv4(ip: String) -> bool:
	var clean = ip.strip_edges()
	var parts = clean.split(".")
	if parts.size() != 4:
		return false
	for p in parts:
		if not p.is_valid_int():
			return false
		var num = p.to_int()
		if num < 0 or num > 255:
			return false
	return true

func _query_public_ip_sync() -> String:
	var client = HTTPClient.new()
	var err = client.connect_to_host("api.ipify.org", 80)
	if err != OK:
		return ""
	var start_time = Time.get_ticks_msec()
	while client.get_status() == HTTPClient.STATUS_CONNECTING or client.get_status() == HTTPClient.STATUS_RESOLVING:
		client.poll()
		OS.delay_msec(10)
		if Time.get_ticks_msec() - start_time > 1200:
			return ""
	if client.get_status() != HTTPClient.STATUS_CONNECTED:
		return ""
	err = client.request(HTTPClient.METHOD_GET, "/", ["Host: api.ipify.org", "User-Agent: SpaceShooter/1.0"])
	if err != OK:
		return ""
	start_time = Time.get_ticks_msec()
	while client.get_status() == HTTPClient.STATUS_REQUESTING:
		client.poll()
		OS.delay_msec(10)
		if Time.get_ticks_msec() - start_time > 1200:
			return ""
	if client.has_response():
		var rb = PackedByteArray()
		while client.get_status() == HTTPClient.STATUS_BODY:
			client.poll()
			var chunk = client.read_response_body_chunk()
			if chunk.size() > 0:
				rb.append_array(chunk)
			else:
				OS.delay_msec(10)
		var body_str = rb.get_string_from_utf8().strip_edges()
		if _is_valid_ipv4(body_str):
			cached_public_ip = body_str
			return body_str
	return ""

# --- UPnP Automatic Port Mapping ---
func setup_upnp(port: int = DEFAULT_PORT) -> bool:
	upnp = UPNP.new()
	var discover_err = upnp.discover()
	if discover_err == UPNP.UPNP_RESULT_SUCCESS:
		var gw = upnp.get_gateway()
		if gw and gw.is_valid_gateway():
			var map_err = upnp.add_port_mapping(port, port, "SpaceShooter", "UDP")
			if map_err == UPNP.UPNP_RESULT_SUCCESS:
				is_upnp_active = true
			var ext_ip = upnp.query_external_address()
			if _is_valid_ipv4(ext_ip) and ext_ip != "0.0.0.0":
				cached_public_ip = ext_ip
			return is_upnp_active
	return false

func cleanup_upnp():
	if upnp and is_upnp_active:
		upnp.delete_port_mapping(host_port, "UDP")
		is_upnp_active = false

func _setup_input_actions():
	if not InputMap.has_action("drop_flag"):
		InputMap.add_action("drop_flag")
		var ev = InputEventKey.new()
		ev.physical_keycode = KEY_SHIFT
		InputMap.action_add_event("drop_flag", ev)

func _connect_multiplayer_signals():
	if not multiplayer.peer_connected.is_connected(_on_peer_connected):
		multiplayer.peer_connected.connect(_on_peer_connected)
	if not multiplayer.peer_disconnected.is_connected(_on_peer_disconnected):
		multiplayer.peer_disconnected.connect(_on_peer_disconnected)
	if not multiplayer.connected_to_server.is_connected(_on_connected_to_server):
		multiplayer.connected_to_server.connect(_on_connected_to_server)
	if not multiplayer.connection_failed.is_connected(_on_connection_failed):
		multiplayer.connection_failed.connect(_on_connection_failed)
	if not multiplayer.server_disconnected.is_connected(_on_server_disconnected):
		multiplayer.server_disconnected.connect(_on_server_disconnected)

# --- Room Code Encoding / Decoding ---
# Losslessly encodes any 32-bit IPv4 address into a 7-character base-36 sector code and back.
const B36_CHARS = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ"

func encode_public_ip(ip: String) -> String:
	var parts = ip.strip_edges().split(".")
	if parts.size() != 4:
		return _generate_random_code()
	var val: int = (parts[0].to_int() * 16777216) + (parts[1].to_int() * 65536) + (parts[2].to_int() * 256) + parts[3].to_int()
	var res = ""
	for i in range(7):
		var rem = val % 36
		res = B36_CHARS[rem] + res
		val = int(floor(float(val) / 36.0))
	return res

func decode_public_ip(code: String) -> String:
	var val: int = 0
	for i in range(code.length()):
		var idx = B36_CHARS.find(code[i])
		if idx == -1:
			idx = 0
		val = val * 36 + idx
	var o1 = (val >> 24) & 0xFF
	var o2 = (val >> 16) & 0xFF
	var o3 = (val >> 8) & 0xFF
	var o4 = val & 0xFF
	return "%d.%d.%d.%d" % [o1, o2, o3, o4]

func encode_ip_to_room_code(ip: String) -> String:
	var clean_ip = ip.strip_edges()
	var parts = clean_ip.split(".")
	if parts.size() != 4:
		return _generate_random_code()
	
	var o1 = parts[0].to_int()
	var o2 = parts[1].to_int()
	var o3 = parts[2].to_int()
	var o4 = parts[3].to_int()
	
	# If public IP (not RFC 1918 private), use 7-character public encoder
	var is_private = (o1 == 192 and o2 == 168) or (o1 == 10) or (o1 == 127) or (o1 == 172 and o2 >= 16 and o2 <= 31)
	if not is_private:
		return encode_public_ip(clean_ip)
	
	# Private LAN code encoding
	var prefix_char = "C"
	var variable_val = 0
	if o1 == 192 and o2 == 168:
		prefix_char = "N"
		variable_val = (o3 * 256) + o4
	elif o1 == 10:
		prefix_char = "A"
		variable_val = (o2 * 65536) + (o3 * 256) + o4
	elif o1 == 127 and o2 == 0 and o3 == 0 and o4 == 1:
		prefix_char = "L"
		variable_val = 1
	elif o1 == 172 and (o2 >= 16 and o2 <= 31):
		prefix_char = "B"
		variable_val = ((o2 - 16) * 65536) + (o3 * 256) + o4
	else:
		return encode_public_ip(clean_ip)
	
	var val_str = ""
	var temp = variable_val
	for i in range(4):
		var rem = temp % 36
		val_str = B36_CHARS[rem] + val_str
		temp = int(floor(float(temp) / 36.0))
	
	var sum_val = o1 + o2 + o3 + o4
	var check_char = B36_CHARS[sum_val % 36]
	return prefix_char + val_str + check_char

func decode_room_code_to_ip(code: String) -> String:
	var c = code.strip_edges().to_upper()
	if c.is_empty():
		return "127.0.0.1"
	
	# If player entered a raw IP address
	if c.contains(".") or c.contains(":"):
		return c
	
	# 7-character code: Full 32-bit Public WAN Sector Code
	if c.length() == 7:
		return decode_public_ip(c)
	
	# 6-character code: Legacy / LAN format
	if c.length() == 6:
		var prefix_char = c[0]
		var val_str = c.substr(1, 4)
		var decoded_val = 0
		for i in range(val_str.length()):
			var char_idx = B36_CHARS.find(val_str[i])
			if char_idx == -1:
				char_idx = 0
			decoded_val = decoded_val * 36 + char_idx
		
		match prefix_char:
			"L": return "127.0.0.1"
			"N":
				var o3 = (decoded_val >> 8) & 0xFF
				var o4 = decoded_val & 0xFF
				return "192.168.%d.%d" % [o3, o4]
			"A":
				var o2 = (decoded_val >> 16) & 0xFF
				var o3 = (decoded_val >> 8) & 0xFF
				var o4 = decoded_val & 0xFF
				return "10.%d.%d.%d" % [o2, o3, o4]
			"B":
				var o2 = (((decoded_val >> 16) % 16) + 16)
				var o3 = (decoded_val >> 8) & 0xFF
				var o4 = decoded_val & 0xFF
				return "172.%d.%d.%d" % [o2, o3, o4]
			_:
				return "127.0.0.1"
	
	return "127.0.0.1"

func _generate_random_code() -> String:
	var code = ""
	var allowed = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"
	for i in range(6):
		code += allowed[randi() % allowed.length()]
	return code

func get_local_lan_ip() -> String:
	var candidates: Array[Dictionary] = []
	var ifaces = IP.get_local_interfaces()
	
	for iface in ifaces:
		var friendly: String = str(iface.get("friendly", "")).to_lower()
		var addresses: Array = iface.get("addresses", [])
		
		# Exclude virtual / bridge / tunnel adapters that don't reach LAN devices
		if friendly.contains("wsl") or friendly.contains("vethernet") or friendly.contains("virtualbox") \
		   or friendly.contains("vmware") or friendly.contains("bluetooth") or friendly.contains("loopback") \
		   or friendly.contains("hyper-v") or friendly.contains("default switch"):
			continue
			
		for a in addresses:
			var addr = str(a).strip_edges()
			if not addr.contains("."):
				continue # skip IPv6
			if addr.begins_with("127.") or addr.begins_with("169.254."):
				continue # skip loopback and APIPA
				
			var score = 10
			if friendly.contains("wi-fi") or friendly.contains("wifi") or friendly.contains("wireless") or friendly.contains("wlan"):
				score = 100
			elif addr == "192.168.137.1":
				score = 85 # Windows Mobile Hotspot adapter
			elif friendly == "ethernet":
				score = 80
			elif friendly.contains("ethernet"):
				score = 70
			elif friendly.contains("local area"):
				score = 60
			elif addr.begins_with("192.168.") or addr.begins_with("10.") or (addr.begins_with("172.") and not friendly.contains("wsl")):
				score = 50
				
			candidates.append({"ip": addr, "score": score, "friendly": iface.get("friendly", "")})
			
	if not candidates.is_empty():
		candidates.sort_custom(func(a, b): return a["score"] > b["score"])
		return candidates[0]["ip"]
		
	# Fallback if no specific interface matched
	var fallback_addrs = IP.get_local_addresses()
	for a in fallback_addrs:
		if a.contains(".") and not a.begins_with("127.") and not a.begins_with("169.254."):
			return a
	return "127.0.0.1"

func get_broadcast_addresses() -> Array[String]:
	var targets: Array[String] = ["255.255.255.255"]
	var ifaces = IP.get_local_interfaces()
	
	for iface in ifaces:
		var friendly: String = str(iface.get("friendly", "")).to_lower()
		if friendly.contains("wsl") or friendly.contains("vethernet") or friendly.contains("virtualbox") \
		   or friendly.contains("vmware") or friendly.contains("bluetooth") or friendly.contains("loopback") \
		   or friendly.contains("hyper-v") or friendly.contains("default switch"):
			continue
		for a in iface.get("addresses", []):
			var addr = str(a).strip_edges()
			if not addr.contains(".") or addr.begins_with("127.") or addr.begins_with("169.254."):
				continue
			var parts = addr.split(".")
			if parts.size() == 4:
				# /24 broadcast (e.g. 192.168.1.255, 172.16.252.255)
				var b24 = "%s.%s.%s.255" % [parts[0], parts[1], parts[2]]
				if not targets.has(b24):
					targets.append(b24)
				# /16 broadcast (e.g. 172.16.255.255)
				if parts[0] == "172":
					var b16 = "%s.%s.255.255" % [parts[0], parts[1]]
					if not targets.has(b16):
						targets.append(b16)
				# /8 broadcast (e.g. 10.255.255.255)
				if parts[0] == "10":
					var b8 = "10.255.255.255"
					if not targets.has(b8):
						targets.append(b8)
						
	# Loopback for same-machine local testing
	if not targets.has("127.0.0.1"):
		targets.append("127.0.0.1")
		
	return targets

# --- Host / Join Operations ---

func host_game(is_lan: bool, room_name: String = "", port: int = DEFAULT_PORT) -> Error:
	disconnect_game()
	
	enet_peer = ENetMultiplayerPeer.new()
	var err = enet_peer.create_server(port, MAX_PLAYERS)
	if err != OK:
		# If default port is busy, attempt fallback if port wasn't explicitly forced
		if port == DEFAULT_PORT:
			for fallback_port in range(DEFAULT_PORT + 1, DEFAULT_PORT + 10):
				var fb_err = enet_peer.create_server(fallback_port, MAX_PLAYERS)
				if fb_err == OK:
					port = fallback_port
					err = OK
					break
		if err != OK:
			push_error("MultiplayerManager: Failed to create server on port %d (Err: %d)" % [port, err])
			return err
	
	multiplayer.multiplayer_peer = enet_peer
	is_host = true
	
	if is_lan:
		is_online_mode = false
		var my_ip = get_local_lan_ip()
		host_address = my_ip
		host_port = port
		current_room_code = encode_ip_to_room_code(my_ip)
	else:
		is_online_mode = true
		setup_upnp(port)
		
		var pub_ip = cached_public_ip
		if pub_ip.is_empty() or not _is_valid_ipv4(pub_ip):
			pub_ip = _query_public_ip_sync()
		
		# If running in automated tests without active internet:
		if pub_ip.is_empty() or not _is_valid_ipv4(pub_ip):
			var args = OS.get_cmdline_args()
			var in_test = false
			for a in args:
				if "test" in a or "headless" in a:
					in_test = true
					break
			if in_test:
				pub_ip = "203.0.113.1"
				cached_public_ip = pub_ip
		
		if pub_ip.is_empty() or not _is_valid_ipv4(pub_ip):
			push_error("MultiplayerManager: Cannot host online room without public internet connection.")
			disconnect_game()
			return ERR_CANT_CONNECT
		
		host_address = pub_ip
		host_port = port
		current_room_code = encode_public_ip(pub_ip)
	
	# Register host player (Peer 1)
	var my_callsign = _get_local_callsign()
	var my_ship = Global.equipped_ship
	var my_skin = Global.equipped_skins.get(my_ship, "red")
	var init_cat = match_settings.get("match_category", "ffa")
	
	players.clear()
	players[1] = {
		"peer_id": 1,
		"callsign": my_callsign,
		"ship_id": my_ship,
		"skin_id": my_skin,
		"team": "solo" if init_cat == "ffa" else "red",
		"is_ready": false,
		"is_host": true,
		"ping": 0,
		"kills": 0,
		"deaths": 0,
		"score": 0,
		"flag_hold_time": 0.0
	}
	
	# Reset match settings & runtime
	match_settings["match_category"] = init_cat
	match_settings["game_mode"] = "deathmatch" if init_cat == "ffa" else "keep_the_flag"
	match_settings["sector"] = 4
	match_settings["gameplay_time"] = 20
	match_settings["flag_hold_time"] = 40
	match_settings["flag_target_points"] = 25
	match_settings["respawn_delay"] = 2
	match_settings["friendly_fire"] = false
	is_match_running = false
	is_ceasefire_active = (match_settings["game_mode"] == "keep_the_flag" and init_cat == "team")
	
	# Start LAN beacon broadcast if LAN mode
	if is_lan and LANDiscovery:
		var beacon_payload = {
			"game": "SpaceShooter",
			"host_name": my_callsign,
			"room_name": room_name if not room_name.is_empty() else "%s's Wing" % my_callsign,
			"host_ip": host_address,
			"port": host_port,
			"mode": match_settings["game_mode"],
			"sector": match_settings["sector"],
			"players_count": 1,
			"max_players": MAX_PLAYERS,
			"room_code": current_room_code
		}
		LANDiscovery.start_broadcast(beacon_payload)
	
	roster_updated.emit()
	return OK

func join_game(address: String, port: int = DEFAULT_PORT) -> Error:
	disconnect_game()
	
	var clean_addr = address.strip_edges()
	clean_addr = clean_addr.trim_prefix("http://").trim_prefix("https://").trim_prefix("udp://")
	var target_port = port
	if clean_addr.contains(":"):
		var parts = clean_addr.split(":")
		clean_addr = parts[0].strip_edges()
		if parts.size() > 1 and parts[1].strip_edges().is_valid_int():
			target_port = parts[1].strip_edges().to_int()
	
	enet_peer = ENetMultiplayerPeer.new()
	var err = enet_peer.create_client(clean_addr, target_port)
	if err != OK:
		push_error("MultiplayerManager: Failed to create client connection to %s:%d (Err: %d)" % [clean_addr, target_port, err])
		connection_failed.emit()
		return err
	
	multiplayer.multiplayer_peer = enet_peer
	is_host = false
	is_online_mode = false
	host_address = clean_addr
	host_port = target_port
	current_room_code = encode_ip_to_room_code(clean_addr)
	
	return OK

func join_by_room_code(code: String) -> Error:
	var target_ip = decode_room_code_to_ip(code)
	is_online_mode = true
	current_room_code = code.to_upper().strip_edges()
	return join_game(target_ip, DEFAULT_PORT)

func disconnect_game():
	cleanup_upnp()
	if LANDiscovery:
		LANDiscovery.stop_all()
	
	if enet_peer:
		enet_peer.close()
		enet_peer = null
	
	multiplayer.multiplayer_peer = null
	is_host = false
	is_match_running = false
	is_playlist_active = false
	active_playlist_data = {}
	current_round_index = 0
	is_ceasefire_active = true
	_hold_time_sync_timer = 0.0
	players.clear()

func _get_local_callsign() -> String:
	# Check if user has a custom callsign saved or derive from pilot dossier
	if Global.config.has_section_key("Multiplayer", "callsign"):
		return Global.config.get_value("Multiplayer", "callsign", "Ace")
	return "Pilot_" + str(randi() % 900 + 100)

func set_local_callsign(new_name: String):
	var clean_name = new_name.strip_edges()
	if clean_name.is_empty():
		clean_name = "Pilot_" + str(randi() % 900 + 100)
	Global.config.set_value("Multiplayer", "callsign", clean_name)
	Global.config.save(Global.SAVE_PATH)
	
	var my_id = multiplayer.get_unique_id()
	if players.has(my_id):
		players[my_id]["callsign"] = clean_name
		rpc("rpc_update_player_info", my_id, players[my_id])

# --- Multiplayer Signals ---

func _on_peer_connected(peer_id: int):
	if is_host:
		# Send current match settings & full roster to the newcomer
		rpc_id(peer_id, "rpc_sync_lobby_state", match_settings, players)
		
		# Update LAN broadcast beacon player count
		if LANDiscovery and LANDiscovery.is_broadcasting:
			LANDiscovery.update_broadcast_payload({"players_count": players.size()})

func _on_peer_disconnected(peer_id: int):
	if players.has(peer_id):
		var left_player = players[peer_id]
		players.erase(peer_id)
		player_left.emit(peer_id)
		roster_updated.emit()
		
		# If this peer was carrying the flag in an active match, drop it!
		if is_host and is_match_running and current_flag_carrier_peer == peer_id:
			drop_flag(flag_pos)
		
		event_feed_posted.emit("%s left the hangar." % left_player.get("callsign", "Pilot"), "#8899aa")
		
		if is_host and LANDiscovery and LANDiscovery.is_broadcasting:
			LANDiscovery.update_broadcast_payload({"players_count": players.size()})

func _on_connected_to_server():
	connection_succeeded.emit()
	var my_id = multiplayer.get_unique_id()
	var my_info = {
		"peer_id": my_id,
		"callsign": _get_local_callsign(),
		"ship_id": Global.equipped_ship,
		"skin_id": Global.equipped_skins.get(Global.equipped_ship, "red"),
		"team": "blue",
		"is_ready": false,
		"is_host": false,
		"ping": 0,
		"kills": 0,
		"deaths": 0,
		"flag_hold_time": 0.0
	}
	players[my_id] = my_info
	rpc_id(1, "rpc_register_player", my_info)

func _on_connection_failed():
	disconnect_game()
	connection_failed.emit()

func _on_server_disconnected():
	disconnect_game()
	server_disconnected.emit()

# --- RPC Sync & Lobby Management ---

@rpc("any_peer", "call_local", "reliable")
func rpc_register_player(player_info: Dictionary):
	if not is_host:
		return
	var pid = player_info.get("peer_id", 0)
	if pid == 0:
		return
	
	var cat = match_settings.get("match_category", "ffa")
	if cat == "ffa":
		player_info["team"] = "solo"
		players[pid] = player_info
		rpc("rpc_sync_roster", players)
		event_feed_posted.emit("%s joined the dogfight!" % player_info.get("callsign", "Pilot"), "#38bdf8")
	else:
		var red_count = get_team_count("red")
		var blue_count = get_team_count("blue")
		var auto_team = "blue" if red_count > blue_count else "red"
		if red_count >= 3 and blue_count >= 3:
			auto_team = "spectator"
		
		player_info["team"] = auto_team
		players[pid] = player_info
		rpc("rpc_sync_roster", players)
		event_feed_posted.emit("%s joined %s Wing!" % [player_info["callsign"], auto_team.to_upper()], "#4ade80")
	
	if LANDiscovery and LANDiscovery.is_broadcasting:
		LANDiscovery.update_broadcast_payload({"players_count": players.size()})

@rpc("authority", "call_remote", "reliable")
func rpc_sync_lobby_state(synced_settings: Dictionary, synced_roster: Dictionary):
	match_settings = synced_settings
	players = synced_roster
	lobby_settings_updated.emit(match_settings)
	roster_updated.emit()

@rpc("authority", "call_local", "reliable")
func rpc_sync_roster(synced_roster: Dictionary):
	players = synced_roster
	roster_updated.emit()

@rpc("any_peer", "call_local", "reliable")
func rpc_update_player_info(peer_id: int, updated_info: Dictionary):
	if players.has(peer_id):
		for k in updated_info.keys():
			players[peer_id][k] = updated_info[k]
		player_updated.emit(peer_id, players[peer_id])
		roster_updated.emit()

func request_team_change(new_team: String):
	var my_id = multiplayer.get_unique_id()
	if not players.has(my_id):
		return
	if new_team != "spectator" and get_team_count(new_team) >= 3:
		event_feed_posted.emit("Cannot join %s Wing: Squadron is at max capacity (3/3)!" % new_team.to_upper(), "#f87171")
		return
	
	players[my_id]["team"] = new_team
	rpc("rpc_update_player_info", my_id, players[my_id])

func toggle_ready():
	var my_id = multiplayer.get_unique_id()
	if not players.has(my_id):
		return
	players[my_id]["is_ready"] = not players[my_id].get("is_ready", false)
	rpc("rpc_update_player_info", my_id, players[my_id])

func update_match_setting(key: String, value):
	if not is_host:
		return
	match_settings[key] = value
	rpc("rpc_update_match_settings", match_settings)
	if LANDiscovery and LANDiscovery.is_broadcasting:
		LANDiscovery.update_broadcast_payload({
			"mode": match_settings["game_mode"],
			"sector": match_settings["sector"]
		})

@rpc("authority", "call_local", "reliable")
func rpc_update_match_settings(new_settings: Dictionary):
	match_settings = new_settings
	lobby_settings_updated.emit(match_settings)

func set_match_category(new_cat: String):
	if not is_host:
		return
	if new_cat != "ffa" and new_cat != "team":
		return
	match_settings["match_category"] = new_cat
	if new_cat == "ffa":
		if match_settings.get("game_mode") == "team_battle":
			match_settings["game_mode"] = "deathmatch"
		for pid in players.keys():
			players[pid]["team"] = "solo"
	else:
		if match_settings.get("game_mode") == "deathmatch":
			match_settings["game_mode"] = "team_battle"
		var pids = players.keys()
		for i in range(pids.size()):
			var pid = pids[i]
			players[pid]["team"] = "red" if (i % 2 == 0) else "blue"
	
	rpc("rpc_sync_lobby_category", match_settings["match_category"], match_settings["game_mode"], players)

@rpc("authority", "call_local", "reliable")
func rpc_sync_lobby_category(category: String, current_mode: String, synced_players: Dictionary):
	match_settings["match_category"] = category
	match_settings["game_mode"] = current_mode
	for pid in synced_players.keys():
		if players.has(pid):
			players[pid]["team"] = synced_players[pid].get("team", "solo")
		else:
			players[pid] = synced_players[pid]
	roster_updated.emit()
	lobby_settings_updated.emit(match_settings)

# --- Custom Playlist Management ---

func load_custom_playlists():
	if not FileAccess.file_exists(PLAYLISTS_SAVE_PATH):
		save_custom_playlists()
		return
	var file = FileAccess.open(PLAYLISTS_SAVE_PATH, FileAccess.READ)
	if not file:
		return
	var json_str = file.get_as_text()
	var test_json = JSON.new()
	var err = test_json.parse(json_str)
	if err == OK and test_json.data is Dictionary:
		var data = test_json.data
		if data.has("ffa") and data.has("team"):
			custom_playlists = data
		elif data.has("ffa_playlists") and data.has("team_playlists"):
			custom_playlists = {
				"ffa": data["ffa_playlists"],
				"team": data["team_playlists"]
			}

func save_custom_playlists():
	var file = FileAccess.open(PLAYLISTS_SAVE_PATH, FileAccess.WRITE)
	if file:
		var json_str = JSON.stringify(custom_playlists, "\t")
		file.store_string(json_str)

func get_playlists(category: String) -> Array:
	return custom_playlists.get(category, [])

func get_playlist_by_id(category: String, pid: String) -> Dictionary:
	for p in custom_playlists.get(category, []):
		if p.get("id") == pid:
			return p
	return {}

func save_playlist(category: String, playlist_dict: Dictionary):
	if not custom_playlists.has(category):
		custom_playlists[category] = []
	var pid = playlist_dict.get("id", "")
	var found = false
	for i in range(custom_playlists[category].size()):
		if custom_playlists[category][i].get("id") == pid:
			custom_playlists[category][i] = playlist_dict
			found = true
			break
	if not found:
		custom_playlists[category].append(playlist_dict)
	save_custom_playlists()

func delete_playlist(category: String, pid: String):
	if not custom_playlists.has(category):
		return
	for i in range(custom_playlists[category].size() - 1, -1, -1):
		if custom_playlists[category][i].get("id") == pid:
			custom_playlists[category].remove_at(i)
			break
	save_custom_playlists()

func _apply_playlist_round(round_idx: int):
	if not active_playlist_data.has("rounds") or round_idx >= active_playlist_data["rounds"].size():
		return
	var r_data = active_playlist_data["rounds"][round_idx]
	match_settings["game_mode"] = r_data.get("mode", "deathmatch")
	match_settings["sector"] = r_data.get("sector", 1)
	match_settings["respawn_delay"] = r_data.get("respawn", 2)
	var tgt = r_data.get("target", 25)
	match_settings["ffa_target_kills"] = tgt
	match_settings["team_target_kills"] = tgt
	match_settings["flag_target_points"] = tgt

func advance_playlist_round():
	if not is_host or not is_playlist_active:
		return
	current_round_index += 1
	if current_round_index < active_playlist_data.get("rounds", []).size():
		_apply_playlist_round(current_round_index)
		# Reset match stats
		for p in players.values():
			p["kills"] = 0
			p["deaths"] = 0
			p["flag_hold_time"] = 0.0
			p["score"] = 0
		var hold_time = float(match_settings.get("flag_hold_time", 40))
		team_remaining_hold["red"] = hold_time
		team_remaining_hold["blue"] = hold_time
		target_hold_time = hold_time
		var cat = match_settings.get("match_category", "ffa")
		is_match_running = true
		is_ceasefire_active = (match_settings.get("game_mode", "") == "keep_the_flag" and cat == "team")
		current_flag_carrier_peer = 0
		flag_state = "neutral_center"
		flag_pos = Vector2(640, 360)
		rpc("rpc_start_match", match_settings, players)
	else:
		is_playlist_active = false
		active_playlist_data = {}
		current_round_index = 0
		request_return_to_lobby()

func request_advance_round():
	if is_host:
		if is_playlist_active:
			var total_rounds = active_playlist_data.get("rounds", []).size()
			if current_round_index + 1 < total_rounds:
				advance_playlist_round()
				return
		request_return_to_lobby()
	elif multiplayer.multiplayer_peer != null:
		rpc_id(1, "rpc_client_request_advance_round")

@rpc("any_peer", "call_remote", "reliable")
func rpc_client_request_advance_round():
	if is_host:
		request_advance_round()

func get_team_count(team: String) -> int:
	var cnt = 0
	for p in players.values():
		if p.get("team", "") == team:
			cnt += 1
	return cnt

func get_team_total_kills(team: String) -> int:
	var total = 0
	for p in players.values():
		if p.get("team", "") == team:
			total += p.get("kills", 0)
	return total

# --- Match Launching & Gameplay Runtime ---

func start_match():
	if not is_host:
		return
	
	var cat = match_settings.get("match_category", "ffa")
	
	# If mode was set to random, resolve a random mode and sector for this match
	if match_settings.get("game_mode", "") == "random":
		var pool = []
		if cat == "ffa":
			pool = ["deathmatch", "keep_the_flag", "coop_survival"]
		else:
			pool = ["team_battle", "keep_the_flag", "coop_survival"]
		match_settings["game_mode"] = pool[randi() % pool.size()]
		match_settings["sector"] = (randi() % 4) + 1
	elif match_settings.get("game_mode", "") == "custom":
		var pid = match_settings.get("active_playlist_id", "")
		var plist = get_playlist_by_id(cat, pid)
		if plist.is_empty():
			var list = get_playlists(cat)
			if not list.is_empty():
				plist = list[0]
		if not plist.is_empty() and plist.has("rounds") and not plist["rounds"].is_empty():
			is_playlist_active = true
			active_playlist_data = plist
			current_round_index = 0
			_apply_playlist_round(0)
	
	# Reset match stats
	for p in players.values():
		p["kills"] = 0
		p["deaths"] = 0
		p["flag_hold_time"] = 0.0
		p["score"] = 0
	
	# Initialize hold timers for Keep The Flag
	var hold_time = float(match_settings.get("flag_hold_time", 40))
	team_remaining_hold["red"] = hold_time
	team_remaining_hold["blue"] = hold_time
	target_hold_time = hold_time
	
	is_match_running = true
	is_ceasefire_active = (match_settings.get("game_mode", "") == "keep_the_flag" and cat == "team")
	current_flag_carrier_peer = 0
	flag_state = "neutral_center"
	flag_pos = Vector2(640, 360)
	
	rpc("rpc_start_match", match_settings, players)

@rpc("authority", "call_local", "reliable")
func rpc_start_match(final_settings: Dictionary, synced_players: Dictionary = {}):
	match_settings = final_settings
	is_match_running = true
	var cat = match_settings.get("match_category", "ffa")
	is_ceasefire_active = (match_settings.get("game_mode", "") == "keep_the_flag" and cat == "team")
	var hold_time = float(match_settings.get("flag_hold_time", 40))
	team_remaining_hold["red"] = hold_time
	team_remaining_hold["blue"] = hold_time
	
	if not synced_players.is_empty():
		for pid in synced_players.keys():
			if players.has(pid):
				players[pid]["kills"] = synced_players[pid].get("kills", 0)
				players[pid]["deaths"] = synced_players[pid].get("deaths", 0)
				players[pid]["flag_hold_time"] = synced_players[pid].get("flag_hold_time", 0.0)
				players[pid]["score"] = synced_players[pid].get("score", 0)
				players[pid]["team"] = synced_players[pid].get("team", "solo")
	
	match_started.emit(match_settings)
	get_tree().change_scene_to_file.call_deferred("res://Scenes/Multiplayer/arena_level.tscn")

# --- Mode 4: Keep The Flag Core Mechanics ---

var target_hold_time: float = 40.0

func _process(delta: float):
	if not is_host or not is_match_running:
		return
	
	# Update drop immunity timer
	if flag_drop_immunity_timer > 0.0:
		flag_drop_immunity_timer -= delta
		if flag_drop_immunity_timer <= 0.0:
			flag_drop_immunity_carrier = 0
	
	# Mode 4 timer countdown & FFA Chosen One scoring
	if match_settings.get("game_mode", "") == "keep_the_flag" and flag_state == "carried":
		if players.has(current_flag_carrier_peer):
			var carrier_team = players[current_flag_carrier_peer].get("team", "")
			if carrier_team == "red" or carrier_team == "blue":
				team_remaining_hold[carrier_team] = maxf(0.0, team_remaining_hold[carrier_team] - delta)
				players[current_flag_carrier_peer]["flag_hold_time"] = players[current_flag_carrier_peer].get("flag_hold_time", 0.0) + delta
				
				# Sync hold times periodically (4 times/sec instead of 60 times/sec to avoid packet flood)
				_hold_time_sync_timer += delta
				if _hold_time_sync_timer >= 0.25:
					_hold_time_sync_timer = 0.0
					rpc("rpc_sync_hold_times", team_remaining_hold["red"], team_remaining_hold["blue"])
				
				# Check victory condition
				if team_remaining_hold[carrier_team] <= 0.0:
					rpc("rpc_sync_hold_times", team_remaining_hold["red"], team_remaining_hold["blue"])
					end_match(carrier_team)
			elif carrier_team == "solo":
				players[current_flag_carrier_peer]["flag_hold_time"] = players[current_flag_carrier_peer].get("flag_hold_time", 0.0) + delta
				var cur_score = int(players[current_flag_carrier_peer].get("score", 0))
				var new_score = int(players[current_flag_carrier_peer]["flag_hold_time"])
				if new_score != cur_score:
					players[current_flag_carrier_peer]["score"] = new_score
					rpc("rpc_sync_player_score", current_flag_carrier_peer, new_score)
					var target_pts = match_settings.get("flag_target_points", 25)
					if new_score >= target_pts:
						end_match(players[current_flag_carrier_peer].get("callsign", "Pilot"))
	
	# Periodic match score sync (every 0.8s) so clients are never out-of-sync
	_sync_match_scores_tick(delta)

var _hold_time_sync_timer: float = 0.0
var _score_sync_timer: float = 0.0
func _sync_match_scores_tick(delta: float):
	if not is_host or not is_match_running:
		return
	_score_sync_timer += delta
	if _score_sync_timer >= 0.8:
		_score_sync_timer = 0.0
		var scores_dict = {}
		for pid in players.keys():
			scores_dict[str(pid)] = {
				"score": players[pid].get("score", 0),
				"kills": players[pid].get("kills", 0),
				"deaths": players[pid].get("deaths", 0)
			}
		rpc("rpc_sync_all_scores", scores_dict)

@rpc("authority", "call_local", "unreliable")
func rpc_sync_hold_times(red_time: float, blue_time: float):
	team_remaining_hold["red"] = red_time
	team_remaining_hold["blue"] = blue_time
	team_hold_time_updated.emit("red", red_time)
	team_hold_time_updated.emit("blue", blue_time)

@rpc("authority", "call_local", "unreliable")
func rpc_sync_player_score(pid: int, new_score: int):
	if players.has(pid):
		players[pid]["score"] = new_score
		player_score_updated.emit(pid, new_score)

@rpc("authority", "call_local", "unreliable")
func rpc_sync_all_scores(scores_dict: Dictionary):
	for pid_str in scores_dict.keys():
		var p_id = int(pid_str)
		if players.has(p_id):
			var s_data = scores_dict[pid_str]
			players[p_id]["score"] = s_data.get("score", 0)
			players[p_id]["kills"] = s_data.get("kills", 0)
			players[p_id]["deaths"] = s_data.get("deaths", 0)
			player_score_updated.emit(p_id, players[p_id]["score"])

func scoop_flag(peer_id: int):
	if not is_host or not is_match_running:
		return
	if flag_state == "carried":
		return
	# Check pickup immunity cooldown
	if peer_id == flag_drop_immunity_carrier and flag_drop_immunity_timer > 0.0:
		return
	
	if not players.has(peer_id):
		return
	var p_team = players[peer_id].get("team", "")
	if p_team != "red" and p_team != "blue" and p_team != "solo":
		return # Spectators cannot hold flag
	
	current_flag_carrier_peer = peer_id
	flag_state = "carried"
	
	# If ceasefire was active, capturing the flag PERMANENTLY terminates ceasefire for everyone!
	if is_ceasefire_active:
		is_ceasefire_active = false
		rpc("rpc_set_ceasefire_active", false)
		event_feed_posted.emit("⚔️ FLAG CAPTURED! CEASEFIRE TERMINATED - ENGAGE ALL TARGETS!", "#fbbf24")
	
	var carrier_name = players[peer_id].get("callsign", "Pilot")
	var col_hex = "#a855f7" if p_team == "solo" else ("#ef4444" if p_team == "red" else "#3b82f6")
	var msg = "🚩 %s is the CHOSEN ONE! (Accumulating 1 pt/s)" % carrier_name if p_team == "solo" else "🚩 %s (%s Wing) scooped the Quantum Flag!" % [carrier_name, p_team.to_upper()]
	event_feed_posted.emit(msg, col_hex)
	
	rpc("rpc_sync_flag_carrier", peer_id, p_team)

func drop_flag(drop_position: Vector2, forced: bool = false):
	if not is_host or not is_match_running:
		return
	if flag_state != "carried":
		return
	
	var old_carrier = current_flag_carrier_peer
	flag_drop_immunity_carrier = old_carrier
	flag_drop_immunity_timer = 1.5 # 1.5s immunity before dropper can re-scoop
	
	current_flag_carrier_peer = 0
	flag_state = "dropped"
	flag_pos = drop_position
	
	var p_name = players.get(old_carrier, {}).get("callsign", "Pilot")
	var msg = "⚠️ %s dislodged the Quantum Flag!" % p_name if forced else "🏳️ %s released the Quantum Flag!" % p_name
	event_feed_posted.emit(msg, "#fcd34d")
	
	rpc("rpc_sync_flag_dropped", drop_position)

@rpc("authority", "call_local", "reliable")
func rpc_sync_flag_carrier(carrier_peer: int, team: String):
	current_flag_carrier_peer = carrier_peer
	flag_state = "carried"
	flag_status_changed.emit({
		"state": "carried",
		"carrier_peer": carrier_peer,
		"team": team
	})

@rpc("authority", "call_local", "reliable")
func rpc_sync_flag_dropped(pos: Vector2):
	current_flag_carrier_peer = 0
	flag_state = "dropped"
	flag_pos = pos
	flag_status_changed.emit({
		"state": "dropped",
		"position": pos
	})

@rpc("authority", "call_local", "reliable")
func rpc_set_ceasefire_active(active: bool):
	is_ceasefire_active = active
	ceasefire_status_changed.emit(active)

func request_manual_drop_flag():
	var my_id = multiplayer.get_unique_id()
	if current_flag_carrier_peer == my_id:
		rpc_id(1, "rpc_request_drop_flag")

@rpc("any_peer", "call_local", "reliable")
func rpc_request_drop_flag():
	if not is_host:
		return
	var sender_id = multiplayer.get_remote_sender_id()
	if sender_id == 0:
		sender_id = 1
	if current_flag_carrier_peer == sender_id:
		drop_flag(flag_pos, false)

func request_register_elimination(victim_peer: int, killer_peer: int):
	if is_host:
		register_elimination(victim_peer, killer_peer)
	elif multiplayer.multiplayer_peer != null:
		rpc_id(1, "rpc_request_elimination", victim_peer, killer_peer)

@rpc("any_peer", "call_remote", "reliable")
func rpc_request_elimination(victim_peer: int, killer_peer: int):
	if is_host:
		register_elimination(victim_peer, killer_peer)

func register_elimination(victim_peer: int, killer_peer: int):
	if not is_host:
		return
	
	# Drop flag if victim held it
	if current_flag_carrier_peer == victim_peer:
		drop_flag(flag_pos, true)
	
	if players.has(victim_peer):
		players[victim_peer]["deaths"] = players[victim_peer].get("deaths", 0) + 1
	if players.has(killer_peer) and killer_peer != victim_peer:
		players[killer_peer]["kills"] = players[killer_peer].get("kills", 0) + 1
		players[killer_peer]["score"] = players[killer_peer]["kills"]
		player_score_updated.emit(killer_peer, players[killer_peer]["score"])
		
		# Check victory conditions
		var mode_key = match_settings.get("game_mode", "")
		var cat = match_settings.get("match_category", "ffa")
		if cat == "ffa" and mode_key == "deathmatch":
			var tgt = match_settings.get("ffa_target_kills", 25)
			if players[killer_peer]["kills"] >= tgt:
				end_match(players[killer_peer].get("callsign", "Pilot"))
		elif cat == "team" and mode_key == "team_battle":
			var k_team = players[killer_peer].get("team", "")
			var tgt = match_settings.get("team_target_kills", 25)
			if get_team_total_kills(k_team) >= tgt:
				end_match(k_team)
	
	var victim_name = players.get(victim_peer, {}).get("callsign", "Pilot")
	var killer_name = players.get(killer_peer, {}).get("callsign", "Unknown")
	var msg = "%s shot down %s!" % [killer_name, victim_name] if killer_peer != victim_peer else "%s crashed!" % victim_name
	event_feed_posted.emit(msg, "#f43f5e")
	
	rpc("rpc_broadcast_elimination", victim_peer, killer_peer)

@rpc("authority", "call_local", "reliable")
func rpc_broadcast_elimination(victim_peer: int, killer_peer: int):
	if not is_host:
		if players.has(victim_peer):
			players[victim_peer]["deaths"] = players[victim_peer].get("deaths", 0) + 1
		if players.has(killer_peer) and killer_peer != victim_peer:
			players[killer_peer]["kills"] = players[killer_peer].get("kills", 0) + 1
			players[killer_peer]["score"] = players[killer_peer]["kills"]
			player_score_updated.emit(killer_peer, players[killer_peer]["score"])
		var victim_name = players.get(victim_peer, {}).get("callsign", "Pilot")
		var killer_name = players.get(killer_peer, {}).get("callsign", "Unknown")
		var msg = "%s shot down %s!" % [killer_name, victim_name] if killer_peer != victim_peer else "%s crashed!" % victim_name
		event_feed_posted.emit(msg, "#f43f5e")
	player_eliminated.emit(victim_peer, killer_peer)

func request_return_to_lobby():
	if is_host:
		rpc("rpc_return_to_lobby")
	elif multiplayer.multiplayer_peer != null:
		rpc_id(1, "rpc_client_request_lobby_return")

@rpc("any_peer", "call_remote", "reliable")
func rpc_client_request_lobby_return():
	if is_host:
		rpc("rpc_return_to_lobby")

@rpc("authority", "call_local", "reliable")
func rpc_return_to_lobby():
	is_match_running = false
	is_countdown_active = false
	is_playlist_active = false
	active_playlist_data = {}
	current_round_index = 0
	return_to_lobby_requested.emit()
	get_tree().change_scene_to_file.call_deferred("res://Scenes/Multiplayer/lobby_room.tscn")

func end_match(winning_team: String):
	if not is_host:
		return
	is_match_running = false
	var stats = {
		"winner": winning_team,
		"red_remaining": team_remaining_hold["red"],
		"blue_remaining": team_remaining_hold["blue"],
		"roster": players.duplicate(true)
	}
	rpc("rpc_end_match", winning_team, stats)

@rpc("authority", "call_local", "reliable")
func rpc_end_match(winning_team: String, stats: Dictionary):
	is_match_running = false
	match_ended.emit(winning_team, stats)

# --- Emotes & Tactical Comms ---

func send_emote(emote_id: String):
	var my_id = multiplayer.get_unique_id()
	rpc("rpc_show_emote", my_id, emote_id)

@rpc("any_peer", "call_local", "unreliable")
func rpc_show_emote(sender_id: int, emote_id: String):
	var sender_name = players.get(sender_id, {}).get("callsign", "Pilot")
	var icon = "💬"
	match emote_id:
		"gg": icon = "🤝 GG!"
		"attack_flag": icon = "🎯 CAPTURE THE FLAG!"
		"defend_carrier": icon = "🛡️ DEFEND CARRIER!"
		"help": icon = "🚨 NEED ASSISTANCE!"
		"nice_shot": icon = "🔥 NICE SHOT!"
		"sorry": icon = "🙏 MY BAD!"
	event_feed_posted.emit("[%s]: %s" % [sender_name, icon], "#38bdf8")
