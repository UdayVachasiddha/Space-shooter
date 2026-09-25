extends Node2D

@export var target_player: Node2D = null
@export var delay_frames: int = 11 # ~0.18s historical delay

@onready var sprite: Sprite2D = $HoloSprite
@onready var thruster_plume: CPUParticles2D = $GhostThruster
@onready var data_particles: CPUParticles2D = $MatrixDataParticles

var history_buffer: Array[Dictionary] = []
var desync_tween: Tween = null
var holo_material: ShaderMaterial = null

func _ready():
	z_index = 2 # Render directly under the physical player ship (player is z=5)
	if sprite and sprite.material is ShaderMaterial:
		holo_material = sprite.material
		holo_material.set_shader_parameter("desync_amount", 0.0)
		
	# Match player ship texture
	if target_player and target_player.has_node("PlayerImage"):
		var p_tex = target_player.get_node("PlayerImage").texture
		if p_tex and sprite:
			sprite.texture = p_tex
	elif sprite and not sprite.texture:
		sprite.texture = preload("res://Graphics/PNG/playerShip1_red.png")

func _process(_delta: float):
	if not target_player or not is_instance_valid(target_player):
		visible = false
		return
		
	# Sync texture in case player ship changed
	if target_player.has_node("PlayerImage"):
		var current_p_tex = target_player.get_node("PlayerImage").texture
		if sprite and sprite.texture != current_p_tex and current_p_tex != null:
			sprite.texture = current_p_tex
	
	# Record current snapshot of player state
	var p_rot = 0.0
	if target_player.has_node("PlayerImage"):
		p_rot = target_player.get_node("PlayerImage").rotation
		
	var snapshot = {
		"pos": target_player.global_position,
		"rot": p_rot,
		"scale": target_player.scale,
		"visible": target_player.visible
	}
	history_buffer.push_back(snapshot)
	
	# Apply delayed snapshot once buffer reaches target delay
	if history_buffer.size() > delay_frames:
		var delayed_state = history_buffer.pop_front()
		global_position = delayed_state["pos"]
		if sprite:
			sprite.rotation = delayed_state["rot"]
			sprite.scale = delayed_state["scale"]
		visible = delayed_state["visible"]
	else:
		# Initial priming
		global_position = target_player.global_position
		visible = false

func glitch_desync(intensity: float = 0.9, duration: float = 0.45):
	if not holo_material:
		if sprite and sprite.material is ShaderMaterial:
			holo_material = sprite.material
			
	if holo_material:
		if desync_tween and desync_tween.is_valid():
			desync_tween.kill()
		desync_tween = create_tween()
		holo_material.set_shader_parameter("desync_amount", intensity)
		desync_tween.tween_method(func(val: float):
			if holo_material:
				holo_material.set_shader_parameter("desync_amount", val)
		, intensity, 0.0, duration).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		
	# Emit glitch data particle burst
	if data_particles:
		data_particles.restart()
		data_particles.emitting = true
