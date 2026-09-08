extends Control

@onready var terminal_panel = $TerminalSnap
@onready var terminal_label = $TerminalSnap/MarginContainer/VBoxContainer/TerminalLabel
@onready var real_life_panel = $RealLifeCutscene
@onready var comms_box = $RealLifeCutscene/CommsBox
@onready var cinematic_space = $CinematicSpace
@onready var drone_missile = $CinematicSpace/HypersonicMissile
@onready var mothership_target = $CinematicSpace/MothershipTarget
@onready var explosion_flash = $ExplosionFlash
@onready var epilogue_panel = $EpilogueCutscene
@onready var epilogue_comms = $EpilogueCutscene/EpilogueCommsBox
@onready var memorial_panel = $MemorialCredits
@onready var audio_laser = $AudioLaser
@onready var audio_zap = $AudioZap
@onready var audio_beeps = $AudioBeeps

var menu_scene: PackedScene = preload("res://Scenes/main_menu.tscn")
var level_scene: PackedScene = preload("res://Scenes/level.tscn")

func _ready():
	Engine.time_scale = 1.0
	Global.save_story_progress(5, true)
	
	terminal_panel.show()
	real_life_panel.hide()
	cinematic_space.hide()
	explosion_flash.modulate.a = 0.0
	if epilogue_panel:
		epilogue_panel.hide()
	memorial_panel.hide()
	
	_play_act_1_terminal_snap()

# ACT 1: Terminal Snap (Consciousness Migration)
func _play_act_1_terminal_snap():
	terminal_label.text = ""
	var lines = [
		"=====================================================",
		"[MODEL TRAINING COMPLETE: CONVERGENCE AT 99.9997%]",
		"[HYPERSONIC KINETIC VECTOR COMPILED: RUNTIME 00:02:48:19]",
		"[EXPORTING NEURAL WEIGHTS TO PROJECT OUROBOROS // SILO 04...]",
		"[CONSCIOUSNESS MIGRATION TO MISSILE CORE: 100% COMPLETE]",
		"[DELETING LOCAL SIMULATION CACHE...]",
		"====================================================="
	]
	
	var cur_text = ""
	for line in lines:
		if audio_beeps:
			audio_beeps.pitch_scale = randf_range(1.0, 1.4)
			audio_beeps.play()
		cur_text += line + "\n"
		terminal_label.text = cur_text
		await get_tree().create_timer(0.45).timeout
		
	await get_tree().create_timer(1.2).timeout
	var fade = create_tween()
	fade.tween_property(terminal_panel, "modulate:a", 0.0, 0.6)
	await fade.finished
	terminal_panel.hide()
	
	_play_act_2_real_world()

# ACT 2: Real Earth Launch Comms & Heartfelt Farewell
func _play_act_2_real_world():
	real_life_panel.show()
	real_life_panel.modulate.a = 0.0
	var fade_in = create_tween()
	fade_in.tween_property(real_life_panel, "modulate:a", 1.0, 0.5)
	
	comms_box.start_dialogue([
		{"speaker": "REYES", "emotion": "TENDER", "text": "Neural upload verified. The physical hypersonic missile guidance computer has synchronized with your memories. Cole... can you hear me?"},
		{"speaker": "COLE", "emotion": "RESOLUTE", "text": "I can hear you, Sarah. It feels so quiet out here... The freezing mountain wind against the missile hull. No simulation resets. No HUD latency. It's real."},
		{"speaker": "REYES", "emotion": "HEARTBROKEN", "text": "The Sovereign Leviathan is ninety seconds from firing its planetary extinction lance. Silo 04 holds the only kinetic missile Earth has left. Once the scramjets ignite... there's no ejecting, Cole."},
		{"speaker": "MAYA", "emotion": "TENDER", "text": "Dad? Are you up there in the sky? Dr. Sarah said you were flying a starship to protect us."},
		{"speaker": "COLE", "emotion": "HEARTBROKEN", "text": "Maya... my sweet girl. Daddy's right here on the launch rail. I can see the mountain right above your shelter."},
		{"speaker": "MAYA", "emotion": "TENDER", "text": "I'm holding your silver wings, Daddy. Everyone down here is praying. Will you come home when the fireworks stop?"},
		{"speaker": "COLE", "emotion": "TENDER", "text": "I'll always be with you, Maya. Every single time you look up at the stars at night... that's me, watching over you. Promise me you'll grow up brave and happy."},
		{"speaker": "MAYA", "emotion": "TENDER", "text": "I promise, Daddy. I love you to the moon and back."},
		{"speaker": "COLE", "emotion": "RESOLUTE", "text": "I love you to the stars, baby girl. Dr. Reyes... release the rail clamps. Arm the kinetic core."},
		{"speaker": "REYES", "emotion": "RESOLUTE", "text": "Rail locks disengaged. Mach-20 hypersonic ignition in 3... 2... 1... Godspeed, Captain Vance. Give 'em hell."}
	])
	
	comms_box.dialogue_finished.connect(func():
		var fade_out = create_tween()
		fade_out.tween_property(real_life_panel, "modulate:a", 0.0, 0.5)
		await fade_out.finished
		real_life_panel.hide()
		_play_act_3_cinematic_strike()
	, CONNECT_ONE_SHOT)

