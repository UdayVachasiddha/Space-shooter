extends Node2D

@onready var bg1: Sprite2D = $BG1
@onready var bg2: Sprite2D = $BG2
@onready var distant_stars: CPUParticles2D = $DistantStars
@onready var mid_stars: CPUParticles2D = $MidStars
@onready var wind_streaks: CPUParticles2D = $SpaceWindStreaks
@onready var nebula_glow: Polygon2D = $NebulaGlow
@onready var warp_flash: Polygon2D = get_node_or_null("WarpFlash")
@onready var custom_bg_container: Node2D = get_node_or_null("CustomBackgroundContainer")

var base_scroll_speed: float = 90.0
var current_speed_mult: float = 1.0
var target_speed_mult: float = 1.0
var warp_boost_mult: float = 1.0
var is_in_warp: bool = false
var parallax_offset_x: float = 0.0
var is_ghost_sector: bool = false
var illusion_bg_node: Node2D = null

var texture_height: float = 720.0
var scroll_y: float = 0.0
var time_passed: float = 0.0

var solid_white_bg: ColorRect

var ghost_parallax_y: float = 0.0

func _ready():
	z_index = -100
	scroll_y = 0.0
	
	# Create a solid white background layer behind everything else
	solid_white_bg = ColorRect.new()
	solid_white_bg.color = Color.WHITE
	solid_white_bg.set_size(Vector2(4000, 4000))
	solid_white_bg.position = Vector2(-2000, -2000)
	solid_white_bg.visible = false
	add_child(solid_white_bg)
	move_child(solid_white_bg, 0)
	
	_update_bg_positions()

func _process(delta):
	time_passed += delta
	
	# Smoothly interpolate speed multiplier based on player movement
	var move_up = Input.is_action_pressed("Up")
	var move_down = Input.is_action_pressed("Down")
	var move_left = Input.is_action_pressed("Left")
	var move_right = Input.is_action_pressed("Right")
	
	var target_offset_x: float = 0.0
	var target_offset_y: float = 0.0
	
	if move_left:
		target_offset_x = 18.0
	elif move_right:
		target_offset_x = -18.0
		
	if move_up:
		target_offset_y = 18.0
	elif move_down:
		target_offset_y = -18.0
	
	parallax_offset_x = lerpf(parallax_offset_x, target_offset_x, delta * 3.0)
	ghost_parallax_y = lerpf(ghost_parallax_y, target_offset_y, delta * 3.0)
	
	# Check if this is the ghost sector - if so, apply soothing live wallpaper effects instead of scrolling
	if is_ghost_sector:
		current_speed_mult = 0.0
		target_speed_mult = 0.0
		scroll_y = 0.0
		if distant_stars:
			distant_stars.speed_scale = 0.0
		if mid_stars:
			mid_stars.speed_scale = 0.0
		if wind_streaks:
			wind_streaks.speed_scale = 0.0
		
		_update_bg_positions()
		return
	
	if move_up:
		target_speed_mult = 1.85
	elif move_down:
		target_speed_mult = 0.6
	else:
		target_speed_mult = 1.0
		
	current_speed_mult = lerpf(current_speed_mult, target_speed_mult, delta * 4.0)
	
	# Scroll background sprites
	var effective_scroll_mult = current_speed_mult * warp_boost_mult
	var scroll_step = base_scroll_speed * effective_scroll_mult * delta
	if not is_ghost_sector:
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
		if is_ghost_sector:
			# Live wallpaper positioning with soothing motion and parallax
			var float_x = sin(time_passed * 0.3) * 12.0
			var float_y = cos(time_passed * 0.25) * 12.0
			var breath = sin(time_passed * 0.5) * 0.02
			
			if bg1.texture:
				var tex_w = float(bg1.texture.get_width())
				var tex_h = float(bg1.texture.get_height())
				var s_x = 1280.0 / tex_w if tex_w > 0.0 else 1.0
				var s_y = 720.0 / tex_h if tex_h > 0.0 else 1.0
				# Zoom in slightly (1.05) to hide edges during parallax/floating
				bg1.scale = Vector2(s_x, s_y) * (1.05 + breath)
			
			bg1.position = Vector2(640 + parallax_offset_x * 0.6 + float_x, 360 + ghost_parallax_y * 0.6 + float_y)
			bg2.position = Vector2(640, 360) # bg2 is hidden in ghost sector
		else:
			# Normal scrolling for other sectors
			bg1.position = Vector2(640 + parallax_offset_x * 0.3, scroll_y - texture_height * 0.5)
			bg2.position = Vector2(640 + parallax_offset_x * 0.3, scroll_y + texture_height * 0.5)

