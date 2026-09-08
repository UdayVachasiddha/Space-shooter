extends CanvasLayer

@onready var chapter_label = $TopContainer/VBoxContainer/TitleRow/ChapterTitle
@onready var epoch_label = $TopContainer/VBoxContainer/TitleRow/EpochLabel
@onready var wave_icon = $TopContainer/VBoxContainer/AnomalyRow/WaveIcon
@onready var freq_label = $TopContainer/VBoxContainer/AnomalyRow/FreqLabel
@onready var grav_flux_label = $TopContainer/VBoxContainer/AnomalyRow/GravFluxLabel

@onready var bpm_label = $TopContainer/VBoxContainer/BiometricsRow/BpmLabel
@onready var bpm_icon = $TopContainer/VBoxContainer/BiometricsRow/BpmIcon
@onready var convergence_bar = $TopContainer/VBoxContainer/ConvergenceWrapper/ProgressBar
@onready var convergence_label = $TopContainer/VBoxContainer/ConvergenceWrapper/ConvergenceVal

@onready var canopy_reticles = $CanopyReticles
@onready var health_container = $PilotStatusPod/VBoxContainer/HealthContainer
@onready var life_icons: Array[TextureRect] = [
	$PilotStatusPod/VBoxContainer/HealthContainer/Life1,
	$PilotStatusPod/VBoxContainer/HealthContainer/Life2,
	$PilotStatusPod/VBoxContainer/HealthContainer/Life3
]
@onready var powerup_container = $PowerupContainer

@onready var top_container = $TopContainer
@onready var boss_container = $BossHealthContainer
@onready var boss_health_bar = $BossHealthContainer/VBoxContainer/BossProgressBar
@onready var boss_name_label = $BossHealthContainer/VBoxContainer/Header/BossName
@onready var boss_pct_label = $BossHealthContainer/VBoxContainer/Header/BossHpPct

var life_icon_tex: Texture2D = preload("res://Graphics/PNG/UI/playerLife1_red.png")
var powerup_bar_scene: PackedScene = preload("res://Scenes/powerup_bar.tscn")

var tex_rapid: Texture2D = preload("res://Graphics/PNG/Power-ups/bolt_gold.png")
var tex_spread: Texture2D = preload("res://Graphics/PNG/Power-ups/powerupGreen_bolt.png")
var tex_shield: Texture2D = preload("res://Graphics/PNG/Power-ups/shield_gold.png")
var tex_bomb: Texture2D = preload("res://Graphics/PNG/Power-ups/bold_silver.png")

var mystery_time: float = 0.0
var bpm_timer: float = 0.0
var is_flatline: bool = false
var wave_frames: Array[String] = ["∿∿∿", "≋≋≋", "∿≋∿", "≋∿≋"]
var wave_index: int = 0
var wave_timer: float = 0.0

func _ready():
	add_to_group("ui")
	_ensure_nodes()
	if boss_container:
		boss_container.hide()

func _ensure_nodes():
	if chapter_label == null:
		chapter_label = get_node_or_null("TopContainer/VBoxContainer/TitleRow/ChapterTitle")
		epoch_label = get_node_or_null("TopContainer/VBoxContainer/TitleRow/EpochLabel")
		wave_icon = get_node_or_null("TopContainer/VBoxContainer/AnomalyRow/WaveIcon")
		freq_label = get_node_or_null("TopContainer/VBoxContainer/AnomalyRow/FreqLabel")
		grav_flux_label = get_node_or_null("TopContainer/VBoxContainer/AnomalyRow/GravFluxLabel")
		bpm_label = get_node_or_null("TopContainer/VBoxContainer/BiometricsRow/BpmLabel")
		bpm_icon = get_node_or_null("TopContainer/VBoxContainer/BiometricsRow/BpmIcon")
		convergence_bar = get_node_or_null("TopContainer/VBoxContainer/ConvergenceWrapper/ProgressBar")
		convergence_label = get_node_or_null("TopContainer/VBoxContainer/ConvergenceWrapper/ConvergenceVal")
		canopy_reticles = get_node_or_null("CanopyReticles")
		
		life_icons = []
		for p in ["Life1", "Life2", "Life3"]:
			var node = get_node_or_null("PilotStatusPod/VBoxContainer/HealthContainer/" + p)
			if node:
				life_icons.append(node)
				
		powerup_container = get_node_or_null("PowerupContainer")
		top_container = get_node_or_null("TopContainer")
		boss_container = get_node_or_null("BossHealthContainer")
		boss_health_bar = get_node_or_null("BossHealthContainer/VBoxContainer/BossProgressBar")
		boss_name_label = get_node_or_null("BossHealthContainer/VBoxContainer/Header/BossName")
		boss_pct_label = get_node_or_null("BossHealthContainer/VBoxContainer/Header/BossHpPct")

