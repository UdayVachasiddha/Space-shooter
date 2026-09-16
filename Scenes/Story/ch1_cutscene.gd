extends Node2D

signal cutscene_finished

@onready var comet = $RogueComet
@onready var comet_tail = $RogueComet/FireTrail
@onready var thruster_sparks = $ThrusterSparks
@onready var impact_explosion = $ImpactExplosion
@onready var warning_label = $WarningCanvas/WarningLabel
@onready var audio_alarm = $AudioAlarm
@onready var audio_zap = $AudioZap
@onready var audio_crash = $AudioCrash
@onready var audio_fail = $AudioFail

var player: CharacterBody2D = null
var is_moving_comet: bool = false
var comet_tween: Tween = null
var player_death_scene: PackedScene = preload("res://Scenes/player_death_effect.tscn")

func _ready():
	comet.hide()
	thruster_sparks.emitting = false
	impact_explosion.emitting = false
	warning_label.modulate.a = 0.0

func _process(delta):
	if is_moving_comet and comet.visible:
		comet.rotation += delta * 4.5

const StoryData = preload("res://Scenes/Story/story_data.gd")

func play_cutscene(target_player: CharacterBody2D, dialogue_box: Control, glitch_overlay: CanvasLayer):
	player = target_player
	
	# 1. Lock player controls and center ship
	if player:
		if player.has_method("set_control_enabled"):
			player.set_control_enabled(false)
		player.set_process(false)
		player.set_physics_process(false)
		
		# Center the ship smoothly
		var ship_center_tween = create_tween()
		ship_center_tween.tween_property(player, "position", Vector2(640, 560), 0.5).set_trans(Tween.TRANS_SINE)
		
		# Engine failure & sparks
		thruster_sparks.global_position = player.global_position + Vector2(0, 24)
		thruster_sparks.emitting = true
		
	if audio_fail:
		audio_fail.play()
	
	# 2. Flashing collision warning
	var warn_tween = create_tween().set_loops(4)
	warn_tween.tween_property(warning_label, "modulate:a", 1.0, 0.2)
	warn_tween.tween_property(warning_label, "modulate:a", 0.1, 0.2)
	
	if audio_alarm:
		audio_alarm.play()
		
	get_tree().call_group("camera", "add_trauma", 0.3)
	
	# 3. Retrieve Chapter 1 outro dialogue dynamically from StoryData
	var ch1_outro = []
	if StoryData and "CHAPTERS" in StoryData and StoryData.CHAPTERS.has(1):
		ch1_outro = StoryData.CHAPTERS[1].get("outro", [])
	
	var cole_line = {
		"speaker": "COLE",
		"emotion": "THINKING",
		"shake": true,
		"text": "Wait—what is that?! An asteroid in my blind spot... NO! MAYA—!"
	}
	var aria_lines = []
	
	if ch1_outro.size() > 0:
		cole_line = ch1_outro[0].duplicate()
		cole_line["shake"] = true
		aria_lines = ch1_outro.slice(1)
	
	if aria_lines.is_empty():
		aria_lines = [
			{"speaker": "ARIA", "emotion": "CALCULATING", "shake": true, "text": "WARNING: Direct collision impact!"},
			{"speaker": "ARIA", "emotion": "CALCULATING", "text": "Critical hull breach! Cockpit integrity compromised!\nLife support failing... Power grid offline.\nSignal carrier lost. Transponder dropped...\nAll communication lost... [STATIC]"}
		]
	
	# Lock advance until the asteroid hits so dialogue stays in sync
	if dialogue_box.has_method("set_can_advance"):
		dialogue_box.set_can_advance(false)
	elif "can_advance" in dialogue_box:
		dialogue_box.can_advance = false
		
	dialogue_box.start_dialogue([cole_line])
	
	# 4. Spawn the blazing rogue asteroid from top-right
	await get_tree().create_timer(0.2).timeout
	comet.global_position = Vector2(920, -200)
	comet.show()
	comet_tail.emitting = true
	is_moving_comet = true
	
	# Target the exact player location
	var target_pos = player.global_position if player else Vector2(640, 560)
	
	# Accelerating plunge towards Cole's cockpit: impacts right as Cole states his line
	comet_tween = create_tween()
	comet_tween.tween_property(comet, "global_position", target_pos, 1.8).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	
	# Mid-flight rumble
	await get_tree().create_timer(0.9).timeout
	get_tree().call_group("camera", "add_trauma", 0.4)
	if dialogue_box and dialogue_box.has_method("shake_panel"):
		dialogue_box.shake_panel(6.0, 0.25)
	if player:
		var ship_struggle = create_tween()
		ship_struggle.tween_property(player, "rotation", -0.15, 0.08)
		ship_struggle.tween_property(player, "rotation", 0.15, 0.08)
		ship_struggle.tween_property(player, "rotation", 0.0, 0.08)
		
	# Wait for asteroid to impact Cole's ship - THE EXACT MOMENT OF IMPACT!
	await comet_tween.finished
	
	# 5. CATASTROPHIC IMPACT
	is_moving_comet = false
	comet.hide()
	thruster_sparks.emitting = false
	
	if player:
		player.hide()
		var death_fx = player_death_scene.instantiate()
		death_fx.global_position = target_pos
		add_child(death_fx)
		death_fx.play_death()
		
	# Violent screen shake & dialogue box shake AT THE TIME THE ASTEROID HITS!
	get_tree().call_group("camera", "add_trauma", 1.0)
	if dialogue_box and dialogue_box.has_method("shake_panel"):
		dialogue_box.shake_panel(22.0, 0.8)
		
	if audio_zap:
		audio_zap.play()
	if audio_crash:
		audio_crash.play()
		
	# Fireball and debris explosion particles
	impact_explosion.global_position = target_pos
	impact_explosion.restart()
	
	# Screen glitch breakdown
	if glitch_overlay:
		glitch_overlay.flash_glitch(1.0, 0.9)
		
	# Hide warning
	warning_label.hide()
	
	# Allow advance again
	if dialogue_box.has_method("set_can_advance"):
		dialogue_box.set_can_advance(true)
	elif "can_advance" in dialogue_box:
		dialogue_box.can_advance = true
		
	# Brief dramatic pause over smoking wreckage before ARIA dialogues appear
	await get_tree().create_timer(0.8).timeout
	
	# 6. ARIA DIALOGUES APPEAR!
	dialogue_box.start_dialogue(aria_lines)
	
	await dialogue_box.dialogue_finished
	
	# 7. Signal cutscene complete -> transitions to Epoch 042 / Chapter 2
	cutscene_finished.emit()
