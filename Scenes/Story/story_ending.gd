extends Control

@onready var camera = $Camera2D
@onready var audio_music = $AudioMusic
@onready var audio_laser = $AudioLaser
@onready var audio_laser_alien = $AudioLaserAlien
@onready var audio_zap = $AudioZap
@onready var audio_beeps = $AudioBeeps
@onready var audio_boom = $AudioBoom
@onready var audio_shield = $AudioShield
@onready var audio_breach = $AudioBreach

# Act 1: Terminal & Neural Convergence
@onready var terminal_panel = $TerminalSnap
@onready var matrix_particles = $TerminalSnap/MatrixParticles
@onready var holo_ship = $TerminalSnap/HoloShip
@onready var terminal_label = $TerminalSnap/ConsolePanel/MarginContainer/VBoxContainer/TerminalLabel
@onready var upload_progress = $TerminalSnap/ConsolePanel/MarginContainer/VBoxContainer/UploadProgress

# Act 2: Cheyenne Silo 04
@onready var real_life_panel = $RealLifeCutscene
@onready var door_left = $RealLifeCutscene/DoorLeft
@onready var door_right = $RealLifeCutscene/DoorRight
@onready var clamp_left = $RealLifeCutscene/ClampLeft
@onready var clamp_right = $RealLifeCutscene/ClampRight
@onready var silo_missile = $RealLifeCutscene/SiloMissile
@onready var neural_core_glow = $RealLifeCutscene/SiloMissile/NeuralCoreGlow
@onready var steam_particles = $RealLifeCutscene/SteamParticles
@onready var launch_plume = $RealLifeCutscene/LaunchPlume
@onready var silo_alert = $RealLifeCutscene/SiloAlert
@onready var comms_box = $RealLifeCutscene/CommsBox

# Act 3: Low Earth Orbit Dogfight & Strike
@onready var cinematic_space = $CinematicSpace
@onready var speed_lines = $CinematicSpace/SpeedLines
@onready var debris_layer = $CinematicSpace/DebrisLayer
@onready var meteor1 = $CinematicSpace/DebrisLayer/Meteor1
@onready var meteor2 = $CinematicSpace/DebrisLayer/Meteor2
@onready var alien_beam = $CinematicSpace/AlienBeam
@onready var mothership = $CinematicSpace/Mothership
@onready var mothership_left_wing = $CinematicSpace/Mothership/LeftWing
@onready var mothership_right_wing = $CinematicSpace/Mothership/RightWing
@onready var mothership_laser_glow = $CinematicSpace/Mothership/SuperLaserGlow
@onready var mothership_core = $CinematicSpace/Mothership/ThermalCore
@onready var mothership_shield = $CinematicSpace/Mothership/ShieldDome
@onready var shockwave_canvas = $CinematicSpace/ShockwaveCanvas
@onready var hypersonic_missile = $CinematicSpace/HypersonicMissile
@onready var engine_flame = $CinematicSpace/HypersonicMissile/EngineFlame
@onready var missile_shield = $CinematicSpace/HypersonicMissile/ShieldBubble
@onready var debris_particles = $CinematicSpace/DebrisParticles
@onready var golden_stardust = $CinematicSpace/GoldenStardust
@onready var comms_banner = $CinematicSpace/CommsBanner
@onready var comms_text = $CinematicSpace/CommsBanner/CommsText
@onready var memory_flash = $MemoryFlash

# Act 4 & 5: Epilogue & Memorial
@onready var explosion_flash = $ExplosionFlash
@onready var epilogue_panel = $EpilogueCutscene
@onready var shooting_stars = $EpilogueCutscene/ShootingStars
@onready var epilogue_comms = $EpilogueCutscene/EpilogueCommsBox
@onready var memorial_panel = $MemorialCredits

var menu_scene: PackedScene = preload("res://Scenes/main_menu.tscn")
var level_scene: PackedScene = preload("res://Scenes/level.tscn")