func setup_chapter(chapter_num: int, title: String, epoch: String):
	_ensure_nodes()
	if chapter_label:
		chapter_label.text = "CHAPTER %d: %s" % [chapter_num, title]
	if epoch_label:
		epoch_label.text = "[ %s // VOID RECON ]" % epoch
	
	if chapter_num >= 4:
		set_flatline_state(true)
	elif chapter_num == 3:
		# Chapter 3 begins with severe physiological stress and telemetry desync before the revelation
		is_flatline = false
		if bpm_label:
			bpm_label.text = "BIOMETRICS: 168 BPM [ARRHYTHMIA / SENSOR DESYNC]"
			bpm_label.modulate = Color(1.0, 0.3, 0.3, 1.0)
		if bpm_icon:
			bpm_icon.text = "♥"
			bpm_icon.modulate = Color(1.0, 0.2, 0.2, 1.0)
	else:
		set_flatline_state(false)
		
	set_convergence(0.0)

func set_flatline_state(flatline: bool):
	_ensure_nodes()
	is_flatline = flatline
	if is_flatline:
		if bpm_label:
			bpm_label.text = "NEURAL PARITY: 000 BPM [SIMULATION ECHO]"
			bpm_label.modulate = Color(0.5, 0.7, 0.85, 0.8)
		if bpm_icon:
			bpm_icon.text = "○"
			bpm_icon.modulate = Color(0.45, 0.65, 0.8, 0.7)
	else:
		if bpm_label:
			bpm_label.text = "NEURAL COHERENCE: 140 BPM [STRESSED]"
			bpm_label.modulate = Color(1.0, 0.45, 0.45, 1.0)
		if bpm_icon:
			bpm_icon.text = "♥"
			bpm_icon.modulate = Color(1.0, 0.35, 0.4, 1.0)

func _process(delta):
	mystery_time += delta
	
	# Atmospheric canopy reticle breathing pulse
	if canopy_reticles:
		var reticle_alpha = 0.4 + (sin(mystery_time * 2.2) + 1.0) * 0.15
		canopy_reticles.modulate.a = reticle_alpha
		
	# Fluctuating gravitational distortion readout
	if grav_flux_label:
		var flux = 1.042 + sin(mystery_time * 1.8) * 0.038 + cos(mystery_time * 3.4) * 0.015
		grav_flux_label.text = "GRAV-FLUX: %.3f μG" % flux
		
	# Oscilloscope signal waveform animation
	wave_timer += delta
	if wave_timer >= 0.18:
		wave_timer = 0.0
		wave_index = (wave_index + 1) % wave_frames.size()
		if wave_icon:
			wave_icon.text = wave_frames[wave_index]
			
	# Neural heartbeat coherence animation
	if not is_flatline:
		bpm_timer += delta
		var pulse = (sin(bpm_timer * 9.5) + 1.0) * 0.5
		var col = Color(1.0, 0.35 + pulse * 0.35, 0.4 + pulse * 0.2, 1.0)
		if bpm_label:
			bpm_label.modulate = col
		if bpm_icon:
			bpm_icon.modulate = col

func set_convergence(pct: float):
	_ensure_nodes()
	if convergence_bar:
		convergence_bar.value = clampf(pct, 0.0, 100.0)
		if convergence_label:
			convergence_label.text = "CHRONO-CONVERGENCE: %.1f%%" % convergence_bar.value

func _set_health(amount: int):
	_ensure_nodes()
	for i in range(life_icons.size()):
		if i < amount:
			life_icons[i].modulate = Color(1.0, 1.0, 1.0, 1.0)
		else:
			# Lost armor cell - dimmed holographic outline
			life_icons[i].modulate = Color(0.2, 0.28, 0.45, 0.35)

# Boss Health HUD
func show_boss_bar(boss_name: String, max_hp: int):
	_ensure_nodes()
	if boss_name_label:
		boss_name_label.text = boss_name
	if boss_health_bar:
		boss_health_bar.max_value = max_hp
		boss_health_bar.value = max_hp
	if boss_pct_label:
		boss_pct_label.text = "100%"
		
	# Smoothly fade out TopContainer during boss battle so it never obscures the Sovereign Leviathan
	if top_container:
		var top_tween = create_tween()
		top_tween.tween_property(top_container, "modulate:a", 0.0, 0.35)
		top_tween.tween_callback(top_container.hide)
		
	if boss_container:
		boss_container.show()
		boss_container.modulate.a = 0.0
		var tween = create_tween()
		tween.tween_property(boss_container, "modulate:a", 1.0, 0.5)

func update_boss_health(current: int, max_val: int = -1):
	_ensure_nodes()
	if boss_health_bar:
		if max_val > 0:
			boss_health_bar.max_value = max_val
		boss_health_bar.value = current
	if boss_pct_label and boss_health_bar and boss_health_bar.max_value > 0:
		var pct = int((float(current) / float(boss_health_bar.max_value)) * 100.0)
		boss_pct_label.text = "%d%%" % clampi(pct, 0, 100)

func hide_boss_bar():
	_ensure_nodes()
	if boss_container:
		var tween = create_tween()
		tween.tween_property(boss_container, "modulate:a", 0.0, 0.4)
		tween.tween_callback(boss_container.hide)
	# Restore TopContainer when boss is cleared
	if top_container:
		top_container.show()
		var top_tween = create_tween()
		top_tween.tween_property(top_container, "modulate:a", 1.0, 0.5)

# Subway Surfers Style Powerup Bars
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
