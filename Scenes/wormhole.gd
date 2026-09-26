extends Area2D

signal wormhole_entered(destination_sector_id: String)

@export var destination_sector: String = "cygnus"
var drift_speed: float = 85.0
var rotation_time: float = 0.0
var is_triggered: bool = false

@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var core_sprite: Sprite2D = $CoreSprite
@onready var ring_sprite: Sprite2D = $RingSprite
@onready var beacon_container: Control = $BeaconContainer
@onready var beacon_label: Label = $BeaconContainer/Panel/VBox/BeaconLabel
@onready var hazard_label: Label = $BeaconContainer/Panel/VBox/HazardLabel
@onready var particles: CPUParticles2D = $Particles
@onready var debris_container: Node2D = $DebrisContainer

var orbiting_rocks: Array[Node2D] = []

func _ready():
	add_to_group("wormholes")
	body_entered.connect(_on_body_entered)
	area_entered.connect(_on_area_entered)
	setup_destination(destination_sector)

func setup_destination(sector_id: String):
	destination_sector = sector_id
	if not is_inside_tree() or not is_node_ready():
		return
	var data = SectorData.get_sector(sector_id)
	
	# Clear previous orbiting debris if any
	for rock in orbiting_rocks:
		if is_instance_valid(rock):
			rock.queue_free()
	orbiting_rocks.clear()
	
	var theme_color: Color = data.get("theme_color", Color.CYAN)
	if core_sprite:
		core_sprite.modulate = theme_color
	if ring_sprite:
		ring_sprite.modulate = Color(theme_color.r, theme_color.g, theme_color.b, 0.75)
		
	if beacon_label:
		beacon_label.text = data.get("beacon_tag", "[ WARP PORTAL ]")
		beacon_label.modulate = theme_color
		
	if hazard_label:
		var risk = data.get("risk_level", "STANDARD RISK")
		var rew = data.get("reward_level", "STANDARD SALVAGE")
		hazard_label.text = "%s  |  %s" % [risk, rew]
		if sector_id == "void":
			hazard_label.modulate = Color(1.0, 0.3, 0.4)
		elif sector_id == "corona":
			hazard_label.modulate = Color(1.0, 0.7, 0.2)
		elif sector_id == "cygnus":
			hazard_label.modulate = Color(0.3, 1.0, 0.9)
		else:
			hazard_label.modulate = Color(0.7, 0.9, 1.0)
			
	# Particles styling
	if particles:
		particles.color = theme_color
		match sector_id:
			"debris":
				particles.amount = 32
				particles.initial_velocity_min = 40.0
				particles.initial_velocity_max = 80.0
				particles.orbit_velocity_min = 1.2
				particles.orbit_velocity_max = 2.4
			"cygnus":
				particles.amount = 45
				particles.initial_velocity_min = 60.0
				particles.initial_velocity_max = 120.0
				particles.orbit_velocity_min = 2.0
				particles.orbit_velocity_max = 3.5
			"corona":
				particles.amount = 40
				particles.initial_velocity_min = 80.0
				particles.initial_velocity_max = 160.0
				particles.orbit_velocity_min = 0.5
				particles.orbit_velocity_max = 1.5
			"void":
				particles.amount = 36
				particles.initial_velocity_min = 50.0
				particles.initial_velocity_max = 100.0
				particles.orbit_velocity_min = -2.5
				particles.orbit_velocity_max = -1.5

	# Distinctive geometric features per sector
	match sector_id:
		"debris":
			_setup_debris_singularity()
		"cygnus":
			pass
		"corona":
			pass
		"void":
			pass
			
	if Global.current_sector_id == "ghost":
		if beacon_label:
			beacon_label.add_theme_color_override("font_color", Color.BLACK)
			beacon_label.modulate = Color.WHITE
		if hazard_label:
			hazard_label.add_theme_color_override("font_color", Color.BLACK)
			hazard_label.modulate = Color.WHITE
		var panel = $BeaconContainer/Panel
		if panel:
			var style = StyleBoxFlat.new()
			style.bg_color = Color.WHITE
			style.content_margin_left = 12.0
			style.content_margin_right = 12.0
			style.content_margin_top = 4.0
			style.content_margin_bottom = 4.0
			style.border_width_bottom = 1
			style.border_width_left = 1
			style.border_width_right = 1
			style.border_width_top = 1
			style.border_color = Color.BLACK
			style.corner_radius_top_left = 6
			style.corner_radius_top_right = 6
			style.corner_radius_bottom_right = 6
			style.corner_radius_bottom_left = 6
			panel.add_theme_stylebox_override("panel", style)

	queue_redraw()