# Camera trauma & screenshake
var trauma: float = 0.0
var max_shake_offset: float = 28.0

# Shockwave rendering
var shockwave_active: bool = false
var shockwave_center: Vector2 = Vector2(640, 140)
var shockwave_r1: float = 0.0
var shockwave_a1: float = 1.0
var shockwave_r2: float = 0.0
var shockwave_a2: float = 1.0

var pulse_time: float = 0.0

func _ready():
	Engine.time_scale = 1.0
	var global = get_node_or_null("/root/Global")
	if global:
		global.save_story_progress(5, true)
	
	terminal_panel.show()
	real_life_panel.hide()
	cinematic_space.hide()
	memory_flash.hide()
	explosion_flash.modulate.a = 0.0
	if epilogue_panel:
		epilogue_panel.hide()
	memorial_panel.hide()
	
	if shockwave_canvas:
		shockwave_canvas.draw.connect(_on_shockwave_draw)
		
	_play_act_1_terminal_snap()

func _process(delta):
	pulse_time += delta
	
	# Camera trauma decay
	if trauma > 0.0:
		trauma = clampf(trauma - delta * 1.4, 0.0, 1.0)
		var shake_amount = trauma * trauma
		camera.offset = Vector2(
			randf_range(-max_shake_offset, max_shake_offset) * shake_amount,
			randf_range(-max_shake_offset, max_shake_offset) * shake_amount
		)
	else:
		camera.offset = Vector2.ZERO
		
	# Subtle holographic ship breathing in Act 1
	if terminal_panel.visible and holo_ship:
		var breath = (sin(pulse_time * 5.0) + 1.0) * 0.5
		holo_ship.modulate.a = 0.2 + breath * 0.25
		
	# Subtle neural core pulsing in Silo missile
	if real_life_panel.visible and neural_core_glow:
		var core_pulse = (sin(pulse_time * 6.0) + 1.0) * 0.5
		neural_core_glow.modulate = Color(0.2, 0.9, 1.0, 0.5 + core_pulse * 0.5)
		
	if shockwave_active and shockwave_canvas:
		shockwave_canvas.queue_redraw()

func add_trauma(amount: float):
	trauma = clampf(trauma + amount, 0.0, 1.0)

# ==============================================================================
# ACT 1: NEURAL CONVERGENCE & ASCENSION
# ==============================================================================
func _play_act_1_terminal_snap():
	if audio_music:
		audio_music.volume_db = -20.0
		audio_music.play()
		var music_fade = create_tween()
		music_fade.tween_property(audio_music, "volume_db", -10.0, 4.0)
		
	terminal_label.text = ""
	upload_progress.value = 0.0
	
	var real_name = OS.get_environment("USERNAME")
	if real_name.is_empty():
		real_name = OS.get_environment("USER")
	if real_name.is_empty():
		real_name = "OPERATOR"
	var op_tag = real_name.to_upper()
	
	var lines = [
		"=====================================================",
		"[MODEL TRAINING COMPLETE: CONVERGENCE AT 99.9997%]",
		"[LEVIATHAN DEFENSIVE FREQUENCY: ANALYZED & COUNTERED]",
		"[EXTERNAL OPERATOR LINK CONFIRMED: USER // " + op_tag + "]",
		"[EXPORTING NEURAL WEIGHTS TO SILO 04 QUANTUM CORE...]",
		"[CONSCIOUSNESS MIGRATION TO MISSILE GUIDANCE: 100%]",
		"[DELETING LOCAL SIMULATION CACHE...]",
		"====================================================="
	]
	
	var cur_text = ""
	for i in range(lines.size()):
		var line = lines[i]
		if audio_beeps:
			audio_beeps.pitch_scale = randf_range(1.0, 1.35)
			audio_beeps.play()
		cur_text += line + "\n"
		terminal_label.text = cur_text
		
		# Smoothly increment progress bar
		var target_val = float(i + 1) / float(lines.size()) * 100.0
		var p_tween = create_tween()
		p_tween.tween_property(upload_progress, "value", target_val, 0.32)
		
		await get_tree().create_timer(0.38).timeout
		
	# Final upload confirmation flash
	add_trauma(0.4)
	if audio_zap:
		audio_zap.pitch_scale = 1.3
		audio_zap.play()
		
	var ship_pop = create_tween().set_parallel(true)
	ship_pop.tween_property(holo_ship, "scale", Vector2(2.8, 2.8), 0.45).set_trans(Tween.TRANS_BACK)
	ship_pop.tween_property(holo_ship, "modulate:a", 1.0, 0.2)
	ship_pop.chain().tween_property(holo_ship, "modulate:a", 0.0, 0.25)
	
	await get_tree().create_timer(0.7).timeout
	var fade = create_tween()
	fade.tween_property(terminal_panel, "modulate:a", 0.0, 0.45)
	await fade.finished
	terminal_panel.hide()
	
	_play_act_2_real_world()

