extends CanvasLayer

@onready var chapter_label = $TopContainer/VBoxContainer/TitleRow/ChapterTitle
@onready var epoch_label = $TopContainer/VBoxContainer/TitleRow/EpochLabel
@onready var bpm_label = $TopContainer/VBoxContainer/BiometricsRow/BpmLabel
@onready var bpm_icon = $TopContainer/VBoxContainer/BiometricsRow/BpmIcon
@onready var convergence_bar = $TopContainer/VBoxContainer/ConvergenceWrapper/ProgressBar
@onready var convergence_label = $TopContainer/VBoxContainer/ConvergenceWrapper/ConvergenceVal

@onready var health_container = $PilotStatusPod/VBoxContainer/HealthContainer
@onready var life_icons: Array[TextureRect] = [
	$PilotStatusPod/VBoxContainer/HealthContainer/Life1,
	$PilotStatusPod/VBoxContainer/HealthContainer/Life2,
	$PilotStatusPod/VBoxContainer/HealthContainer/Life3
]
@onready var powerup_container = $PowerupContainer

@onready var boss_container = $BossHealthContainer
@onready var boss_health_bar = $BossHealthContainer/VBoxContainer/BossProgressBar
@onready var boss_name_label = $BossHealthContainer/VBoxContainer/Header/BossName

var life_icon_tex: Texture2D = preload("res://Graphics/PNG/UI/playerLife1_red.png")
var powerup_bar_scene: PackedScene = preload("res://Scenes/powerup_bar.tscn")

var tex_rapid: Texture2D = preload("res://Graphics/PNG/Power-ups/bolt_gold.png")
var tex_spread: Texture2D = preload("res://Graphics/PNG/Power-ups/powerupGreen_bolt.png")
var tex_shield: Texture2D = preload("res://Graphics/PNG/Power-ups/shield_gold.png")
var tex_bomb: Texture2D = preload("res://Graphics/PNG/Power-ups/bold_silver.png")

var bpm_timer: float = 0.0
var is_flatline: bool = false

func _ready():
	add_to_group("ui")
	_ensure_nodes()
	if boss_container:
		boss_container.hide()

func _ensure_nodes():
	if chapter_label == null:
		chapter_label = get_node_or_null("TopContainer/VBoxContainer/TitleRow/ChapterTitle")
		epoch_label = get_node_or_null("TopContainer/VBoxContainer/TitleRow/EpochLabel")
		bpm_label = get_node_or_null("TopContainer/VBoxContainer/BiometricsRow/BpmLabel")
		bpm_icon = get_node_or_null("TopContainer/VBoxContainer/BiometricsRow/BpmIcon")
		convergence_bar = get_node_or_null("TopContainer/VBoxContainer/ConvergenceWrapper/ProgressBar")
		convergence_label = get_node_or_null("TopContainer/VBoxContainer/ConvergenceWrapper/ConvergenceVal")
		
		life_icons = []
		for p in ["Life1", "Life2", "Life3"]:
			var node = get_node_or_null("PilotStatusPod/VBoxContainer/HealthContainer/" + p)
			if node:
				life_icons.append(node)
				
		powerup_container = get_node_or_null("PowerupContainer")
		boss_container = get_node_or_null("BossHealthContainer")
		boss_health_bar = get_node_or_null("BossHealthContainer/VBoxContainer/BossProgressBar")
		boss_name_label = get_node_or_null("BossHealthContainer/VBoxContainer/Header/BossName")

func setup_chapter(chapter_num: int, title: String, epoch: String):
	_ensure_nodes()
	if chapter_label:
		chapter_label.text = "CHAPTER %d: %s" % [chapter_num, title]
	if epoch_label:
		epoch_label.text = "[ %s // MATRIX TRAINING ]" % epoch
	
	if chapter_num >= 3:
		is_flatline = true
		bpm_label.text = "BIOMETRICS: 000 BPM [SIMULATOR OFFLINE]"
		bpm_label.modulate = Color(0.55, 0.7, 0.85, 0.8)
		if bpm_icon:
			bpm_icon.text = "○"
			bpm_icon.modulate = Color(0.5, 0.65, 0.8, 0.7)
	else:
		is_flatline = false
		bpm_label.text = "BIOMETRICS: 140 BPM [STRESSED]"
		bpm_label.modulate = Color(1.0, 0.4, 0.45, 1.0)
		if bpm_icon:
			bpm_icon.text = "♥"
			bpm_icon.modulate = Color(1.0, 0.3, 0.35, 1.0)
		
	set_convergence(0.0)

func _process(delta):
	if not is_flatline:
		bpm_timer += delta
		var pulse = (sin(bpm_timer * 10.0) + 1.0) * 0.5
		var col = Color(1.0, 0.3 + pulse * 0.4, 0.35 + pulse * 0.15, 1.0)
		bpm_label.modulate = col
		if bpm_icon:
			bpm_icon.modulate = col

func set_convergence(pct: float):
	_ensure_nodes()
	if convergence_bar:
		convergence_bar.value = clampf(pct, 0.0, 100.0)
		if convergence_label:
			convergence_label.text = "CONVERGENCE: %.1f%%" % convergence_bar.value

func _set_health(amount: int):
	_ensure_nodes()
	for i in range(life_icons.size()):
		if i < amount:
			life_icons[i].modulate = Color(1.0, 1.0, 1.0, 1.0)
		else:
			# Dimmed holographic outline / lost armor feedback
			life_icons[i].modulate = Color(0.2, 0.25, 0.35, 0.3)

# Boss Health HUD
func show_boss_bar(boss_name: String, max_hp: int):
	boss_name_label.text = boss_name
	boss_health_bar.max_value = max_hp
	boss_health_bar.value = max_hp
	boss_container.show()
	boss_container.modulate.a = 0.0
	var tween = create_tween()
	tween.tween_property(boss_container, "modulate:a", 1.0, 0.5)

func update_boss_health(current: int, max_val: int = -1):
	if max_val > 0:
		boss_health_bar.max_value = max_val
	boss_health_bar.value = current

func hide_boss_bar():
	var tween = create_tween()
	tween.tween_property(boss_container, "modulate:a", 0.0, 0.5)
	tween.tween_callback(boss_container.hide)

# Subway Surfers Powerup Bars
func show_powerup_bar(id: String, title: String, tex: Texture2D, color: Color, duration: float, is_timed: bool = true):
	if not powerup_container:
		return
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
		3:
			show_powerup_bar("rapid", "RAPID FIRE", tex_rapid, Color(1.0, 0.85, 0.15), duration, true)
		4:
			show_powerup_bar("spread", "SPREAD FIRE", tex_spread, Color(0.2, 1.0, 0.4), duration, true)

func _on_shield_updated(active: bool):
	if active:
		show_powerup_bar("shield", "SHIELD", tex_shield, Color(0.25, 0.85, 1.0), 0.0, false)
	else:
		remove_powerup_bar("shield")

func _on_bomb_updated(active: bool):
	if active:
		show_powerup_bar("bomb", "EMP BOMB", tex_bomb, Color(1.0, 0.35, 0.35), 0.0, false)
	else:
		remove_powerup_bar("bomb")
