extends Node2D

@onready var bg1: Sprite2D = $BG1
@onready var bg2: Sprite2D = $BG2
@onready var distant_stars: CPUParticles2D = $DistantStars
@onready var mid_stars: CPUParticles2D = $MidStars
@onready var wind_streaks: CPUParticles2D = $SpaceWindStreaks
@onready var nebula_glow: Polygon2D = $NebulaGlow
@onready var warp_flash: Polygon2D = get_node_or_null("WarpFlash")

var base_scroll_speed: float = 90.0
var current_speed_mult: float = 1.0
var target_speed_mult: float = 1.0
var warp_boost_mult: float = 1.0
var is_in_warp: bool = false
var parallax_offset_x: float = 0.0

var texture_height: float = 720.0
var scroll_y: float = 0.0
var time_passed: float = 0.0

func _ready():
	z_index = -20
	scroll_y = 0.0
	_update_bg_positions()

func _process(delta):
	time_passed += delta
	
	# Smoothly interpolate speed multiplier based on player movement
	var move_up = Input.is_action_pressed("Up")
	var move_down = Input.is_action_pressed("Down")
	
	if move_up:
		target_speed_mult = 1.85
	elif move_down:
		target_speed_mult = 0.6
	else:
		target_speed_mult = 1.0
		
	current_speed_mult = lerpf(current_speed_mult, target_speed_mult, delta * 4.0)
	
	# Lateral parallax shift based on left/right movement
	var move_left = Input.is_action_pressed("Left")
	var move_right = Input.is_action_pressed("Right")
	var target_offset_x: float = 0.0
	if move_left:
		target_offset_x = 18.0
	elif move_right:
		target_offset_x = -18.0
		
	parallax_offset_x = lerpf(parallax_offset_x, target_offset_x, delta * 3.0)
	
	# Scroll background sprites
	var effective_scroll_mult = current_speed_mult * warp_boost_mult
	var scroll_step = base_scroll_speed * effective_scroll_mult * delta
	scroll_y = fmod(scroll_y + scroll_step, texture_height)
	_update_bg_positions()
	
	# Dynamic particle speed adaptation with warp acceleration
	if distant_stars:
		distant_stars.speed_scale = effective_scroll_mult
	if mid_stars:
		mid_stars.speed_scale = effective_scroll_mult
	if wind_streaks:
		wind_streaks.speed_scale = effective_scroll_mult * (1.6 if move_up else 1.0)
		
	# Organic nebula breathing
	if nebula_glow and not is_in_warp:
		var breath = (sin(time_passed * 0.8) + 1.0) * 0.5
		nebula_glow.modulate.a = 0.4 + breath * 0.3

func _update_bg_positions():
	if bg1 and bg2:
		bg1.position = Vector2(640 + parallax_offset_x * 0.3, scroll_y - texture_height * 0.5)
		bg2.position = Vector2(640 + parallax_offset_x * 0.3, scroll_y + texture_height * 0.5)

