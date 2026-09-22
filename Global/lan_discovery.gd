extends Node

signal room_discovered(room_data: Dictionary)
signal room_expired(room_key: String)

const BROADCAST_PORT: int = 8910
const BROADCAST_INTERVAL: float = 1.0
const ROOM_TIMEOUT: float = 3.5

var udp_peer: PacketPeerUDP = null
var is_broadcasting: bool = false
var is_listening: bool = false
var broadcast_timer: float = 0.0
var broadcast_payload: Dictionary = {}

# Discovered rooms: key -> { "data": Dictionary, "last_seen": float }
var discovered_rooms: Dictionary = {}

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS

func start_broadcast(payload: Dictionary) -> bool:
	stop_all()
	udp_peer = PacketPeerUDP.new()
	udp_peer.set_broadcast_enabled(true)
	
	broadcast_payload = payload
	is_broadcasting = true
	broadcast_timer = 0.0
	_send_broadcast_packet()
	return true

func update_broadcast_payload(updated_data: Dictionary) -> void:
	for k in updated_data.keys():
		broadcast_payload[k] = updated_data[k]

func start_listening() -> bool:
	stop_all()
	udp_peer = PacketPeerUDP.new()
	var err = udp_peer.bind(BROADCAST_PORT)
	if err != OK:
		# If port is in use, attempt to bind with reuse if supported
		push_warning("LANDiscovery: Could not bind port %d (Err: %d)" % [BROADCAST_PORT, err])
		return false
	
	discovered_rooms.clear()
	is_listening = true
	return true

func stop_all() -> void:
	is_broadcasting = false
	is_listening = false
	if udp_peer:
		udp_peer.close()
		udp_peer = null
	discovered_rooms.clear()

func _process(delta: float) -> void:
	if is_broadcasting:
		broadcast_timer += delta
		if broadcast_timer >= BROADCAST_INTERVAL:
			broadcast_timer = 0.0
			_send_broadcast_packet()
			
	elif is_listening:
		_receive_packets()
		_clean_stale_rooms()

func refresh() -> void:
	discovered_rooms.clear()
	if not is_listening:
		start_listening()
	elif udp_peer:
		while udp_peer.get_available_packet_count() > 0:
			udp_peer.get_packet()

func _send_broadcast_packet() -> void:
	if not udp_peer:
		return
	var json_str = JSON.stringify(broadcast_payload)
	var bytes = json_str.to_utf8_buffer()
	
	var targets: Array[String] = ["255.255.255.255", "127.0.0.1"]
	if MultiplayerManager and MultiplayerManager.has_method("get_broadcast_addresses"):
		targets = MultiplayerManager.get_broadcast_addresses()
		
	for target_ip in targets:
		udp_peer.set_dest_address(target_ip, BROADCAST_PORT)
		udp_peer.put_packet(bytes)

func _receive_packets() -> void:
	if not udp_peer:
		return
	while udp_peer.get_available_packet_count() > 0:
		var sender_ip = udp_peer.get_packet_ip()
		var sender_port = udp_peer.get_packet_port()
		var packet = udp_peer.get_packet()
		var json_str = packet.get_string_from_utf8()
		
		var parsed = JSON.parse_string(json_str)
		if parsed is Dictionary and parsed.get("game", "") == "SpaceShooter":
			# BombSquad/Mini-Militia standard: Use sender_ip as the direct reachable address
			if sender_ip != "" and sender_ip != "0.0.0.0" and not sender_ip.begins_with("169.254."):
				if sender_ip != "127.0.0.1":
					parsed["host_ip"] = sender_ip
				elif not parsed.has("host_ip") or parsed["host_ip"] == "":
					parsed["host_ip"] = sender_ip
			elif not parsed.has("host_ip") or parsed["host_ip"] == "":
				parsed["host_ip"] = sender_ip
			
			var room_key = "%s:%d" % [parsed.get("host_ip", sender_ip), parsed.get("port", sender_port)]
			discovered_rooms[room_key] = {
				"data": parsed,
				"last_seen": Time.get_ticks_msec() / 1000.0
			}
			room_discovered.emit(parsed)

func _clean_stale_rooms() -> void:
	var now = Time.get_ticks_msec() / 1000.0
	var to_remove = []
	for key in discovered_rooms.keys():
		var entry = discovered_rooms[key]
		if (now - entry["last_seen"]) > ROOM_TIMEOUT:
			to_remove.append(key)
			
	for key in to_remove:
		discovered_rooms.erase(key)
		room_expired.emit(key)
