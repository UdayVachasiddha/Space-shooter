extends Control

signal cutscene_finished

@onready var bg_music = $BGM
@onready var sfx_warp = $AudioWarp
@onready var sfx_rumble = $AudioRumble
@onready var sfx_alarm = $AudioAlarm

@onready var mothership = $Mothership
@onready var thermal_core = $Mothership/ThermalCore
@onready var mothership_plume_left = $Mothership/EnginePlumeLeft
@onready var mothership_plume_right = $Mothership/EnginePlumeRight

@onready var escorts = [
	$AlienJets/JetLeft1,
	$AlienJets/JetRight1,
	$AlienJets/JetLeft2,
	$AlienJets/JetRight2
]

@onready var warning_panel = $HUD/WarningPanel
@onready var warning_title = $HUD/WarningPanel/WarningTitle
@onready var skip_prompt = $HUD/SkipPrompt
@onready var fade_overlay = $FadeOverlay
@onready var warp_ring = $WarpRing

var is_finishing: bool = false
var elapsed_time: float = 0.0

func _ready():
	# Ensure time scale is normal
	Engine.time_scale = 1.0
	fade_overlay.color = Color(0, 0, 0, 1)
	skip_prompt.modulate.a = 0.0
	
	# Start BGM
	if bg_music:
		bg_music.volume_db = -10.0
		bg_music.play()
		
	play_cinematic()

func play_cinematic():
	# Initial fade in from black
	var intro_fade = create_tween()
	intro_fade.tween_property(fade_overlay, "color:a", 0.0, 0.8)
	
	# Initial positioning: Sovereign Leviathan in deep space
	mothership.position = Vector2(640, -140)
	mothership.scale = Vector2(1.2, 1.2)
	mothership.modulate.a = 0.0
	
	# Initial positions for alien jets (flanking far behind)
	if escorts.size() >= 4:
		escorts[0].position = Vector2(300, -220)
		escorts[0].scale = Vector2(0.6, 0.6)
		escorts[0].rotation = 0.08
		
		escorts[1].position = Vector2(980, -220)
		escorts[1].scale = Vector2(0.6, 0.6)
		escorts[1].rotation = -0.08
		
		escorts[2].position = Vector2(160, -260)
		escorts[2].scale = Vector2(0.5, 0.5)
		escorts[2].rotation = 0.12
		
		escorts[3].position = Vector2(1120, -260)
		escorts[3].scale = Vector2(0.5, 0.5)
		escorts[3].rotation = -0.12
		
	# Reveal skip prompt after 1.0s
	var skip_tween = create_tween()
	skip_tween.tween_interval(1.2)
	skip_tween.tween_property(skip_prompt, "modulate:a", 0.75, 0.6)
	
	# 0.4s: WARP ARRIVAL SHOCKWAVE
	await get_tree().create_timer(0.4).timeout
	if is_finishing: return
	
	if sfx_warp:
		sfx_warp.play()
	if sfx_rumble:
		sfx_rumble.play()
	if sfx_alarm:
		sfx_alarm.play()
		
	# Camera trauma on hyperspace breakout
	get_tree().call_group("camera", "add_trauma", 0.6)
	
	# Warp Ring shockwave expansion
	warp_ring.position = Vector2(640, 160)
	warp_ring.scale = Vector2(0.1, 0.1)
	warp_ring.modulate.a = 1.0
	warp_ring.show()
	var ring_tween = create_tween().set_parallel(true)
	ring_tween.tween_property(warp_ring, "scale", Vector2(7.5, 7.5), 0.9).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	ring_tween.tween_property(warp_ring, "modulate:a", 0.0, 0.9)
	
	# Leviathan swoops in from warp space towards Earth
	var ship_tween = create_tween().set_parallel(true)
	ship_tween.tween_property(mothership, "position", Vector2(640, 250), 4.8).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	ship_tween.tween_property(mothership, "scale", Vector2(3.6, 3.6), 4.8).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	ship_tween.tween_property(mothership, "modulate:a", 1.0, 1.0)
	
	# Escort jets plunge alongside in military formation
	if escorts.size() >= 4:
		var jet_tween = create_tween().set_parallel(true)
		# Inner left escort
		jet_tween.tween_property(escorts[0], "position", Vector2(340, 270), 4.6).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		jet_tween.tween_property(escorts[0], "scale", Vector2(1.35, 1.35), 4.6)
		# Inner right escort
		jet_tween.tween_property(escorts[1], "position", Vector2(940, 270), 4.6).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		jet_tween.tween_property(escorts[1], "scale", Vector2(1.35, 1.35), 4.6)
		# Outer left scout
		jet_tween.tween_property(escorts[2], "position", Vector2(190, 360), 4.4).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		jet_tween.tween_property(escorts[2], "scale", Vector2(1.15, 1.15), 4.4)
		# Outer right scout
		jet_tween.tween_property(escorts[3], "position", Vector2(1090, 360), 4.4).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		jet_tween.tween_property(escorts[3], "scale", Vector2(1.15, 1.15), 4.4)
		
	# Warning UI Typewriter & Glitch Blink
	await get_tree().create_timer(0.6).timeout
	if is_finishing: return
	
	var text_fade = create_tween()
	text_fade.tween_property(warning_panel, "modulate:a", 1.0, 0.45)
	
	# Ominous blinking alert
	var alert_loop = create_tween().set_loops(4)
	alert_loop.tween_property(warning_title, "theme_override_colors/font_color", Color(1.0, 0.2, 0.2, 1.0), 0.25)
	alert_loop.tween_property(warning_title, "theme_override_colors/font_color", Color(1.0, 0.7, 0.2, 1.0), 0.25)
	
	# Continuous engine rumble & pulsing core
	await get_tree().create_timer(4.5).timeout
	if is_finishing: return
	
	# Slight forward surge as the Armada locks orbital attack vectors
	var final_surge = create_tween().set_parallel(true)
	final_surge.tween_property(mothership, "position:y", 275.0, 2.0).set_trans(Tween.TRANS_SINE)
	final_surge.tween_property(thermal_core, "modulate", Color(1.5, 0.2, 0.3, 1.0), 1.5)
	
	await get_tree().create_timer(2.0).timeout
	finish_cutscene()

func _process(delta):
	elapsed_time += delta
	# Pulsing superlaser / core glow
	if thermal_core:
		var pulse = (sin(elapsed_time * 4.0) + 1.0) * 0.5
		thermal_core.scale = Vector2(1.1 + pulse * 0.25, 1.1 + pulse * 0.25)

func _unhandled_input(event):
	if is_finishing:
		return
	if event.is_action_pressed("skip") or (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT) or (event is InputEventKey and event.pressed and event.keycode == KEY_SPACE):
		get_viewport().set_input_as_handled()
		finish_cutscene()

func finish_cutscene():
	if is_finishing:
		return
	is_finishing = true
	
	# Smooth fade out
	var fade_out = create_tween().set_parallel(true)
	fade_out.tween_property(fade_overlay, "color:a", 1.0, 0.5)
	if bg_music and bg_music.playing:
		fade_out.tween_property(bg_music, "volume_db", -35.0, 0.5)
		
	fade_out.chain().tween_callback(func():
		if bg_music:
			bg_music.stop()
		cutscene_finished.emit()
		queue_free()
	)