func transition_to_sector(sector_id: String, _duration: float = 2.2):
	if is_in_warp:
		return
	is_in_warp = true
	
	var data = SectorData.get_sector(sector_id)
	var new_bg_tex = load(data.get("bg_tex", "res://Graphics/Backgrounds/darkPurple.png"))
	var target_nebula_color: Color = data.get("nebula_color", Color(0.25, 0.1, 0.4, 0.2))
	var target_star_color: Color = data.get("star_color", Color.WHITE)
	var target_wind_color: Color = data.get("wind_color", Color.CYAN)
	
	# Hyperspace sound cue
	var sfx = AudioStreamPlayer.new()
	sfx.stream = preload("res://Audio/sfx_shieldUp.ogg")
	sfx.pitch_scale = 0.65
	sfx.volume_db = 4.0
	add_child(sfx)
	sfx.play()
	sfx.finished.connect(sfx.queue_free)
	
	var t = create_tween()
	# Phase 1: Spool up to warp velocity (0.5s)
	t.tween_property(self, "warp_boost_mult", 14.0, 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	
	# Phase 2: Hyperspace jump flash & texture crossfade (0.7s)
	if warp_flash:
		t.parallel().tween_property(warp_flash, "color", Color(1.0, 1.0, 1.0, 0.8), 0.35)
		
	t.tween_callback(func():
		if bg1 and new_bg_tex:
			bg1.texture = new_bg_tex
		if bg2 and new_bg_tex:
			bg2.texture = new_bg_tex
			
		var is_horizon = (sector_id == "illusion_horizon")
		var is_illusion = (sector_id in ["illusion_depth", "illusion_horizon"])
		_update_illusion_layer(sector_id, is_illusion)
		
		if not is_illusion:
			if is_horizon:
				var mat = ShaderMaterial.new()
				mat.shader = load("res://Scenes/horizon_perspective.gdshader")
				if bg1: bg1.material = mat
				if bg2: bg2.material = mat
			else:
				if bg1: bg1.material = null
				if bg2: bg2.material = null
			
		if distant_stars:
			distant_stars.modulate = target_star_color
			distant_stars.visible = not is_illusion
		if mid_stars:
			mid_stars.modulate = target_star_color
			mid_stars.visible = not is_illusion
		if wind_streaks:
			wind_streaks.modulate = target_wind_color
			wind_streaks.visible = not is_illusion
	)
	
	if nebula_glow:
		t.parallel().tween_property(nebula_glow, "color", target_nebula_color, 0.6)
	if warp_flash:
		t.parallel().tween_property(warp_flash, "color", Color(1.0, 1.0, 1.0, 0.0), 0.65)
		
	# Phase 3: Deceleration out of hyperspace (0.6s)
	t.tween_property(self, "warp_boost_mult", 1.0, 0.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.tween_callback(func():
		is_in_warp = false
	)

func apply_sector_visuals(sector_input: Variant):
	var sector_id = "debris"
	if typeof(sector_input) == TYPE_INT or typeof(sector_input) == TYPE_FLOAT:
		var idx = (int(sector_input) - 1) % SectorData.SECTOR_IDS.size()
		if idx < 0: idx += SectorData.SECTOR_IDS.size()
		sector_id = SectorData.SECTOR_IDS[idx]
	elif typeof(sector_input) == TYPE_STRING:
		if sector_input in SectorData.SECTORS:
			sector_id = sector_input
		elif (sector_input as String).is_valid_int():
			var idx = ((sector_input as String).to_int() - 1) % SectorData.SECTOR_IDS.size()
			if idx < 0: idx += SectorData.SECTOR_IDS.size()
			sector_id = SectorData.SECTOR_IDS[idx]
	set_sector_instant(sector_id)

var illusion_bg_node: Node2D = null

func _update_illusion_layer(sector_id: String, is_illusion: bool):
	if is_illusion:
		if not illusion_bg_node or not is_instance_valid(illusion_bg_node):
			var scn = load("res://Scenes/Endless/illusion_background.tscn")
			if scn:
				illusion_bg_node = scn.instantiate()
				add_child(illusion_bg_node)
				move_child(illusion_bg_node, 0)
		if illusion_bg_node and illusion_bg_node.has_method("setup_sector"):
			illusion_bg_node.setup_sector(sector_id)
			illusion_bg_node.visible = true
		if bg1: bg1.visible = false
		if bg2: bg2.visible = false
	else:
		if illusion_bg_node and is_instance_valid(illusion_bg_node):
			illusion_bg_node.visible = false
		if bg1: bg1.visible = true
		if bg2: bg2.visible = true

func set_sector_instant(sector_id: String):
	var data = SectorData.get_sector(sector_id)
	var new_bg_tex = load(data.get("bg_tex", "res://Graphics/Backgrounds/darkPurple.png"))
	if bg1 and new_bg_tex:
		bg1.texture = new_bg_tex
	if bg2 and new_bg_tex:
		bg2.texture = new_bg_tex
		
	var is_horizon = (sector_id == "illusion_horizon")
	var is_illusion = (sector_id in ["illusion_depth", "illusion_horizon"])
	_update_illusion_layer(sector_id, is_illusion)
	
	if not is_illusion:
		if is_horizon:
			var mat = ShaderMaterial.new()
			mat.shader = load("res://Scenes/horizon_perspective.gdshader")
			if bg1: bg1.material = mat
			if bg2: bg2.material = mat
		else:
			if bg1: bg1.material = null
			if bg2: bg2.material = null
		
	if nebula_glow:
		nebula_glow.color = data.get("nebula_color", Color(0.25, 0.1, 0.4, 0.2))
	if distant_stars:
		distant_stars.modulate = data.get("star_color", Color.WHITE)
		distant_stars.visible = not is_illusion
	if mid_stars:
		mid_stars.modulate = data.get("star_color", Color.WHITE)
		mid_stars.visible = not is_illusion
	if wind_streaks:
		wind_streaks.modulate = data.get("wind_color", Color.CYAN)
		wind_streaks.visible = not is_illusion
