extends Node2D

@onready var bg1: Sprite2D = $BG1
@onready var bg2: Sprite2D = $BG2
@onready var distant_stars: CPUParticles2D = $DistantStars
@onready var mid_stars: CPUParticles2D = $MidStars
@onready var wind_streaks: CPUParticles2D = $SpaceWindStreaks
@onready var nebula_glow: Polygon2D = $NebulaGlow

var base_scroll_speed: float = 90.0
var current_speed_mult: float = 1.0
var target_speed_mult: float = 1.0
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
	var scroll_step = base_scroll_speed * current_speed_mult * delta
	scroll_y = fmod(scroll_y + scroll_step, texture_height)
	_update_bg_positions()
	
	# Dynamic particle speed adaptation
	if distant_stars:
		distant_stars.speed_scale = current_speed_mult
	if mid_stars:
		mid_stars.speed_scale = current_speed_mult
	if wind_streaks:
		wind_streaks.speed_scale = current_speed_mult * (1.6 if move_up else 1.0)
		
	# Organic nebula breathing
	if nebula_glow:
		var breath = (sin(time_passed * 0.8) + 1.0) * 0.5
		nebula_glow.modulate.a = 0.4 + breath * 0.3

func _update_bg_positions():
	if bg1 and bg2:
		bg1.position = Vector2(640 + parallax_offset_x * 0.3, scroll_y - texture_height * 0.5)
		bg2.position = Vector2(640 + parallax_offset_x * 0.3, scroll_y + texture_height * 0.5)
