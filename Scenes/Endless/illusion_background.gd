extends Node2D
class_name IllusionBackground

@onready var galaxy_rect: ColorRect = $LayerGalaxy/GalaxyRect
@onready var mid_clouds: CPUParticles2D = $LayerMidClouds/MidCloudParticles
@onready var near_stardust: CPUParticles2D = $LayerNearStardust/NearStarParticles

var base_scroll_speed: float = 35.0
var current_scroll_y: float = 0.0
var parallax_target: Vector2 = Vector2.ZERO
var current_parallax: Vector2 = Vector2.ZERO
var sector_mode: String = "illusion_depth"

func _ready():
	z_index = -25
	setup_sector(sector_mode)

func setup_sector(sector_id: String) -> void:
	sector_mode = sector_id
	if not is_inside_tree() or not galaxy_rect:
		return
		
	var mat = galaxy_rect.material as ShaderMaterial
	if not mat:
		mat = ShaderMaterial.new()
		mat.shader = load("res://Scenes/Endless/nebula_background.gdshader")
		galaxy_rect.material = mat
		
	if sector_id == "illusion_horizon":
		# Sector 08: Deep Violet & Radiant Fuchsia Horizon
		mat.set_shader_parameter("bg_color", Color(0.02, 0.01, 0.04, 1.0))
		mat.set_shader_parameter("nebula_color_a", Color(0.55, 0.12, 0.80, 1.0))
		mat.set_shader_parameter("nebula_color_b", Color(0.88, 0.28, 0.68, 1.0))
		mat.set_shader_parameter("dust_color", Color(0.04, 0.015, 0.08, 1.0))
		mat.set_shader_parameter("core_color", Color(0.98, 0.92, 1.0, 1.0))
		mat.set_shader_parameter("band_angle", 0.38) # ~22° diagonal
		mat.set_shader_parameter("band_width", 0.30)
		mat.set_shader_parameter("band_offset_y", -0.06)
		mat.set_shader_parameter("horizon_perspective", 0.45)
		if mid_clouds:
			mid_clouds.color = Color(0.85, 0.35, 1.0, 0.38)
		if near_stardust:
			near_stardust.color = Color(0.95, 0.75, 1.0, 0.75)
	else:
		# Sector 07: Electric Cyan & Deep Azure Z-Depth
		mat.set_shader_parameter("bg_color", Color(0.01, 0.02, 0.05, 1.0))
		mat.set_shader_parameter("nebula_color_a", Color(0.08, 0.52, 0.95, 1.0))
		mat.set_shader_parameter("nebula_color_b", Color(0.18, 0.85, 0.75, 1.0))
		mat.set_shader_parameter("dust_color", Color(0.015, 0.03, 0.07, 1.0))
		mat.set_shader_parameter("core_color", Color(0.88, 0.98, 1.0, 1.0))
		mat.set_shader_parameter("band_angle", 0.44)
		mat.set_shader_parameter("band_width", 0.34)
		mat.set_shader_parameter("band_offset_y", -0.08)
		mat.set_shader_parameter("horizon_perspective", 0.30)
		if mid_clouds:
			mid_clouds.color = Color(0.15, 0.75, 1.0, 0.35)
		if near_stardust:
			near_stardust.color = Color(0.65, 0.95, 1.0, 0.75)

func _process(delta: float):
	# 1. Continuous deep space cruising drift
	current_scroll_y += base_scroll_speed * delta
	if current_scroll_y > 720.0:
		current_scroll_y -= 720.0
		
	# 2. Player-driven parallax response
	var player_pos = Vector2(640, 360)
	var player_node: Node2D = null
	
	var cur_scene = get_tree().current_scene
	if cur_scene:
		if cur_scene.has_node("Player"):
			player_node = cur_scene.get_node("Player") as Node2D
		elif cur_scene.has_node("PlayersContainer"):
			var p_cont = cur_scene.get_node("PlayersContainer")
			if p_cont.get_child_count() > 0:
				player_node = p_cont.get_child(0) as Node2D
				
	if player_node and is_instance_valid(player_node):
		player_pos = player_node.global_position
	else:
		# Fallback to mouse position if available
		var m_pos = get_global_mouse_position()
		if m_pos.length() > 0.0:
			player_pos = m_pos
			
	var screen_center = Vector2(640, 360)
	var offset_from_center = player_pos - screen_center
	
	# Smooth dampening to prevent jitter
	current_parallax = current_parallax.lerp(offset_from_center, delta * 3.5)
	
	# 3. Layer Parallax Application (Distant moves slowest, Near moves fastest)
	if has_node("LayerGalaxy"):
		$LayerGalaxy.position = -current_parallax * 0.035
		
	if has_node("LayerMidClouds"):
		$LayerMidClouds.position = -current_parallax * 0.095
		
	if has_node("LayerNearStardust"):
		$LayerNearStardust.position = -current_parallax * 0.22