func _setup_debris_singularity():
	# Spawn 5 orbiting micro-debris rock fragments around the vortex
	var textures = [
		"res://Graphics/PNG/Meteors/meteorBrown_tiny1.png",
		"res://Graphics/PNG/Meteors/meteorBrown_tiny2.png",
		"res://Graphics/PNG/Meteors/meteorGrey_tiny1.png",
		"res://Graphics/PNG/Meteors/meteorGrey_tiny2.png"
	]
	
	for i in range(5):
		var rock = Sprite2D.new()
		var tex_path = textures[i % textures.size()]
		var tex = load(tex_path)
		if tex:
			rock.texture = tex
		rock.scale = Vector2(0.8, 0.8)
		rock.set_meta("orbit_radius", randf_range(52.0, 78.0))
		rock.set_meta("orbit_angle", i * (TAU / 5.0) + randf_range(-0.3, 0.3))
		rock.set_meta("orbit_speed", randf_range(1.6, 2.8) * (1.0 if i % 2 == 0 else -1.0))
		rock.set_meta("spin_speed", randf_range(-4.0, 4.0))
		debris_container.add_child(rock)
		orbiting_rocks.append(rock)

func _process(delta: float):
	if is_triggered:
		return
		
	rotation_time += delta
	position.y += drift_speed * delta
	
	# Spin inner and outer disks in counter directions
	if core_sprite:
		core_sprite.rotation += 1.8 * delta
		var pulse = (sin(rotation_time * 4.0) + 1.0) * 0.5
		core_sprite.scale = Vector2.ONE * (0.85 + pulse * 0.15)
	if ring_sprite:
		ring_sprite.rotation -= 1.2 * delta
		
	# Update orbiting debris rocks for Sector 1
	for rock in orbiting_rocks:
		if is_instance_valid(rock):
			var ang = rock.get_meta("orbit_angle", 0.0) + rock.get_meta("orbit_speed", 1.0) * delta
			rock.set_meta("orbit_angle", ang)
			var rad = rock.get_meta("orbit_radius", 60.0)
			rock.position = Vector2(cos(ang) * rad, sin(ang) * rad * 0.7) # tilted elliptical orbit
			rock.rotation += rock.get_meta("spin_speed", 1.0) * delta
			
	queue_redraw()
	
	# Despawn when safely past the bottom screen edge
	if position.y > 780:
		queue_free()

func _draw():
	# Procedural geometric silhouettes for the 4 distinct wormhole designs
	match destination_sector:
		"debris":
			_draw_debris_vortex()
		"cygnus":
			_draw_spiral_nebula()
		"corona":
			_draw_solar_corona()
		"ghost":
			_draw_cyber_tesseract() # Re-used tesseract visual for Ghost
		"chaos":
			_draw_cyber_tesseract() # Re-used tesseract visual for Chaos

func _draw_debris_vortex():
	# Gravitational accretion disk rings with violet glow
	var violet = Color(0.65, 0.4, 1.0, 0.4 + sin(rotation_time * 3.0) * 0.15)
	var violet_faint = Color(0.5, 0.3, 0.9, 0.2)
	draw_arc(Vector2.ZERO, 45.0, 0, TAU, 32, violet, 2.5)
	draw_arc(Vector2.ZERO, 65.0, 0, TAU, 32, violet_faint, 1.5)
	draw_arc(Vector2.ZERO, 78.0, 0, TAU, 32, Color(0.4, 0.2, 0.8, 0.1), 1.0)

func _draw_spiral_nebula():
	# Electric aqua double-armed rotating spiral nebula wisps
	var aqua = Color(0.2, 0.9, 1.0, 0.65)
	var aqua_dim = Color(0.1, 0.7, 0.9, 0.35)
	for arm in range(2):
		var base_angle = rotation_time * 2.2 + arm * PI
		var prev_point = Vector2.ZERO
		for step in range(1, 16):
			var r = step * 4.6
			var theta = base_angle + step * 0.28
			var p = Vector2(cos(theta) * r, sin(theta) * r)
			if step > 1:
				var alpha = clampf(1.0 - (float(step) / 16.0), 0.1, 0.8)
				draw_line(prev_point, p, Color(aqua.r, aqua.g, aqua.b, alpha), 3.0 - (float(step) * 0.12))
			prev_point = p
	draw_arc(Vector2.ZERO, 50.0, 0, TAU, 36, aqua_dim, 2.0)