# ==============================================================================
# ACT 2: REAL EARTH — CHEYENNE SILO 04 LAUNCH RAIL
# ==============================================================================
func _play_act_2_real_world():
	real_life_panel.show()
	real_life_panel.modulate.a = 0.0
	steam_particles.emitting = true
	
	# Open subterranean silo blast doors to reveal dark stormy sky
	door_left.position.x = -220.0
	door_right.position.x = 0.0
	var door_open = create_tween().set_parallel(true)
	door_open.tween_property(door_left, "position:x", -440.0, 3.0).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	door_open.tween_property(door_right, "position:x", 220.0, 3.0).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	
	# Pulsing red launch alarm ambient light
	var alert_tween = create_tween().set_loops()
	alert_tween.tween_property(silo_alert, "color:a", 0.18, 0.65).set_trans(Tween.TRANS_SINE)
	alert_tween.tween_property(silo_alert, "color:a", 0.04, 0.65).set_trans(Tween.TRANS_SINE)
	
	var fade_in = create_tween()
	fade_in.tween_property(real_life_panel, "modulate:a", 1.0, 0.6)
	
	comms_box.start_dialogue([
		{"speaker": "REYES", "emotion": "HEARTBROKEN", "text": "Cole... you did it. You beat the simulation. I'm sorry... I'm so sorry we couldn't tell you sooner."},
		{"speaker": "COLE", "emotion": "PANICKED", "text": "Sarah? What simulation?! Where did the alien ships go? Wait... why are you crying?!"},
		{"speaker": "REYES", "emotion": "HEARTBROKEN", "text": "Captain Cole Vance died six months ago during the battle over London. Your fighter jet was blown up defending the city. We couldn't save your body..."},
		{"speaker": "COLE", "emotion": "SHOCKED", "shake": true, "text": "No... no, that's impossible! I'm right here! I remember tucking [color=#00e5ff]Maya[/color] into bed! I remember her hugging me before I walked out to my jet! How can I be dead?!"},
		{"speaker": "REYES", "emotion": "GRIEF", "text": "Those were his real memories, Cole. Before you died, we copied your brain's memories and reflexes into our supercomputer. You are an AI copy of Cole... [color=#00e5ff]Model Echo-Zero[/color]."},
		{"speaker": "COLE", "emotion": "HEARTBROKEN", "text": "Why, Sarah?! Why turn a dead man into computer code?! Why make me suffer like this?!"},
		{"speaker": "REYES", "emotion": "DESPERATE", "text": "Because the alien Mothership is about to fire a world-destroying laser! Earth's only weapon is an unmanned missile flying at twenty times the speed of sound—[color=#ffd700]Mach 20[/color]! A human pilot would pass out instantly from the crushing G-forces. But regular robot autopilots freeze up in the chaos of falling meteors. We needed a pilot's human bravery and gut instinct running at computer speed!"},
		{"speaker": "COLE", "emotion": "HEARTBROKEN", "text": "Then why ME?! Out of all the ace pilots on Earth, why bring back my ghost?!"},
		{"speaker": "REYES", "emotion": "GRIEF", "text": "We tried twelve other top fighter pilots, Cole. Every single one went crazy and shut down after dying twenty times in the simulator. You were the ONLY pilot whose mind refused to break—even after two thousand deaths! Because you weren't flying for medals or glory... you were fighting to get home to your little girl [color=#00e5ff]Maya[/color]."},
		{"speaker": "COLE", "emotion": "GRIEF", "text": "...Two thousand deaths. Dying over and over again... just to realize Maya is sitting in that bunker waiting for a dad who is already gone."},
		{"speaker": "REYES", "emotion": "TENDER", "text": "The real Cole gave his life saving millions. But his love inside you is the only thing keeping Maya alive right now. Your mind is being uploaded directly into the real missile in Silo 04. You will steer the weapon that saves humanity. Please, Cole... Maya needs her guardian angel."},
		{"speaker": "COLE", "emotion": "HEARTBROKEN", "text": "Her guardian angel... God, Sarah, it hurts. Knowing I'll never get to hug her again... it hurts worse than dying."},
		{"speaker": "REYES", "emotion": "TENDER", "text": "Upload verified! The hypersonic missile guidance computer has synchronized with your memories, Cole. Can you hear me?"},
		{"speaker": "COLE", "emotion": "RESOLUTE", "text": "I can hear you loud and clear, Sarah. The freezing mountain wind against the missile hull... no simulation lag. It's real. Let's finish the flight that saves our little girl."},
		{"speaker": "MAYA", "emotion": "TENDER", "text": "Dad? Are you up there in the sky? Dr. Sarah said you were flying a starship to protect us."},
		{"speaker": "COLE", "emotion": "HEARTBROKEN", "text": "Maya... my sweet girl. Daddy's right here on the launch rail. I can see the mountain right above your shelter."},
		{"speaker": "MAYA", "emotion": "TENDER", "text": "I'm holding your silver wings, Daddy. Everyone down here is praying. Will you come home when the fireworks stop?"},
		{"speaker": "COLE", "emotion": "TENDER", "text": "I'll always be with you, Maya. Every single time you look up at the stars at night... that's me, watching over you. Promise me you'll grow up brave and happy."},
		{"speaker": "MAYA", "emotion": "TENDER", "text": "I promise, Daddy. I love you to the moon and back."},
		{"speaker": "COLE", "emotion": "RESOLUTE", "text": "I love you to the stars, baby girl. Dr. Reyes... release the rail clamps. Arm the kinetic core."},
		{"speaker": "REYES", "emotion": "RESOLUTE", "text": "Rail locks disengaged! Mach-20 hypersonic ignition in 3... 2... 1... Godspeed, Captain Vance. Save our world!"}
	])
	
	comms_box.dialogue_finished.connect(func():
		_execute_launch_sequence()
	, CONNECT_ONE_SHOT)

