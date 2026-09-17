extends SceneTree

func _init():
	print("Generating 3 mode preview thumbnail PNGs in engine...")
	_generate_endless_preview()
	_generate_story_preview()
	_generate_multiplayer_preview()
	print("✓ All 3 preview PNGs successfully generated and saved to Graphics/UI/!")
	quit(0)

func _generate_endless_preview():
	var vp = SubViewport.new()
	vp.size = Vector2i(320, 180)
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	
	# Background (deep purple space matching Image 3)
	var bg = ColorRect.new()
	bg.size = Vector2(320, 180)
	bg.color = Color(0.12, 0.08, 0.18, 1.0)
	vp.add_child(bg)
	
	# Stars
	for i in range(40):
		var star = ColorRect.new()
		star.size = Vector2(randf_range(1.0, 2.5), randf_range(1.0, 2.5))
		star.position = Vector2(randf_range(5, 315), randf_range(5, 175))
		star.color = Color(0.85, 0.9, 1.0, randf_range(0.4, 0.9))
		vp.add_child(star)
		
	# Meteors
	var meteor_tex = load("res://Graphics/PNG/Meteors/meteorBrown_med1.png")
	var m_pos = [Vector2(80, 50), Vector2(100, 120), Vector2(230, 40), Vector2(250, 130)]
	var m_scales = [Vector2(0.7, 0.7), Vector2(0.55, 0.55), Vector2(0.65, 0.65), Vector2(0.5, 0.5)]
	for i in range(m_pos.size()):
		var spr = Sprite2D.new()
		spr.texture = meteor_tex
		spr.position = m_pos[i]
		spr.scale = m_scales[i]
		spr.rotation = randf_range(0, TAU)
		vp.add_child(spr)
		
	# Laser bolts
	var laser_tex = load("res://Graphics/PNG/Lasers/laserRed01.png")
	var l1 = Sprite2D.new()
	l1.texture = laser_tex
	l1.position = Vector2(150, 60)
	l1.scale = Vector2(0.7, 0.7)
	vp.add_child(l1)
	
	var l2 = Sprite2D.new()
	l2.texture = laser_tex
	l2.position = Vector2(170, 60)
	l2.scale = Vector2(0.7, 0.7)
	vp.add_child(l2)
	
	# Player Ship in center (matching Image 3 drawing!)
	var ship_tex = load("res://Graphics/PNG/playerShip1_orange.png")
	var ship = Sprite2D.new()
	ship.texture = ship_tex
	ship.position = Vector2(160, 115)
	ship.scale = Vector2(0.6, 0.6)
	vp.add_child(ship)
	
	# Render frame
	RenderingServer.frame_post_draw.connect(func(): pass)
	# Force render
	var img = vp.get_texture().get_image()
	img.save_png("res://Graphics/UI/preview_endless_mode.png")
	vp.queue_free()

func _generate_story_preview():
	var vp = SubViewport.new()
	vp.size = Vector2i(320, 180)
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	
	# Background (deep navy cosmos with cold violet singularity)
	var bg = ColorRect.new()
	bg.size = Vector2(320, 180)
	bg.color = Color(0.04, 0.05, 0.12, 1.0)
	vp.add_child(bg)
	
	# Cosmic dust / nebula patch
	var dust = ColorRect.new()
	dust.size = Vector2(180, 120)
	dust.position = Vector2(70, 30)
	dust.color = Color(0.18, 0.12, 0.35, 0.45)
	vp.add_child(dust)
	
	for i in range(45):
		var star = ColorRect.new()
		star.size = Vector2(randf_range(1.0, 2.0), randf_range(1.0, 2.0))
		star.position = Vector2(randf_range(5, 315), randf_range(5, 175))
		star.color = Color(0.75, 0.85, 1.0, randf_range(0.3, 0.85))
		vp.add_child(star)
		
	# Stargate / Wormhole ring
	var wormhole_bg = ColorRect.new()
	wormhole_bg.size = Vector2(70, 70)
	wormhole_bg.position = Vector2(125, 25)
	wormhole_bg.color = Color(0.3, 0.75, 1.0, 0.3)
	vp.add_child(wormhole_bg)
	
	# Story Ship
	var ship_tex = load("res://Graphics/PNG/playerShip1_blue.png")
	var ship = Sprite2D.new()
	ship.texture = ship_tex
	ship.position = Vector2(160, 115)
	ship.scale = Vector2(0.6, 0.6)
	vp.add_child(ship)
	
	# Enemy scout in distance
	var enemy_tex = load("res://Graphics/PNG/Enemies/enemyBlack1.png")
	if ResourceLoader.exists("res://Graphics/PNG/Enemies/enemyBlack1.png"):
		var enemy = Sprite2D.new()
		enemy.texture = load("res://Graphics/PNG/Enemies/enemyBlack1.png")
		enemy.position = Vector2(160, 50)
		enemy.scale = Vector2(0.4, 0.4)
		enemy.rotation = PI
		vp.add_child(enemy)
		
	var img = vp.get_texture().get_image()
	img.save_png("res://Graphics/UI/preview_story_mode.png")
	vp.queue_free()

func _generate_multiplayer_preview():
	var vp = SubViewport.new()
	vp.size = Vector2i(320, 180)
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	
	# Tactical dark grid background
	var bg = ColorRect.new()
	bg.size = Vector2(320, 180)
	bg.color = Color(0.03, 0.06, 0.12, 1.0)
	vp.add_child(bg)
	
	# Subtle grid lines
	for x in range(40, 320, 40):
		var line = ColorRect.new()
		line.size = Vector2(1, 180)
		line.position = Vector2(x, 0)
		line.color = Color(0.12, 0.22, 0.36, 0.3)
		vp.add_child(line)
	for y in range(30, 180, 30):
		var line = ColorRect.new()
		line.size = Vector2(320, 1)
		line.position = Vector2(0, y)
		line.color = Color(0.12, 0.22, 0.36, 0.3)
		vp.add_child(line)
		
	# Central Ceasefire Zone / Quantum Flag Radius
	var radius_zone = ColorRect.new()
	radius_zone.size = Vector2(80, 80)
	radius_zone.position = Vector2(120, 50)
	radius_zone.color = Color(0.2, 0.5, 0.8, 0.25)
	vp.add_child(radius_zone)
	
	# Quantum Flag in Center
	var flag_tex = load("res://Graphics/UI/quantum_flag.svg")
	var flag = Sprite2D.new()
	flag.texture = flag_tex
	flag.position = Vector2(160, 90)
	flag.scale = Vector2(0.8, 0.8)
	vp.add_child(flag)
	
	# Red Wing Fighter (Top Left)
	var red_tex = load("res://Graphics/PNG/playerShip1_red.png")
	var red_ship = Sprite2D.new()
	red_ship.texture = red_tex
	red_ship.position = Vector2(80, 60)
	red_ship.scale = Vector2(0.5, 0.5)
	red_ship.rotation = 0.6
	vp.add_child(red_ship)
	
	# Blue Wing Fighter (Bottom Right)
	var blue_tex = load("res://Graphics/PNG/playerShip1_blue.png")
	var blue_ship = Sprite2D.new()
	blue_ship.texture = blue_tex
	blue_ship.position = Vector2(240, 120)
	blue_ship.scale = Vector2(0.5, 0.5)
	blue_ship.rotation = -2.5
	vp.add_child(blue_ship)
	
	var img = vp.get_texture().get_image()
	img.save_png("res://Graphics/UI/preview_multiplayer_mode.png")
	vp.queue_free()
