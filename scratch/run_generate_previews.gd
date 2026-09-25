extends Node

func _ready():
	print("Creating viewports for mode previews...")
	var endless_vp = _create_endless_vp()
	var story_vp = _create_story_vp()
	var mp_vp = _create_mp_vp()
	
	add_child(endless_vp)
	add_child(story_vp)
	add_child(mp_vp)
	
	await get_tree().process_frame
	await get_tree().process_frame
	
	var img_endless = endless_vp.get_texture().get_image()
	img_endless.save_png("res://Graphics/UI/preview_endless_mode.png")
	print("Saved preview_endless_mode.png")
	
	var img_story = story_vp.get_texture().get_image()
	img_story.save_png("res://Graphics/UI/preview_story_mode.png")
	print("Saved preview_story_mode.png")
	
	var img_mp = mp_vp.get_texture().get_image()
	img_mp.save_png("res://Graphics/UI/preview_multiplayer_mode.png")
	print("Saved preview_multiplayer_mode.png")
	
	print("All 3 preview images created successfully!")
	get_tree().quit(0)

func _create_endless_vp() -> SubViewport:
	var vp = SubViewport.new()
	vp.size = Vector2i(320, 180)
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	
	var bg = ColorRect.new()
	bg.size = Vector2(320, 180)
	bg.color = Color(0.14, 0.09, 0.22)
	vp.add_child(bg)
	
	# Stars
	for i in range(35):
		var star = ColorRect.new()
		star.size = Vector2(2, 2)
		star.position = Vector2(randf_range(5, 315), randf_range(5, 175))
		star.color = Color(0.9, 0.95, 1.0, randf_range(0.5, 1.0))
		vp.add_child(star)
		
	# Meteors
	var meteor_tex = load("res://Graphics/PNG/Meteors/meteorBrown_med1.png")
	var m1 = Sprite2D.new()
	m1.texture = meteor_tex
	m1.position = Vector2(90, 70)
	m1.scale = Vector2(0.8, 0.8)
	vp.add_child(m1)
	
	var m2 = Sprite2D.new()
	m2.texture = meteor_tex
	m2.position = Vector2(100, 125)
	m2.scale = Vector2(0.65, 0.65)
	vp.add_child(m2)
	
	var m3 = Sprite2D.new()
	m3.texture = meteor_tex
	m3.position = Vector2(235, 55)
	m3.scale = Vector2(0.75, 0.75)
	vp.add_child(m3)
	
	# Laser bolts
	var laser_tex = load("res://Graphics/PNG/Lasers/laserRed01.png")
	var l1 = Sprite2D.new()
	l1.texture = laser_tex
	l1.position = Vector2(150, 75)
	l1.scale = Vector2(0.65, 0.65)
	vp.add_child(l1)
	var l2 = Sprite2D.new()
	l2.texture = laser_tex
	l2.position = Vector2(170, 75)
	l2.scale = Vector2(0.65, 0.65)
	vp.add_child(l2)
	
	# Ship matching Image 3 drawing
	var ship = Sprite2D.new()
	ship.texture = load("res://Graphics/PNG/playerShip1_orange.png")
	ship.position = Vector2(160, 120)
	ship.scale = Vector2(0.55, 0.55)
	vp.add_child(ship)
	
	return vp

func _create_story_vp() -> SubViewport:
	var vp = SubViewport.new()
	vp.size = Vector2i(320, 180)
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	
	var bg = ColorRect.new()
	bg.size = Vector2(320, 180)
	bg.color = Color(0.04, 0.06, 0.14)
	vp.add_child(bg)
	
	var nebula = ColorRect.new()
	nebula.size = Vector2(180, 100)
	nebula.position = Vector2(70, 40)
	nebula.color = Color(0.2, 0.15, 0.45, 0.5)
	vp.add_child(nebula)
	
	for i in range(40):
		var star = ColorRect.new()
		star.size = Vector2(2, 2)
		star.position = Vector2(randf_range(5, 315), randf_range(5, 175))
		star.color = Color(0.8, 0.9, 1.0, randf_range(0.4, 0.9))
		vp.add_child(star)
		
	# Blue story flagship
	var ship = Sprite2D.new()
	ship.texture = load("res://Graphics/PNG/playerShip1_blue.png")
	ship.position = Vector2(160, 115)
	ship.scale = Vector2(0.55, 0.55)
	vp.add_child(ship)
	
	# Holographic beacon target
	var beacon = ColorRect.new()
	beacon.size = Vector2(40, 40)
	beacon.position = Vector2(140, 25)
	beacon.color = Color(0.2, 0.85, 1.0, 0.4)
	vp.add_child(beacon)
	
	return vp

func _create_mp_vp() -> SubViewport:
	var vp = SubViewport.new()
	vp.size = Vector2i(320, 180)
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	
	var bg = ColorRect.new()
	bg.size = Vector2(320, 180)
	bg.color = Color(0.04, 0.08, 0.16)
	vp.add_child(bg)
	
	for x in range(40, 320, 40):
		var l = ColorRect.new()
		l.size = Vector2(1, 180)
		l.position = Vector2(x, 0)
		l.color = Color(0.15, 0.25, 0.4, 0.3)
		vp.add_child(l)
		
	# Flag zone
	var zone = ColorRect.new()
	zone.size = Vector2(70, 70)
	zone.position = Vector2(125, 55)
	zone.color = Color(0.18, 0.5, 0.85, 0.25)
	vp.add_child(zone)
	
	var flag = Sprite2D.new()
	flag.texture = load("res://Graphics/UI/quantum_flag.svg")
	flag.position = Vector2(160, 90)
	flag.scale = Vector2(0.7, 0.7)
	vp.add_child(flag)
	
	var red = Sprite2D.new()
	red.texture = load("res://Graphics/PNG/playerShip1_red.png")
	red.position = Vector2(85, 65)
	red.scale = Vector2(0.48, 0.48)
	red.rotation = 0.5
	vp.add_child(red)
	
	var blue = Sprite2D.new()
	blue.texture = load("res://Graphics/PNG/playerShip1_blue.png")
	blue.position = Vector2(235, 115)
	blue.scale = Vector2(0.48, 0.48)
	blue.rotation = -2.6
	vp.add_child(blue)
	
	return vp