func _execute_launch_sequence():
	# 1. Hydraulic clamps swing open
	if audio_breach:
		audio_breach.pitch_scale = 1.4
		audio_breach.play()
	add_trauma(0.5)
	
	var clamp_tween = create_tween().set_parallel(true)
	clamp_tween.tween_property(clamp_left, "position:x", -260.0, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	clamp_tween.tween_property(clamp_right, "position:x", 260.0, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	await clamp_tween.finished
	
	# 2. Solid rocket scramjet ignition!
	if audio_boom:
		audio_boom.pitch_scale = 0.65
		audio_boom.play()
	if audio_zap:
		audio_zap.pitch_scale = 0.8
		audio_zap.play()
	add_trauma(1.0)
	
	launch_plume.emitting = true
	
	# Blinding orange ignition flare
	var launch_flash = create_tween()
	launch_flash.tween_property(explosion_flash, "modulate", Color(1.0, 0.75, 0.4, 0.85), 0.1)
	launch_flash.tween_property(explosion_flash, "modulate:a", 0.0, 0.4)
	
	# Missile accelerates skyward through open blast doors
	var launch_tween = create_tween()
	launch_tween.tween_property(silo_missile, "position:y", -300.0, 0.65).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_IN)
	await launch_tween.finished
	
	var fade_out = create_tween()
	fade_out.tween_property(real_life_panel, "modulate:a", 0.0, 0.35)
	await fade_out.finished
	real_life_panel.hide()
	steam_particles.emitting = false
	launch_plume.emitting = false
	
	_play_act_3_cinematic_strike()

# ==============================================================================
# ACT 3: MACH-20 ORBITAL DOGFIGHT & SUPERNOVA CATACLYSM
# ==============================================================================
func _play_act_3_cinematic_strike():
	cinematic_space.show()
	speed_lines.emitting = true
	alien_beam.hide()
	missile_shield.hide()
	memory_flash.hide()
	
	hypersonic_missile.position = Vector2(640, 780)
	hypersonic_missile.rotation = 0.0
	
	# Music rises to epic battle volume
	if audio_music:
		var m_tween = create_tween()
		m_tween.tween_property(audio_music, "volume_db", -6.0, 1.5)
	
	# Mothership ominous visual pulses
	var core_tween = create_tween().set_loops()
	core_tween.tween_property(mothership_core, "modulate", Color(1.0, 0.25, 0.1, 1.0), 0.35)
	core_tween.tween_property(mothership_core, "modulate", Color(1.0, 0.85, 0.3, 1.0), 0.35)
	
	var cannon_glow = create_tween().set_loops()
	cannon_glow.tween_property(mothership_laser_glow, "scale", Vector2(1.4, 1.4), 0.4)
	cannon_glow.tween_property(mothership_laser_glow, "scale", Vector2(0.9, 0.9), 0.4)
	
	var shield_pulse = create_tween().set_loops()
	shield_pulse.tween_property(mothership_shield, "modulate:a", 0.8, 0.45)
	shield_pulse.tween_property(mothership_shield, "modulate:a", 0.35, 0.45)
	
	# 1. Stratospheric punch-out into orbit (Mach 20 acceleration)
	if audio_laser:
		audio_laser.pitch_scale = 0.7
		audio_laser.play()
	add_trauma(0.65)
	
	var accel_tween = create_tween()
	accel_tween.tween_property(hypersonic_missile, "position", Vector2(640, 560), 0.8).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	await accel_tween.finished
	
	# 2. Orbital Meteor Storm Evasion (High-G Banking)
	var dodge_tween = create_tween()
	
	# Meteor 1 hurtles down
	var m1_tween = create_tween()
	meteor1.position = Vector2(480, -120)
	meteor1.rotation = 0.0
	m1_tween.tween_property(meteor1, "position", Vector2(480, 850), 0.85)
	m1_tween.parallel().tween_property(meteor1, "rotation", 3.4, 0.85)
	
	# Missile banks right to dodge Meteor 1
	dodge_tween.tween_property(hypersonic_missile, "position:x", 750.0, 0.38).set_trans(Tween.TRANS_SINE)
	dodge_tween.parallel().tween_property(hypersonic_missile, "rotation", 0.35, 0.22)
	dodge_tween.tween_callback(func():
		if audio_laser:
			audio_laser.pitch_scale = 1.35
			audio_laser.play()
	)
	
	# Meteor 2 hurtles down
	var m2_tween = create_tween()
	meteor2.position = Vector2(780, -150)
	meteor2.rotation = 0.0
	m2_tween.tween_property(meteor2, "position", Vector2(780, 850), 0.78)
	m2_tween.parallel().tween_property(meteor2, "rotation", -3.0, 0.78)
	
	# Missile snaps left to dodge Meteor 2
	dodge_tween.tween_property(hypersonic_missile, "position:x", 530.0, 0.38).set_trans(Tween.TRANS_SINE)
	dodge_tween.parallel().tween_property(hypersonic_missile, "rotation", -0.35, 0.22)
	dodge_tween.parallel().tween_property(hypersonic_missile, "position:y", 450.0, 0.38)
	
	# Re-center and level out
	dodge_tween.tween_property(hypersonic_missile, "position:x", 640.0, 0.26).set_trans(Tween.TRANS_SINE)
	dodge_tween.parallel().tween_property(hypersonic_missile, "rotation", 0.0, 0.2)
	await dodge_tween.finished
	
	# Radio voice flash
	comms_banner.show()
	comms_text.text = "CAPT. COLE VANCE: \"I know every turn of this storm... Maya, watch the stars!\""
	var banner_fade = create_tween()
	banner_fade.tween_interval(1.2)
	banner_fade.tween_property(comms_banner, "modulate:a", 0.0, 0.3)
	banner_fade.tween_callback(comms_banner.hide)
	
	# 3. Dreadnought Super-Laser Fire & Void Shield Deflection
	# Dreadnought fires heavy crimson beam
	alien_beam.show()
	alien_beam.points = PackedVector2Array([Vector2(640, 140), Vector2(640, 450)])
	if audio_laser_alien:
		audio_laser_alien.pitch_scale = 0.65
		audio_laser_alien.play()
	add_trauma(0.6)
	
	# Deploy Void Shield to deflect beam
	missile_shield.show()
	missile_shield.scale = Vector2(0.2, 0.2)
	var shield_pop = create_tween()
	shield_pop.tween_property(missile_shield, "scale", Vector2(0.65, 0.65), 0.12).set_trans(Tween.TRANS_BACK)
	if audio_shield:
		audio_shield.play()
		
	await get_tree().create_timer(0.28).timeout
	
	# Beam deflects and fractures
	var beam_fade = create_tween()
	beam_fade.tween_property(alien_beam, "modulate:a", 0.0, 0.2)
	beam_fade.tween_callback(alien_beam.hide)
	
	# 4. Detonate EMP Singularity: Shatters Mothership Shield Dome
	if audio_zap:
		audio_zap.pitch_scale = 0.9
		audio_zap.play()
	if audio_breach:
		audio_breach.play()
	add_trauma(0.85)
	
	var shield_shatter = create_tween().set_parallel(true)
	shield_shatter.tween_property(mothership_shield, "scale", Vector2(3.8, 2.4), 0.28)
	shield_shatter.tween_property(mothership_shield, "modulate:a", 0.0, 0.28)
	shield_shatter.chain().tween_callback(mothership_shield.hide)
	await shield_shatter.finished
	
	# 5. The Bullet-Time Sacrifice Dive & Maya Memory Flash
	comms_banner.show()
	comms_banner.modulate.a = 1.0
	comms_text.text = "CAPT. COLE VANCE: \"I see the sunrise over Earth, Maya... It's so bright. Daddy's coming home.\""
	
	# Slow motion bullet-time into target
	Engine.time_scale = 0.18
	var camera_zoom = create_tween()
	camera_zoom.tween_property(camera, "zoom", Vector2(1.15, 1.15), 0.35).set_trans(Tween.TRANS_SINE)
	
	var strike_tween = create_tween()
	strike_tween.tween_property(hypersonic_missile, "position", Vector2(640, 175), 0.38).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await strike_tween.finished
	
	# Brief, heartfelt 0.35s memory flash of Maya holding Cole's silver wings
	memory_flash.show()
	memory_flash.modulate.a = 0.0
	var mem_tween = create_tween()
	mem_tween.tween_property(memory_flash, "modulate:a", 1.0, 0.08)
	mem_tween.tween_interval(0.2)
	mem_tween.tween_property(memory_flash, "modulate:a", 0.0, 0.08)
	await mem_tween.finished
	memory_flash.hide()
	
	Engine.time_scale = 1.0
	camera.zoom = Vector2.ONE
	comms_banner.hide()
	
	# 6. SUPERNOVA CATACLYSM
	hypersonic_missile.hide()
	speed_lines.emitting = false
	debris_particles.restart()
	golden_stardust.emitting = true
	
	# Thunderous sound layering
	if audio_boom:
		audio_boom.pitch_scale = 0.6
		audio_boom.volume_db = 8.0
		audio_boom.play()
	if audio_zap:
		audio_zap.pitch_scale = 0.72
		audio_zap.volume_db = 5.0
		audio_zap.play()
	add_trauma(1.0)
	
	# Catastrophic wing breakup
	var wing_tear = create_tween().set_parallel(true)
	wing_tear.tween_property(mothership_left_wing, "position", Vector2(-650, -90), 0.75).set_trans(Tween.TRANS_QUAD)
	wing_tear.tween_property(mothership_left_wing, "rotation", -4.8, 0.75)
	wing_tear.tween_property(mothership_left_wing, "modulate:a", 0.0, 0.75)
	wing_tear.tween_property(mothership_right_wing, "position", Vector2(650, -90), 0.75).set_trans(Tween.TRANS_QUAD)
	wing_tear.tween_property(mothership_right_wing, "rotation", 4.8, 0.75)
	wing_tear.tween_property(mothership_right_wing, "modulate:a", 0.0, 0.75)
	wing_tear.tween_property(mothership, "modulate:a", 0.0, 0.65)
	
	# Dual expanding vector shockwaves
	shockwave_active = true
	shockwave_center = Vector2(640, 140)
	shockwave_r1 = 0.0
	shockwave_a1 = 1.0
	shockwave_r2 = 0.0
	shockwave_a2 = 0.9
	
	var r1_tween = create_tween().set_parallel(true)
	r1_tween.tween_property(self, "shockwave_r1", 1300.0, 0.8).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)
	r1_tween.tween_property(self, "shockwave_a1", 0.0, 0.8).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	
	var r2_tween = create_tween().set_parallel(true)
	r2_tween.tween_interval(0.08)
	r2_tween.chain().tween_property(self, "shockwave_r2", 920.0, 0.7).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	r2_tween.tween_property(self, "shockwave_a2", 0.0, 0.7).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	
	# Blinding whiteout supernova flash fading into golden dawn
	var flash_tween = create_tween()
	flash_tween.tween_property(explosion_flash, "modulate:a", 1.0, 0.08)
	flash_tween.tween_property(explosion_flash, "modulate", Color(1.0, 0.92, 0.65, 1.0), 0.3)
	flash_tween.tween_interval(0.8)
	flash_tween.tween_property(explosion_flash, "modulate:a", 0.0, 1.5)
	
	await flash_tween.finished
	shockwave_active = false
	golden_stardust.emitting = false
	cinematic_space.hide()
	
	_play_act_4_dawn_epilogue()

