extends Area2D

@export var damage_radius: float = 220.0

@onready var collision_shape: CollisionShape2D = $CollisionShape2D

var state: String = "neutral_center" # "neutral_center", "carried", "dropped"
var carrier_peer_id: int = 0
var carrier_node: Node2D = null
var anim_time: float = 0.0

var home_position: Vector2 = Vector2(640, 360)

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	position = home_position
	body_entered.connect(_on_body_entered)
	
	MultiplayerManager.flag_status_changed.connect(_on_flag_status_changed)
	MultiplayerManager.ceasefire_status_changed.connect(_on_ceasefire_status_changed)

func _process(delta: float):
	anim_time += delta
	
	if state == "carried":
		if carrier_node and is_instance_valid(carrier_node):
			# Trailing tether behind carrier
			var forward = Vector2.UP.rotated(carrier_node.rotation)
			var target_pos = carrier_node.global_position - forward * 50.0
			global_position = global_position.lerp(target_pos, delta * 14.0)
			rotation = carrier_node.rotation
		else:
			# Lost carrier reference, search in tree
			_find_carrier_node()
	else:
		rotation = sin(anim_time * 2.0) * 0.1
	
	queue_redraw()

func _find_carrier_node():
	if carrier_peer_id == 0:
		carrier_node = null
		return
	var players_group = get_tree().get_nodes_in_group("multiplayer_players")
	for p in players_group:
		if p.get("peer_id") == carrier_peer_id:
			carrier_node = p
			return

func _on_flag_status_changed(data: Dictionary):
	state = data.get("state", "neutral_center")
	if state == "carried":
		carrier_peer_id = data.get("carrier_peer", 0)
		_find_carrier_node()
		monitoring = false
	elif state == "dropped":
		carrier_peer_id = 0
		carrier_node = null
		global_position = data.get("position", global_position)
		monitoring = true
	elif state == "neutral_center":
		carrier_peer_id = 0
		carrier_node = null
		global_position = home_position
		monitoring = true

func _on_ceasefire_status_changed(_active: bool):
	queue_redraw()

func _on_body_entered(body: Node2D):
	if not MultiplayerManager.is_host:
		return
	if state == "carried":
		return
	
	var pid = body.get("peer_id")
	if pid != null and pid is int:
		MultiplayerManager.scoop_flag(pid)

func _draw():
	# 1. Draw ceasefire zone ring around home_position when flag is neutral / in center
	var is_ceasefire = MultiplayerManager.is_ceasefire_active
	var local_home = to_local(home_position)
	
	if is_ceasefire:
		var pulse_alpha = 0.5 + 0.3 * sin(anim_time * 4.0)
		var ring_color = Color(0.2, 0.75, 1.0, pulse_alpha)
		
		# Outer zone perimeter ring
		draw_arc(local_home, damage_radius, 0, TAU, 64, ring_color, 2.5)
		
		# Inner accent ring
		var inner_color = Color(0.3, 0.9, 0.7, pulse_alpha * 0.6)
		draw_arc(local_home, damage_radius - 8.0, 0, TAU, 48, inner_color, 1.2)
		
		# Radial radar ticks
		for i in range(12):
			var angle = i * (TAU / 12.0) + (anim_time * 0.2)
			var p1 = local_home + Vector2.RIGHT.rotated(angle) * (damage_radius - 12.0)
			var p2 = local_home + Vector2.RIGHT.rotated(angle) * (damage_radius + 4.0)
			draw_line(p1, p2, ring_color, 1.5)
	
	# 2. If carried, draw glowing tether beam to carrier
	if state == "carried" and carrier_node and is_instance_valid(carrier_node):
		var local_carrier = to_local(carrier_node.global_position)
		var tether_color = Color(1.0, 0.82, 0.2, 0.8 + 0.2 * sin(anim_time * 8.0))
		draw_line(Vector2.ZERO, local_carrier, tether_color, 3.0)
		draw_line(Vector2.ZERO, local_carrier, Color(1, 1, 1, 0.9), 1.2)
	
	# 3. Procedural Quantum Flag Graphics
	var bob_offset = Vector2(0, sin(anim_time * 3.5) * 6.0) if state != "carried" else Vector2.ZERO
	
	# Glowing quantum aura
	var aura_color = Color(0.2, 0.75, 1.0, 0.25 + 0.15 * sin(anim_time * 5.0))
	draw_circle(bob_offset, 28.0, aura_color)
	
	# Staff / Spire
	var staff_top = bob_offset + Vector2(-10, -26)
	var staff_bottom = bob_offset + Vector2(-10, 24)
	draw_line(staff_top, staff_bottom, Color(0.85, 0.95, 1.0), 3.5)
	
	# Holographic Pennant
	var p1 = bob_offset + Vector2(-8, -24)
	var p2 = bob_offset + Vector2(26, -11)
	var p3 = bob_offset + Vector2(-8, 2)
	var pennant_pts = PackedVector2Array([p1, p2, p3])
	var pennant_col = Color(1.0, 0.75, 0.2, 0.95)
	draw_colored_polygon(pennant_pts, pennant_col)
	
	# Inner highlight on pennant
	var h1 = bob_offset + Vector2(-6, -20)
	var h2 = bob_offset + Vector2(18, -11)
	var h3 = bob_offset + Vector2(-6, -2)
	draw_colored_polygon(PackedVector2Array([h1, h2, h3]), Color(1.0, 1.0, 1.0, 0.45))
	
	# Spire tip quantum core
	draw_circle(staff_top, 5.0, Color(0.3, 0.9, 1.0))
	draw_circle(staff_top, 2.5, Color(1, 1, 1))
	
	# Base energy ring
	draw_arc(staff_bottom, 12.0, 0, TAU, 24, Color(0.25, 0.8, 1.0, 0.7), 1.8)
