extends Node2D

@onready var debris_container = $DebrisContainer
@onready var left_wing = $DebrisContainer/LeftWing
@onready var right_wing = $DebrisContainer/RightWing
@onready var turret = $DebrisContainer/Turret
@onready var engine = $DebrisContainer/EngineCore
@onready var fire_explosion = $FireExplosion
@onready var audio_zap = $AudioZap

func _ready():
	play_death()

func play_death():
	# Audio feedback with pitch randomization
	if audio_zap:
		audio_zap.pitch_scale = randf_range(0.9, 1.25)
		audio_zap.play()
		
	fire_explosion.restart()
	get_tree().call_group("camera", "add_trauma", 0.35)
	
	# Flying scattered wreckage fragments
	var tween = create_tween().set_parallel(true)
	
	# Left Wing flies out left
	var l_offset = Vector2(randf_range(-160, -110), randf_range(-60, 90))
	tween.tween_property(left_wing, "position", left_wing.position + l_offset, 0.65).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(left_wing, "rotation", randf_range(-6.0, -3.0), 0.65)
	tween.tween_property(left_wing, "modulate:a", 0.0, 0.65)
	
	# Right Wing flies out right
	var r_offset = Vector2(randf_range(110, 160), randf_range(-60, 90))
	tween.tween_property(right_wing, "position", right_wing.position + r_offset, 0.65).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(right_wing, "rotation", randf_range(3.0, 6.0), 0.65)
	tween.tween_property(right_wing, "modulate:a", 0.0, 0.65)
	
	# Turret piece flies upward
	var t_offset = Vector2(randf_range(-40, 40), randf_range(-140, -80))
	tween.tween_property(turret, "position", turret.position + t_offset, 0.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(turret, "rotation", randf_range(-5.0, 5.0), 0.6)
	tween.tween_property(turret, "modulate:a", 0.0, 0.6)
	
	# Engine drops back
	var e_offset = Vector2(randf_range(-30, 30), randf_range(90, 160))
	tween.tween_property(engine, "position", engine.position + e_offset, 0.65).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(engine, "rotation", randf_range(-4.0, 4.0), 0.65)
	tween.tween_property(engine, "modulate:a", 0.0, 0.65)
	
	await tween.finished
	await get_tree().create_timer(0.15).timeout
	queue_free()