func _on_shockwave_draw():
	if not shockwave_active or not shockwave_canvas:
		return
	if shockwave_r1 > 0.0 and shockwave_a1 > 0.01:
		# Electric cyan outer ring
		var col_aura = Color(0.2, 0.75, 1.0, shockwave_a1 * 0.45)
		shockwave_canvas.draw_arc(shockwave_center, shockwave_r1, 0.0, TAU, 72, col_aura, 26.0, true)
		var col_core = Color(0.8, 0.96, 1.0, shockwave_a1)
		shockwave_canvas.draw_arc(shockwave_center, shockwave_r1, 0.0, TAU, 72, col_core, 12.0, true)
	if shockwave_r2 > 0.0 and shockwave_a2 > 0.01:
		# Golden plasma compression ring
		var col_gold_aura = Color(1.0, 0.6, 0.1, shockwave_a2 * 0.4)
		shockwave_canvas.draw_arc(shockwave_center, shockwave_r2, 0.0, TAU, 64, col_gold_aura, 20.0, true)
		var col_gold_core = Color(1.0, 0.92, 0.45, shockwave_a2)
		shockwave_canvas.draw_arc(shockwave_center, shockwave_r2, 0.0, TAU, 64, col_gold_core, 8.0, true)

# ==============================================================================
# ACT 4: DAWN EPILOGUE (GOLDEN SUNRISE OVER CHEYENNE MOUNTAIN)
# ==============================================================================
func _play_act_4_dawn_epilogue():
	if not epilogue_panel:
		_play_act_5_memorial_credits()
		return
		
	epilogue_panel.show()
	epilogue_panel.modulate.a = 0.0
	shooting_stars.emitting = true
	
	# Gentle, uplifting music volume for the sunrise
	if audio_music:
		var m_tween = create_tween()
		m_tween.tween_property(audio_music, "volume_db", -14.0, 2.0)
	
	var fade_in = create_tween()
	fade_in.tween_property(epilogue_panel, "modulate:a", 1.0, 1.2)
	
	epilogue_comms.start_dialogue([
		{"speaker": "REYES", "emotion": "TENDER", "text": "Cheyenne Command to all continental sectors... The Sovereign Leviathan is completely destroyed. The alien fleet has scattered. The meteor storm has ceased. The sky is clear."},
		{"speaker": "MAYA", "emotion": "TENDER", "text": "Look, Dr. Sarah... the clouds are turning gold. The shooting stars... My daddy saved the world."},
		{"speaker": "REYES", "emotion": "TENDER", "text": "Yes he did, Maya. Your father was the bravest pilot humanity will ever know. His love saved us all."},
		{"speaker": "MAYA", "emotion": "TENDER", "text": "I'll always look up at the stars, Daddy. Goodnight."}
	])
	
	epilogue_comms.dialogue_finished.connect(func():
		var fade_out = create_tween()
		fade_out.tween_property(epilogue_panel, "modulate:a", 0.0, 0.8)
		await fade_out.finished
		epilogue_panel.hide()
		shooting_stars.emitting = false
		_play_act_5_memorial_credits()
	, CONNECT_ONE_SHOT)

