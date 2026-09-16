extends CanvasLayer

@onready var chapter_label = $TopContainer/VBoxContainer/TitleRow/ChapterTitle
@onready var convergence_bar = $TopContainer/VBoxContainer/ConvergenceWrapper/ProgressBar

@onready var bpm_pod = $BpmPod
@onready var bpm_label = $BpmPod/HBoxContainer/BpmLabel
@onready var bpm_icon = $BpmPod/HBoxContainer/BpmIcon

@onready var pilot_status_pod = $PilotStatusPod
@onready var health_bar: ProgressBar = $PilotStatusPod/VBoxContainer/HealthBar
@onready var powerup_container = $PowerupContainer

@onready var top_container = $TopContainer
@onready var boss_container = $BossHealthContainer
@onready var boss_health_bar = $BossHealthContainer/VBoxContainer/BossProgressBar
@onready var boss_name_label = $BossHealthContainer/VBoxContainer/Header/BossName
@onready var boss_pct_label = $BossHealthContainer/VBoxContainer/Header/BossHpPct

var powerup_bar_scene: PackedScene = preload("res://Scenes/powerup_bar.tscn")

var tex_rapid: Texture2D = preload("res://Graphics/PNG/Powerups/rapid_icon.png")
var tex_spread: Texture2D = preload("res://Graphics/PNG/Powerups/spread_icon.png")
var tex_shield: Texture2D = preload("res://Graphics/PNG/Powerups/shield_icon.png")
var tex_bomb: Texture2D = preload("res://Graphics/PNG/Powerups/bomb_icon.png")

var mystery_time: float = 0.0
var bpm_timer: float = 0.0
var critical_pulse_timer: float = 0.0
var is_flatline: bool = false
var current_health: int = 3

var style_health_fill: StyleBoxFlat

func _ready():
	add_to_group("ui")
	_init_styles()
	_ensure_nodes()
	if boss_container:
		boss_container.hide()

func _init_styles():
	if health_bar:
		var base_fill = health_bar.get_theme_stylebox("fill")
		if base_fill and base_fill is StyleBoxFlat:
			style_health_fill = base_fill.duplicate()
		else:
			style_health_fill = StyleBoxFlat.new()
			style_health_fill.set_corner_radius_all(3)
		health_bar.add_theme_stylebox_override("fill", style_health_fill)

func _ensure_nodes():
	if chapter_label == null:
		chapter_label = get_node_or_null("TopContainer/VBoxContainer/TitleRow/ChapterTitle")
		convergence_bar = get_node_or_null("TopContainer/VBoxContainer/ConvergenceWrapper/ProgressBar")
		bpm_pod = get_node_or_null("BpmPod")
		bpm_label = get_node_or_null("BpmPod/HBoxContainer/BpmLabel")
		bpm_icon = get_node_or_null("BpmPod/HBoxContainer/BpmIcon")
		
		pilot_status_pod = get_node_or_null("PilotStatusPod")
		health_bar = get_node_or_null("PilotStatusPod/VBoxContainer/HealthBar")
				
		powerup_container = get_node_or_null("PowerupContainer")
		top_container = get_node_or_null("TopContainer")
		boss_container = get_node_or_null("BossHealthContainer")
		boss_health_bar = get_node_or_null("BossHealthContainer/VBoxContainer/BossProgressBar")
		boss_name_label = get_node_or_null("BossHealthContainer/VBoxContainer/Header/BossName")
		boss_pct_label = get_node_or_null("BossHealthContainer/VBoxContainer/Header/BossHpPct")

func setup_chapter(chapter_num: int, title: String, _epoch: String = ""):
	_ensure_nodes()
	if chapter_label:
		chapter_label.text = "CH. %d: %s" % [chapter_num, title.to_upper()]
	
	if chapter_num >= 4:
		set_flatline_state(true)
	elif chapter_num == 3:
		# Chapter 3 begins with severe physiological stress and telemetry desync before the revelation
		is_flatline = false
		if bpm_label:
			bpm_label.text = "168 BPM [ARRHYTHMIA]"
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
			bpm_label.text = "000 BPM [FLATLINE]"
			bpm_label.modulate = Color(0.5, 0.7, 0.85, 0.8)
		if bpm_icon:
			bpm_icon.text = "○"
			bpm_icon.modulate = Color(0.45, 0.65, 0.8, 0.7)
	else:
		if bpm_label:
			bpm_label.text = "140 BPM"
			bpm_label.modulate = Color(1.0, 0.45, 0.45, 1.0)
		if bpm_icon:
			bpm_icon.text = "♥"
			bpm_icon.modulate = Color(1.0, 0.35, 0.4, 1.0)

func _process(delta):
	mystery_time += delta
	
	# Neural heartbeat coherence animation
	if not is_flatline:
		bpm_timer += delta
		var pulse = (sin(bpm_timer * 9.5) + 1.0) * 0.5
		var col = Color(1.0, 0.35 + pulse * 0.35, 0.4 + pulse * 0.2, 1.0)
		if bpm_label:
			bpm_label.modulate = col
		if bpm_icon:
			bpm_icon.modulate = col

	# Critical health emergency pulse (1 HP)
	if current_health == 1:
		critical_pulse_timer += delta
		var hp_pulse = (sin(critical_pulse_timer * 8.5) + 1.0) * 0.5
		if health_bar:
			health_bar.modulate = Color(1.0 + hp_pulse * 0.8, 1.0 - hp_pulse * 0.4, 1.0 - hp_pulse * 0.4, 1.0)
	elif health_bar:
		health_bar.modulate = Color(1.0, 1.0, 1.0, 1.0)

func set_convergence(pct: float):
	_ensure_nodes()
	if convergence_bar:
		convergence_bar.value = clampf(pct, 0.0, 100.0)

func _set_health(amount: int):
	_ensure_nodes()
	if not style_health_fill:
		_init_styles()
		
	var prev_health = current_health
	current_health = clampi(amount, 0, 3)
	
	if health_bar:
		var tw = create_tween()
		tw.tween_property(health_bar, "value", float(current_health), 0.25).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	
	if style_health_fill:
		match current_health:
			3:
				style_health_fill.bg_color = Color(1.0, 1.0, 1.0, 0.95)
			2:
				style_health_fill.bg_color = Color(1.0, 0.72, 0.15, 0.95)
			1:
				style_health_fill.bg_color = Color(1.0, 0.2, 0.25, 0.95)
			_:
				style_health_fill.bg_color = Color(0.3, 0.1, 0.12, 0.5)
				
	# Damage impact feedback: white flash and pod shake
	if current_health < prev_health:
		if health_bar:
			health_bar.modulate = Color(3.0, 3.0, 3.0, 1.0)
			var tw_flash = create_tween()
			tw_flash.tween_property(health_bar, "modulate", Color(1.0, 1.0, 1.0, 1.0), 0.2)
		if pilot_status_pod:
			var orig_pos = pilot_status_pod.position
			var tw_shake = create_tween()
			tw_shake.tween_property(pilot_status_pod, "position:x", orig_pos.x + 4.0, 0.04)
			tw_shake.tween_property(pilot_status_pod, "position:x", orig_pos.x - 3.0, 0.04)
			tw_shake.tween_property(pilot_status_pod, "position:x", orig_pos.x, 0.04)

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
