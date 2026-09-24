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
		ship_center_tween.tween_property(player, "position", Vector2(640, 560), 0.6).set_trans(Tween.TRANS_SINE)
		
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
	
	# 3. Cole's panic dialogue line
	var cole_lines = [
		{"speaker": "COLE", "emotion": "PANICKED", "shake": true, "text": "What is that! A.. a giant asteroid heading towards me.."}
	]
	dialogue_box.start_dialogue(cole_lines)
	
	# 4. Spawn the blazing rogue comet from top-right
	await get_tree().create_timer(0.4).timeout
	comet.global_position = Vector2(880, -220)
	comet.show()
	comet_tail.emitting = true
	is_moving_comet = true
	
	# Target the exact player location
	var target_pos = player.global_position if player else Vector2(640, 560)
	
	# Accelerating kinetic plunge towards Cole's cockpit
	comet_tween = create_tween()
	comet_tween.tween_property(comet, "global_position", target_pos, 2.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	
	# Mid-flight rumble and ship shaking
	await get_tree().create_timer(1.2).timeout
	get_tree().call_group("camera", "add_trauma", 0.5)
	if player:
		var ship_struggle = create_tween()
		ship_struggle.tween_property(player, "rotation", -0.15, 0.1)
		ship_struggle.tween_property(player, "rotation", 0.15, 0.1)
		ship_struggle.tween_property(player, "rotation", 0.0, 0.1)
		
	# Wait for comet to reach the ship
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
		
	# Violent camera trauma, screen shake & audio
	get_tree().call_group("camera", "add_trauma", 1.0)
	if audio_zap:
		audio_zap.play()
	if audio_crash:
		audio_crash.play()
		
	# Fireball and debris particles
	impact_explosion.global_position = target_pos
	impact_explosion.restart()
	
	# Screen glitch breakdown
	if glitch_overlay:
		glitch_overlay.flash_glitch(1.0, 0.8)
		
	# Hide warning
	warning_label.hide()
	
	# Close Cole's dialogue line cleanly if still open
	if dialogue_box.has_method("finish_dialogue"):
		dialogue_box.finish_dialogue()
	else:
		dialogue_box.hide()
	
	# 6. A.R.I.A. terminal intervention over the smoking wreckage
	await get_tree().create_timer(0.8).timeout
	
	var aria_lines = [
		{"speaker": "ARIA", "emotion": "CALCULATING", "text": "Fatal kinetic impact. Carrier signal dropped. Neural state stored. Rewinding epoch to 042."}
	]
	dialogue_box.start_dialogue(aria_lines)
	
	await dialogue_box.dialogue_finished
	
	# 7. Signal cutscene complete
	cutscene_finished.emit()