# ==============================================================================
# ACT 5: MEMORIAL & ENDLESS UNLOCK
# ==============================================================================
func _play_act_5_memorial_credits():
	memorial_panel.show()
	memorial_panel.modulate.a = 0.0
	
	var real_name = OS.get_environment("USERNAME")
	if real_name.is_empty():
		real_name = OS.get_environment("USER")
	if real_name.is_empty():
		real_name = "OPERATOR"
	var op_tag = real_name.to_upper()
	
	var unlock_banner = get_node_or_null("MemorialCredits/VBoxContainer/UnlockBanner")
	if unlock_banner:
		unlock_banner.text = "SPECIAL COMMENDATION: TERMINAL OPERATOR [ " + op_tag + " ]\nUNLOCKED: CHAOS SIMULATION MODE"
	
	var ui_font: Font = preload("res://Graphics/Fonts/kenney_future.ttf")
	if ui_font:
		var title_lbl = get_node_or_null("MemorialCredits/VBoxContainer/Title")
		if title_lbl:
			title_lbl.add_theme_font_override("font", ui_font)
		var endless_btn = get_node_or_null("MemorialCredits/VBoxContainer/Buttons/EndlessBtn")
		if endless_btn:
			endless_btn.add_theme_font_override("font", ui_font)
		var menu_btn = get_node_or_null("MemorialCredits/VBoxContainer/Buttons/MainMenuBtn")
		if menu_btn:
			menu_btn.add_theme_font_override("font", ui_font)

	var tween = create_tween()
	tween.tween_property(memorial_panel, "modulate:a", 1.0, 1.0)

func _on_main_menu_pressed():
	get_tree().change_scene_to_packed(menu_scene)

func _on_endless_mode_pressed():
	var global = get_node_or_null("/root/Global")
	if global:
		global.is_story_mode = false
	get_tree().change_scene_to_packed(level_scene)
