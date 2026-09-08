extends Control

@onready var terminal_panel = $TerminalSnap
@onready var terminal_label = $TerminalSnap/MarginContainer/VBoxContainer/TerminalLabel
@onready var real_life_panel = $RealLifeCutscene
@onready var comms_box = $RealLifeCutscene/CommsBox
@onready var cinematic_space = $CinematicSpace
@onready var drone_missile = $CinematicSpace/HypersonicMissile
@onready var mothership_target = $CinematicSpace/MothershipTarget
@onready var explosion_flash = $ExplosionFlash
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
	memorial_panel.hide()
	
	_play_act_1_terminal_snap()

# ACT 1: Terminal Snap
func _play_act_1_terminal_snap():
	terminal_label.text = ""
	var lines = [
		"=====================================================",
		"[MODEL TRAINING COMPLETE: CONVERGENCE ACHIEVED AT 99.999%]",
		"[PERFECT FLIGHT VECTOR COMPILED: RUNTIME 00:03:14:82]",
		"[EXPORTING NEURAL WEIGHTS TO PHYSICAL KINETIC MISSILE...]",
		"[UPLOAD TO HYPERSONIC DRONE: 100% SUCCESS]",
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

# ACT 2: Real Earth Launch Comms
func _play_act_2_real_world():
	real_life_panel.show()
	real_life_panel.modulate.a = 0.0
	var fade_in = create_tween()
	fade_in.tween_property(real_life_panel, "modulate:a", 1.0, 0.5)
	
	comms_box.start_dialogue([
		{"speaker": "REYES", "emotion": "TENDER", "text": "Neural upload confirmed. Sector 4 hypersonic missile armed on the rail. Cole... this is the real world now. One shot. No restarts."},
		{"speaker": "COLE", "emotion": "RESOLUTE", "text": "Every meteor. Every turn. Every second. I know the way. Goodbye, Sarah. Tell Maya... her dad kept his promise."}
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
		flash_tween.tween_interval(0.6)
		flash_tween.tween_property(explosion_flash, "modulate:a", 0.0, 1.2)
	)
	await flight_tween.finished
	await get_tree().create_timer(1.2).timeout
	
	cinematic_space.hide()
	_play_act_4_memorial_credits()

# ACT 4: Memorial & Endless Unlock
func _play_act_4_memorial_credits():
	memorial_panel.show()
	memorial_panel.modulate.a = 0.0
	var tween = create_tween()
	tween.tween_property(memorial_panel, "modulate:a", 1.0, 0.8)

func _on_main_menu_pressed():
	get_tree().change_scene_to_packed(menu_scene)

func _on_endless_mode_pressed():
	Global.is_story_mode = false
	get_tree().change_scene_to_packed(level_scene)