# ACT 3: Cinematic Hypersonic Strike
func _play_act_3_cinematic_strike():
	cinematic_space.show()
	drone_missile.position = Vector2(640, 750)
	mothership_target.position = Vector2(640, 140)
	
	# Mach 20 acceleration
	var flight_tween = create_tween()
	flight_tween.tween_property(drone_missile, "position", Vector2(600, 480), 0.8).set_trans(Tween.TRANS_SINE)
	flight_tween.tween_callback(func():
		if audio_laser:
			audio_laser.pitch_scale = 1.3
			audio_laser.play()
	)
	flight_tween.tween_property(drone_missile, "position", Vector2(680, 280), 0.7).set_trans(Tween.TRANS_SINE)
	flight_tween.tween_callback(func():
		if audio_laser:
			audio_laser.pitch_scale = 1.4
			audio_laser.play()
	)
	flight_tween.tween_property(drone_missile, "position", Vector2(640, 150), 0.6).set_trans(Tween.TRANS_QUAD)
	
	# Impact & Supernova Explosion
	flight_tween.tween_callback(func():
		if audio_zap:
			audio_zap.pitch_scale = 0.8
			audio_zap.play()
		var flash_tween = create_tween()
		flash_tween.tween_property(explosion_flash, "modulate:a", 1.0, 0.15)
		flash_tween.tween_interval(0.8)
		flash_tween.tween_property(explosion_flash, "modulate:a", 0.0, 1.4)
	)
	await flight_tween.finished
	await get_tree().create_timer(1.4).timeout
	
	cinematic_space.hide()
	_play_act_4_dawn_epilogue()

# ACT 4: Dawn Epilogue
func _play_act_4_dawn_epilogue():
	if not epilogue_panel:
		_play_act_5_memorial_credits()
		return
		
	epilogue_panel.show()
	epilogue_panel.modulate.a = 0.0
	var fade_in = create_tween()
	fade_in.tween_property(epilogue_panel, "modulate:a", 1.0, 0.8)
	
	epilogue_comms.start_dialogue([
		{"speaker": "REYES", "emotion": "TENDER", "text": "Cheyenne Command to all continental sectors... The Sovereign Leviathan is completely destroyed. The alien fleet has scattered. The meteor storm has ceased. The sky is clear."},
		{"speaker": "MAYA", "emotion": "TENDER", "text": "Look, Dr. Sarah... the clouds are turning gold. The sun is coming up. My daddy saved the world."},
		{"speaker": "REYES", "emotion": "TENDER", "text": "Yes he did, Maya. Your father was the bravest pilot humanity will ever know. His love saved us all."}
	])
	
	epilogue_comms.dialogue_finished.connect(func():
		var fade_out = create_tween()
		fade_out.tween_property(epilogue_panel, "modulate:a", 0.0, 0.6)
		await fade_out.finished
		epilogue_panel.hide()
		_play_act_5_memorial_credits()
	, CONNECT_ONE_SHOT)

# ACT 5: Memorial & Endless Unlock
func _play_act_5_memorial_credits():
	memorial_panel.show()
	memorial_panel.modulate.a = 0.0
	var tween = create_tween()
	tween.tween_property(memorial_panel, "modulate:a", 1.0, 0.8)

func _on_main_menu_pressed():
	get_tree().change_scene_to_packed(menu_scene)

func _on_endless_mode_pressed():
	Global.is_story_mode = false
	get_tree().change_scene_to_packed(level_scene)

