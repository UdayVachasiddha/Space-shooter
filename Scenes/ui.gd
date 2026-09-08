extends CanvasLayer

@onready var score_label = $ScorePod/VBoxContainer/Label
@onready var canopy_reticles = $CanopyReticles
@onready var life_icons: Array[TextureRect] = [
	$PilotStatusPod/VBoxContainer/HealthContainer/Life1,
	$PilotStatusPod/VBoxContainer/HealthContainer/Life2,
	$PilotStatusPod/VBoxContainer/HealthContainer/Life3
]
@onready var powerup_container = $PowerupContainer

var time_elapsed: int = 0
var mystery_time: float = 0.0

func _ensure_nodes():
	if score_label == null:
		score_label = get_node_or_null("ScorePod/VBoxContainer/Label")
		canopy_reticles = get_node_or_null("CanopyReticles")
		life_icons = []
		for p in ["Life1", "Life2", "Life3"]:
			var node = get_node_or_null("PilotStatusPod/VBoxContainer/HealthContainer/" + p)
			if node:
				life_icons.append(node)
		powerup_container = get_node_or_null("PowerupContainer")

func _ready():
	add_to_group('ui')
	_ensure_nodes()
	Global.score = 0
	_update_score(Global.score)

func _process(delta):
	mystery_time += delta
	if canopy_reticles:
		var reticle_alpha = 0.4 + (sin(mystery_time * 2.2) + 1.0) * 0.15
		canopy_reticles.modulate.a = reticle_alpha

func _set_health(amount: int):
	_ensure_nodes()
	for i in range(life_icons.size()):
		if i < amount:
			life_icons[i].modulate = Color(1.0, 1.0, 1.0, 1.0)
		else:
			# Lost armor cell - dimmed holographic outline
			life_icons[i].modulate = Color(0.2, 0.28, 0.45, 0.35)

func _update_score(amount: int):
	_ensure_nodes()
	if score_label:
		score_label.text = str(amount)

func _on_score_timer_timeout():
	time_elapsed += 1
	Global.score += 2
	_update_score(Global.score)

# --- Powerup Timer Bars (Subway Surfers Style) ---
var powerup_bar_scene: PackedScene = preload("res://Scenes/powerup_bar.tscn")

var tex_rapid: Texture2D = preload("res://Graphics/PNG/Power-ups/bolt_gold.png")
var tex_spread: Texture2D = preload("res://Graphics/PNG/Power-ups/powerupGreen_bolt.png")
var tex_shield: Texture2D = preload("res://Graphics/PNG/Power-ups/shield_gold.png")
var tex_bomb: Texture2D = preload("res://Graphics/PNG/Power-ups/bold_silver.png")

func show_powerup_bar(id: String, title: String, tex: Texture2D, color: Color, duration: float, is_timed: bool = true):
	if not powerup_container:
		return
		
	# If already active, refresh duration
	for child in powerup_container.get_children():
		if child.powerup_id == id:
			child.refresh(duration)
			return
			
	var bar = powerup_bar_scene.instantiate()
	powerup_container.add_child(bar)
	bar.setup(id, title, tex, color, duration, is_timed)

func remove_powerup_bar(id: String):
	if not powerup_container:
		return
	for child in powerup_container.get_children():
		if child.powerup_id == id:
			child.finish()

func _on_powerup_activated(type: int, duration: float):
	match type:
		3: # RAPID FIRE
			show_powerup_bar("rapid", "TEMPORAL ACCELERATOR", tex_rapid, Color(1.0, 0.8, 0.2), duration, true)
		4: # SPREAD FIRE
			show_powerup_bar("spread", "DIMENSIONAL SCATTER", tex_spread, Color(0.15, 0.95, 0.6), duration, true)

func _on_shield_updated(active: bool):
	if active:
		show_powerup_bar("shield", "VOID HARMONIC SHIELD", tex_shield, Color(0.25, 0.85, 1.0), 0.0, false)
	else:
		remove_powerup_bar("shield")

func _on_bomb_updated(active: bool):
	if active:
		show_powerup_bar("bomb", "SINGULARITY CHARGE", tex_bomb, Color(1.0, 0.25, 0.4), 0.0, false)
	else:
		remove_powerup_bar("bomb")