func transition_to_sector(sector_id: String, _duration: float = 2.2):
	if is_in_warp:
		return
	is_in_warp = true
	
	var data = SectorData.get_sector(sector_id)
	var new_bg_tex = load(data.get("bg_tex", "res://Graphics/Backgrounds/darkPurple.png"))
	var custom_bg_scene_path = data.get("bg_scene", "")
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
		# State Definitions
		var is_ghost = (sector_id == "ghost")
		var is_horizon = (sector_id == "illusion_horizon")
		var is_illusion = (sector_id in ["illusion_depth", "illusion_horizon"])
		
		is_ghost_sector = is_ghost
		
		if custom_bg_scene_path != "" and ResourceLoader.exists(custom_bg_scene_path):
			_load_custom_background(custom_bg_scene_path)
		else:
			_apply_bg_texture(new_bg_tex)
			
		# Illusion layer handling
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
		
		# Visibility Handling
		var show_particles = not is_ghost and not is_illusion and custom_bg_scene_path == ""
		
		if distant_stars:
			distant_stars.modulate = target_star_color
			distant_stars.visible = show_particles
		if mid_stars:
			mid_stars.modulate = target_star_color
			mid_stars.visible = show_particles
		if wind_streaks:
			wind_streaks.modulate = target_wind_color
			wind_streaks.visible = show_particles
		
		# Handle scanlines for ghost sector
		if is_ghost:
			_disable_scanlines_for_ghost()
		else:
			_enable_scanlines_for_normal()
	)
	
	if nebula_glow:
		nebula_glow.visible = (sector_id != "ghost") and custom_bg_scene_path == ""
		t.parallel().tween_property(nebula_glow, "color", target_nebula_color, 0.6)
	if warp_flash:
		t.parallel().tween_property(warp_flash, "color", Color(1.0, 1.0, 1.0, 0.0), 0.65)
		
	# Phase 3: Deceleration out of hyperspace (0.6s)
	t.tween_property(self, "warp_boost_mult", 1.0, 0.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.tween_callback(func():
		is_in_warp = false
	)

func _apply_bg_texture(new_bg_tex: Texture2D):
	if not new_bg_tex:
		return
	var tex_w = float(new_bg_tex.get_width())
	var tex_h = float(new_bg_tex.get_height())
	var s_x = 1280.0 / tex_w if tex_w > 0.0 else 1.0
	var s_y = 720.0 / tex_h if tex_h > 0.0 else 1.0
	if bg1:
		bg1.texture = new_bg_tex
		bg1.scale = Vector2(s_x, s_y)
		bg1.visible = true
		# Keep image fully opaque but show white backdrop
		if is_ghost_sector:
			bg1.modulate = Color.WHITE
			if solid_white_bg:
				solid_white_bg.visible = true
		else:
			if solid_white_bg:
				solid_white_bg.visible = false
	if bg2:
		bg2.texture = new_bg_tex
		bg2.scale = Vector2(s_x, s_y)
		bg2.visible = not is_ghost_sector
		if is_ghost_sector: bg2.modulate = Color.WHITE
	texture_height = 720.0
	
	if custom_bg_container:
		custom_bg_container.visible = false

func _load_custom_background(scene_path: String):
	if not ResourceLoader.exists(scene_path):
		return
	
	if bg1: bg1.visible = false
	if bg2: bg2.visible = false
	if nebula_glow: nebula_glow.visible = false
	if distant_stars: distant_stars.visible = false
	if mid_stars: mid_stars.visible = false
	if wind_streaks: wind_streaks.visible = false
	
	if not custom_bg_container:
		custom_bg_container = Node2D.new()
		custom_bg_container.name = "CustomBackgroundContainer"
		add_child(custom_bg_container)
	
	for child in custom_bg_container.get_children():
		child.queue_free()
	
	var custom_scene = load(scene_path)
	if custom_scene:
		var custom_bg = custom_scene.instantiate()
		custom_bg_container.add_child(custom_bg)
		custom_bg_container.visible = true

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
	var custom_bg_scene_path = data.get("bg_scene", "")
	
	var is_ghost = (sector_id == "ghost")
	var is_horizon = (sector_id == "illusion_horizon")
	var is_illusion = (sector_id in ["illusion_depth", "illusion_horizon"])
	
	is_ghost_sector = is_ghost
	
	if custom_bg_scene_path != "" and ResourceLoader.exists(custom_bg_scene_path):
		_load_custom_background(custom_bg_scene_path)
	else:
		_apply_bg_texture(new_bg_tex)
	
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
	
	if is_ghost:
		if nebula_glow: nebula_glow.visible = false
		if distant_stars: distant_stars.visible = false
		if mid_stars: mid_stars.visible = false
		if wind_streaks: wind_streaks.visible = false
		if custom_bg_container: custom_bg_container.visible = false
		_disable_scanlines_for_ghost()
	else:
		var show_particles = not is_illusion and custom_bg_scene_path == ""
		
		if nebula_glow:
			nebula_glow.color = data.get("nebula_color", Color(0.25, 0.1, 0.4, 0.2))
			nebula_glow.visible = not is_illusion
		if distant_stars:
			distant_stars.modulate = data.get("star_color", Color.WHITE)
			distant_stars.visible = show_particles
		if mid_stars:
			mid_stars.modulate = data.get("star_color", Color.WHITE)
			mid_stars.visible = show_particles
		if wind_streaks:
			wind_streaks.modulate = data.get("wind_color", Color.CYAN)
			wind_streaks.visible = show_particles
			
		_enable_scanlines_for_normal()

func set_story_uniform_dark_blue():
	is_ghost_sector = false
	var blue_tex = load("res://Graphics/Backgrounds/blue.png")
	_apply_bg_texture(blue_tex)
	
	if nebula_glow:
		nebula_glow.color = Color(0.05, 0.1, 0.25, 0.3)
		nebula_glow.visible = true
	if distant_stars:
		distant_stars.modulate = Color(0.6, 0.8, 1.0, 0.9)
		distant_stars.visible = true
	if mid_stars:
		mid_stars.modulate = Color(0.8, 0.9, 1.0, 0.9)
		mid_stars.visible = true
	if wind_streaks:
		wind_streaks.modulate = Color(0.4, 0.7, 1.0, 0.3)
		wind_streaks.visible = true
		
	_enable_scanlines_for_normal()

func _disable_scanlines_for_ghost():
	var parent_node = get_parent()
	if parent_node and parent_node.has_node("PostProcessingOverlay"):
		var post_proc = parent_node.get_node("PostProcessingOverlay")
		if post_proc:
			if post_proc.has_method("disable_scanlines"): post_proc.disable_scanlines()
			if post_proc.has_method("disable_vignette"): post_proc.disable_vignette()
	
	if parent_node and parent_node.has_node("WorldEnvironment"):
		var world_env = parent_node.get_node("WorldEnvironment")
		if world_env and world_env.environment:
			var env = world_env.environment.duplicate()
			env.glow_enabled = false
			world_env.environment = env

func _enable_scanlines_for_normal():
	var parent_node = get_parent()
	if parent_node and parent_node.has_node("PostProcessingOverlay"):
		var post_proc = parent_node.get_node("PostProcessingOverlay")
		if post_proc:
			if post_proc.has_method("enable_scanlines"): post_proc.enable_scanlines()
			if post_proc.has_method("enable_vignette"): post_proc.enable_vignette()
	
	if parent_node and parent_node.has_node("WorldEnvironment"):
		var world_env = parent_node.get_node("WorldEnvironment")
		if world_env and world_env.environment:
			var env = world_env.environment.duplicate()
			env.glow_enabled = true
			env.glow_intensity = 0.85
			env.glow_bloom = 0.2
			world_env.environment = env
