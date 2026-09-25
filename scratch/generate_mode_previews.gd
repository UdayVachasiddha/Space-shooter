extends Node

func _ready():
	print("Generating 4 mode preview images...")
	_generate_keep_the_flag()
	_generate_team_battle()
	_generate_deathmatch()
	_generate_coop_swarm()
	print("Done generating mode preview images!")
	get_tree().quit()

func _create_base_space_img() -> Image:
	var img = Image.create(320, 180, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.02, 0.04, 0.08, 1.0))
	
	# Draw grid lines
	var grid_col = Color(0.12, 0.18, 0.28, 0.4)
	for x in range(0, 320, 32):
		for y in range(180):
			img.set_pixel(x, y, grid_col)
	for y in range(0, 180, 32):
		for x in range(320):
			img.set_pixel(x, y, grid_col)
			
	# Draw random star dots
	var rng = RandomNumberGenerator.new()
	rng.seed = 12345
	for i in range(45):
		var sx = rng.randi_range(2, 317)
		var sy = rng.randi_range(2, 177)
		var b = rng.randf_range(0.4, 0.9)
		img.set_pixel(sx, sy, Color(b, b, b + 0.1, 1.0))
		
	return img

func _generate_keep_the_flag():
	var base = _create_base_space_img()
	# Existing preview_multiplayer_mode.png has the flag setup
	var existing = Image.load_from_file("res://Graphics/UI/preview_multiplayer_mode.png")
	if existing:
		existing.save_png("res://Graphics/UI/mode_keep_the_flag.png")
	else:
		base.save_png("res://Graphics/UI/mode_keep_the_flag.png")

func _generate_team_battle():
	var img = _create_base_space_img()
	# Load red and blue ships
	var red_ship = Image.load_from_file("res://Graphics/PNG/playerShip1_red.png")
	var blue_ship = Image.load_from_file("res://Graphics/PNG/playerShip1_blue.png")
	var laser_red = Image.load_from_file("res://Graphics/PNG/Lasers/laserRed01.png")
	var laser_blue = Image.load_from_file("res://Graphics/PNG/Lasers/laserBlue01.png")
	
	if red_ship and blue_ship:
		red_ship.resize(48, 38)
		blue_ship.resize(48, 38)
		# Red ship on left facing right
		red_ship.rotate_90(CLOCKWISE)
		# Blue ship on right facing left
		blue_ship.rotate_90(COUNTERCLOCKWISE)
		
		img.blend_rect(red_ship, Rect2i(0, 0, 38, 48), Vector2i(70, 66))
		img.blend_rect(blue_ship, Rect2i(0, 0, 38, 48), Vector2i(212, 66))
		
	if laser_red and laser_blue:
		laser_red.resize(24, 6)
		laser_blue.resize(24, 6)
		img.blend_rect(laser_red, Rect2i(0, 0, 24, 6), Vector2i(130, 80))
		img.blend_rect(laser_blue, Rect2i(0, 0, 24, 6), Vector2i(166, 94))
		
	img.save_png("res://Graphics/UI/mode_team_battle.png")

func _generate_deathmatch():
	var img = _create_base_space_img()
	var red_ship = Image.load_from_file("res://Graphics/PNG/playerShip1_red.png")
	var green_ship = Image.load_from_file("res://Graphics/PNG/playerShip1_green.png")
	var orange_ship = Image.load_from_file("res://Graphics/PNG/playerShip1_orange.png")
	
	if red_ship and green_ship and orange_ship:
		red_ship.resize(40, 32)
		green_ship.resize(40, 32)
		orange_ship.resize(40, 32)
		
		img.blend_rect(red_ship, Rect2i(0, 0, 40, 32), Vector2i(80, 100))
		img.blend_rect(green_ship, Rect2i(0, 0, 40, 32), Vector2i(200, 100))
		img.blend_rect(orange_ship, Rect2i(0, 0, 40, 32), Vector2i(140, 40))
		
	img.save_png("res://Graphics/UI/mode_deathmatch.png")

func _generate_coop_swarm():
	var img = _create_base_space_img()
	var blue_ship = Image.load_from_file("res://Graphics/PNG/playerShip1_blue.png")
	var green_ship = Image.load_from_file("res://Graphics/PNG/playerShip1_green.png")
	var meteor = Image.load_from_file("res://Graphics/PNG/Meteors/meteorBrown_med1.png")
	var meteor2 = Image.load_from_file("res://Graphics/PNG/Meteors/meteorGrey_small1.png")
	
	if blue_ship and green_ship:
		blue_ship.resize(42, 34)
		green_ship.resize(42, 34)
		img.blend_rect(blue_ship, Rect2i(0, 0, 42, 34), Vector2i(110, 110))
		img.blend_rect(green_ship, Rect2i(0, 0, 42, 34), Vector2i(168, 110))
		
	if meteor:
		meteor.resize(36, 36)
		img.blend_rect(meteor, Rect2i(0, 0, 36, 36), Vector2i(142, 30))
	if meteor2:
		meteor2.resize(24, 24)
		img.blend_rect(meteor2, Rect2i(0, 0, 24, 24), Vector2i(85, 45))
		img.blend_rect(meteor2, Rect2i(0, 0, 24, 24), Vector2i(210, 50))
		
	img.save_png("res://Graphics/UI/mode_coop_swarm.png")
