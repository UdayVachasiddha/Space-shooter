extends Node2D

signal death_finished

@onready var ship_base = $ShipBase
@onready var damage_overlay = $DamageOverlay
@onready var debris_container = $DebrisContainer
@onready var left_wing = $DebrisContainer/LeftWing
@onready var right_wing = $DebrisContainer/RightWing
@onready var cockpit = $DebrisContainer/Cockpit
@onready var engine = $DebrisContainer/Engine
@onready var left_gun = $DebrisContainer/LeftGun
@onready var right_gun = $DebrisContainer/RightGun

@onready var electric_sparks = $ElectricSparks
@onready var smoke_particles = $SmokeParticles
@onready var fire_explosion = $FireExplosion

@onready var audio_crack = $AudioCrack
@onready var audio_zap = $AudioZap
@onready var audio_boom = $AudioBoom

var tex_dmg1: Texture2D = preload("res://Graphics/PNG/Damage/playerShip1_damage1.png")
var tex_dmg2: Texture2D = preload("res://Graphics/PNG/Damage/playerShip1_damage2.png")
var tex_dmg3: Texture2D = preload("res://Graphics/PNG/Damage/playerShip1_damage3.png")

func _ready():
	damage_overlay.hide()
	debris_container.hide()

func play_death():
	# PHASE 1: Progressive Structural Failure
	# Stage 1: Minor cracks & electrical short-circuit
	damage_overlay.texture = tex_dmg1
	damage_overlay.show()
	electric_sparks.emitting = true
	get_tree().call_group("camera", "add_trauma", 0.35)
	if audio_crack:
		audio_crack.play()
		
	# Shudder ship
	var shudder1 = create_tween()
	shudder1.tween_property(ship_base, "position", Vector2(-4, 2), 0.04)
	shudder1.tween_property(ship_base, "position", Vector2(4, -2), 0.04)
	shudder1.tween_property(ship_base, "position", Vector2.ZERO, 0.04)
	
	await get_tree().create_timer(0.12).timeout
	
	# Stage 2: Heavy hull tears & pouring black smoke
	damage_overlay.texture = tex_dmg2
	smoke_particles.emitting = true
	get_tree().call_group("camera", "add_trauma", 0.45)
	if audio_zap:
		audio_zap.play()
		
	var shudder2 = create_tween()
	shudder2.tween_property(ship_base, "position", Vector2(6, -3), 0.04)
	shudder2.tween_property(ship_base, "position", Vector2(-6, 3), 0.04)
	shudder2.tween_property(ship_base, "position", Vector2.ZERO, 0.04)
	
	await get_tree().create_timer(0.12).timeout
	
	# Stage 3: Catastrophic breach & fiery overheat
	damage_overlay.texture = tex_dmg3
	ship_base.modulate = Color(2.0, 0.6, 0.2)
	damage_overlay.modulate = Color(2.0, 0.6, 0.2)
	get_tree().call_group("camera", "add_trauma", 0.6)
	
	await get_tree().create_timer(0.12).timeout
	
	# PHASE 2: Catastrophic Breakup & Debris Scatter
	ship_base.hide()
	damage_overlay.hide()
	electric_sparks.emitting = false
	smoke_particles.emitting = false
	
	debris_container.show()
	fire_explosion.restart()
	
	if audio_boom:
		audio_boom.play()
		
	get_tree().call_group("camera", "add_trauma", 0.85)
	
	# Animate flying wreckage fragments
	var debris_tween = create_tween().set_parallel(true)
	
	# Left Wing flies down-left
	debris_tween.tween_property(left_wing, "position", left_wing.position + Vector2(-240, 110), 0.95).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	debris_tween.tween_property(left_wing, "rotation", -7.5, 0.95)
	debris_tween.tween_property(left_wing, "modulate:a", 0.0, 0.95)
	
	# Right Wing flies down-right
	debris_tween.tween_property(right_wing, "position", right_wing.position + Vector2(240, 110), 0.95).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	debris_tween.tween_property(right_wing, "rotation", 7.5, 0.95)
	debris_tween.tween_property(right_wing, "modulate:a", 0.0, 0.95)
	
	# Cockpit canopy hurtles up-left
	debris_tween.tween_property(cockpit, "position", cockpit.position + Vector2(-90, -190), 0.9).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	debris_tween.tween_property(cockpit, "rotation", -4.2, 0.9)
	debris_tween.tween_property(cockpit, "modulate:a", 0.0, 0.9)
	
	# Engine drops straight back with fiery thrust
	debris_tween.tween_property(engine, "position", engine.position + Vector2(20, 260), 1.0).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	debris_tween.tween_property(engine, "rotation", 3.8, 1.0)
	debris_tween.tween_property(engine, "modulate:a", 0.0, 1.0)
	
	# Guns scatter
	debris_tween.tween_property(left_gun, "position", left_gun.position + Vector2(-150, -60), 0.8).set_trans(Tween.TRANS_QUAD)
	debris_tween.tween_property(left_gun, "modulate:a", 0.0, 0.8)
	debris_tween.tween_property(right_gun, "position", right_gun.position + Vector2(150, -60), 0.8).set_trans(Tween.TRANS_QUAD)
	debris_tween.tween_property(right_gun, "modulate:a", 0.0, 0.8)
	
	await debris_tween.finished
	await get_tree().create_timer(0.2).timeout
	
	death_finished.emit()
	queue_free()