func _draw_solar_corona():
	# Coronal flare gate: pulsating solar prominence loops and radiating heat spikes
	var orange = Color(1.0, 0.55, 0.1, 0.8)
	var gold = Color(1.0, 0.8, 0.2, 0.5)
	var spike_count = 12
	for i in range(spike_count):
		var ang = (float(i) / spike_count) * TAU + rotation_time * 1.5
		var spike_len = 54.0 + sin(rotation_time * 6.0 + i * 1.5) * 12.0
		var p_start = Vector2(cos(ang) * 38.0, sin(ang) * 38.0)
		var p_end = Vector2(cos(ang) * spike_len, sin(ang) * spike_len)
		draw_line(p_start, p_end, orange, 2.5)
	draw_arc(Vector2.ZERO, 42.0, 0, TAU, 36, gold, 3.0)
	draw_arc(Vector2.ZERO, 58.0, 0, TAU, 36, Color(1.0, 0.35, 0.05, 0.3), 1.5)

func _draw_cyber_tesseract():
	# Sovereign Cyber Void: nested counter-rotating hexagonal cybernetic lattice
	var magenta = Color(0.9, 0.2, 1.0, 0.8)
	var cyan_accent = Color(0.2, 0.9, 1.0, 0.6)
	
	# Inner rotating hexagon
	_draw_polygon_wireframe(6, 38.0, rotation_time * 2.0, magenta, 2.2)
	# Outer counter-rotating hexagon
	_draw_polygon_wireframe(6, 62.0, -rotation_time * 1.4, cyan_accent, 1.8)
	
	# Connecting hypercube dimensional vertices
	var inner_rot = rotation_time * 2.0
	var outer_rot = -rotation_time * 1.4
	for i in range(6):
		var ang_in = inner_rot + i * (TAU / 6.0)
		var ang_out = outer_rot + i * (TAU / 6.0)
		var p_in = Vector2(cos(ang_in) * 38.0, sin(ang_in) * 38.0)
		var p_out = Vector2(cos(ang_out) * 62.0, sin(ang_out) * 62.0)
		draw_line(p_in, p_out, Color(0.8, 0.4, 1.0, 0.35), 1.2)

func _draw_polygon_wireframe(points: int, radius: float, angle_offset: float, col: Color, width: float):
	var pts: Array[Vector2] = []
	for i in range(points):
		var a = angle_offset + i * (TAU / float(points))
		pts.append(Vector2(cos(a) * radius, sin(a) * radius))
	for i in range(points):
		var p1 = pts[i]
		var p2 = pts[(i + 1) % points]
		draw_line(p1, p2, col, width)

func _on_body_entered(body: Node2D):
	if is_triggered:
		return
	if body.is_in_group("player") or body.name == "Player":
		trigger_warp()

func _on_area_entered(area: Area2D):
	if is_triggered:
		return
	if area.is_in_group("player") or area.name == "Player":
		trigger_warp()

func trigger_warp():
	if is_triggered:
		return
	is_triggered = true
	set_deferred("monitoring", false)
	set_deferred("monitorable", false)
	
	wormhole_entered.emit(destination_sector)
	
	# Sound cue
	var parent = get_parent()
	if parent:
		var sfx = AudioStreamPlayer.new()
		sfx.stream = preload("res://Audio/sfx_shieldDown.ogg")
		sfx.pitch_scale = 1.45
		sfx.volume_db = 2.0
		parent.add_child(sfx)
		sfx.play()
		sfx.finished.connect(sfx.queue_free)
	
	# Visual collapse and explosion into hyperspace
	var t = create_tween()
	if t:
		t.set_parallel(true)
		t.tween_property(self, "scale", Vector2(1.8, 1.8), 0.25).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		t.tween_property(self, "modulate:a", 0.0, 0.25)
		await t.finished
	queue_free()
