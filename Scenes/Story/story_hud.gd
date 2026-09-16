extends CanvasLayer

@onready var chapter_label = $TopContainer/VBoxContainer/TitleRow/ChapterTitle
@onready var epoch_label = $TopContainer/VBoxContainer/TitleRow/EpochLabel
@onready var bpm_label = $TopContainer/VBoxContainer/TitleRow/BpmLabel
@onready var bpm_icon = $TopContainer/VBoxContainer/TitleRow/BpmIcon
@onready var convergence_bar = $TopContainer/VBoxContainer/ConvergenceWrapper/ProgressBar
@onready var convergence_label = $TopContainer/VBoxContainer/ConvergenceWrapper/ConvergenceVal

@onready var canopy_reticles = $CanopyReticles
@onready var telemetry_line = $CanopyReticles/TopRight/TelemetryLine

@onready var pilot_status_pod = $PilotStatusPod
@onready var status_value_label = $PilotStatusPod/VBoxContainer/Header/StatusValue
@onready var health_container = $PilotStatusPod/VBoxContainer/HealthContainer
@onready var health_cells: Array[Panel] = [
	$PilotStatusPod/VBoxContainer/HealthContainer/Cell1,
	$PilotStatusPod/VBoxContainer/HealthContainer/Cell2,
	$PilotStatusPod/VBoxContainer/HealthContainer/Cell3
]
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

@onready var credit_label = get_node_or_null("EconomyPod/HBox/CreditItem/CreditValue")
@onready var key_label = get_node_or_null("EconomyPod/HBox/KeyItem/KeyValue")
@onready var sector_pod = get_node_or_null("SectorPod")
@onready var sector_title_label = get_node_or_null("SectorPod/VBox/SectorTitle")
@onready var sector_risk_label = get_node_or_null("SectorPod/VBox/SectorRisk")

var style_cell_full: StyleBoxFlat
var style_cell_caution: StyleBoxFlat
var style_cell_critical: StyleBoxFlat
var style_cell_empty: StyleBoxFlat

func _ready():
	add_to_group("ui")
	_init_styles()
	_ensure_nodes()
	if boss_container:
		boss_container.hide()
	_update_economy_display()
	if not Global.credits_changed.is_connected(_on_credits_changed):
		Global.credits_changed.connect(_on_credits_changed)
	if not Global.keys_changed.is_connected(_on_keys_changed):
		Global.keys_changed.connect(_on_keys_changed)
	if not Global.sector_changed.is_connected(_on_sector_changed):
		Global.sector_changed.connect(_on_sector_changed)
	_update_sector_display(Global.current_sector_id, Global.get_current_sector_data())

func _on_sector_changed(new_sector_id: String, sector_data: Dictionary):
	_update_sector_display(new_sector_id, sector_data)

func _update_sector_display(sector_id: String, data: Dictionary):
	_ensure_nodes()
	if not sector_title_label:
		sector_title_label = get_node_or_null("SectorPod/VBox/SectorTitle")
	if not sector_risk_label:
		sector_risk_label = get_node_or_null("SectorPod/VBox/SectorRisk")
		
	if sector_title_label:
		sector_title_label.text = "%s // %s" % [data.get("code", "SECTOR"), data.get("name", "")]
		var col: Color = data.get("theme_color", Color.CYAN)
		sector_title_label.modulate = col
	if sector_risk_label:
		sector_risk_label.text = "%s // %s" % [data.get("risk_level", ""), data.get("reward_level", "")]
		if sector_id == "void":
			sector_risk_label.modulate = Color(1.0, 0.4, 0.6)
		elif sector_id == "corona":
			sector_risk_label.modulate = Color(1.0, 0.75, 0.3)
		elif sector_id == "cygnus":
			sector_risk_label.modulate = Color(0.4, 1.0, 0.9)
		else:
			sector_risk_label.modulate = Color(0.8, 0.9, 1.0)

func _update_economy_display():
	if not credit_label:
		credit_label = get_node_or_null("EconomyPod/HBox/CreditItem/CreditValue")
	if not key_label:
		key_label = get_node_or_null("EconomyPod/HBox/KeyItem/KeyValue")
	if credit_label:
		credit_label.text = str(Global.credits)
	if key_label:
		key_label.text = str(Global.keys)

func _on_credits_changed(total: int, _delta: int):
	if not credit_label:
		credit_label = get_node_or_null("EconomyPod/HBox/CreditItem/CreditValue")
	if credit_label:
		credit_label.text = str(total)
		var t = create_tween()
		t.tween_property(credit_label, "scale", Vector2(1.25, 1.25), 0.08)
		t.tween_property(credit_label, "scale", Vector2.ONE, 0.12)

func _on_keys_changed(total: int, _delta: int):
	if not key_label:
		key_label = get_node_or_null("EconomyPod/HBox/KeyItem/KeyValue")
	if key_label:
		key_label.text = str(total)
		var t = create_tween()
		t.tween_property(key_label, "scale", Vector2(1.3, 1.3), 0.1)
		t.tween_property(key_label, "scale", Vector2.ONE, 0.15)


func _init_styles():
	style_cell_full = StyleBoxFlat.new()
	style_cell_full.bg_color = Color(0.0, 0.92, 0.95, 0.95)
	style_cell_full.border_color = Color(0.75, 1.0, 1.0, 0.95)
	style_cell_full.set_border_width_all(1)
	style_cell_full.set_corner_radius_all(3)

	style_cell_caution = StyleBoxFlat.new()
	style_cell_caution.bg_color = Color(1.0, 0.72, 0.12, 0.95)
	style_cell_caution.border_color = Color(1.0, 0.9, 0.55, 0.95)
	style_cell_caution.set_border_width_all(1)
	style_cell_caution.set_corner_radius_all(3)

	style_cell_critical = StyleBoxFlat.new()
	style_cell_critical.bg_color = Color(1.0, 0.18, 0.25, 0.95)
	style_cell_critical.border_color = Color(1.0, 0.6, 0.65, 0.95)
	style_cell_critical.set_border_width_all(1)
	style_cell_critical.set_corner_radius_all(3)

	style_cell_empty = StyleBoxFlat.new()
	style_cell_empty.bg_color = Color(0.06, 0.08, 0.13, 0.8)
	style_cell_empty.border_color = Color(0.85, 0.2, 0.25, 0.45)
	style_cell_empty.set_border_width_all(1)
	style_cell_empty.set_corner_radius_all(3)

func _ensure_nodes():
	if chapter_label == null:
		chapter_label = get_node_or_null("TopContainer/VBoxContainer/TitleRow/ChapterTitle")
		epoch_label = get_node_or_null("TopContainer/VBoxContainer/TitleRow/EpochLabel")
		bpm_label = get_node_or_null("TopContainer/VBoxContainer/TitleRow/BpmLabel")
		bpm_icon = get_node_or_null("TopContainer/VBoxContainer/TitleRow/BpmIcon")
		convergence_bar = get_node_or_null("TopContainer/VBoxContainer/ConvergenceWrapper/ProgressBar")
		convergence_label = get_node_or_null("TopContainer/VBoxContainer/ConvergenceWrapper/ConvergenceVal")
		canopy_reticles = get_node_or_null("CanopyReticles")
		telemetry_line = get_node_or_null("CanopyReticles/TopRight/TelemetryLine")
		
		pilot_status_pod = get_node_or_null("PilotStatusPod")
		status_value_label = get_node_or_null("PilotStatusPod/VBoxContainer/Header/StatusValue")
		health_container = get_node_or_null("PilotStatusPod/VBoxContainer/HealthContainer")
		
		health_cells = []
		for p in ["Cell1", "Cell2", "Cell3"]:
			var node = get_node_or_null("PilotStatusPod/VBoxContainer/HealthContainer/" + p)
			if node and node is Panel:
				health_cells.append(node)
				
		powerup_container = get_node_or_null("PowerupContainer")
		top_container = get_node_or_null("TopContainer")
		boss_container = get_node_or_null("BossHealthContainer")
		boss_health_bar = get_node_or_null("BossHealthContainer/VBoxContainer/BossProgressBar")
		boss_name_label = get_node_or_null("BossHealthContainer/VBoxContainer/Header/BossName")
		boss_pct_label = get_node_or_null("BossHealthContainer/VBoxContainer/Header/BossHpPct")

func setup_chapter(chapter_num: int, title: String, epoch: String):
	_ensure_nodes()
	if chapter_label:
		chapter_label.text = "CH. %d: %s" % [chapter_num, title.to_upper()]
	if epoch_label:
		epoch_label.text = "[ %s ]" % epoch
	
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
	
	# Atmospheric canopy reticle breathing pulse
	if canopy_reticles:
		var reticle_alpha = 0.4 + (sin(mystery_time * 2.2) + 1.0) * 0.15
		canopy_reticles.modulate.a = reticle_alpha
		
	# Fluctuating gravitational distortion readout in top right telemetry
	if telemetry_line:
		var flux = 1.042 + sin(mystery_time * 1.8) * 0.038 + cos(mystery_time * 3.4) * 0.015
		telemetry_line.text = "FREQ: 1420.405 MHz • GRAV: %.3f μG" % flux
			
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
		if health_cells.size() > 0 and is_instance_valid(health_cells[0]):
			health_cells[0].modulate = Color(1.0 + hp_pulse * 1.5, 1.0 - hp_pulse * 0.4, 1.0 - hp_pulse * 0.4, 1.0)
		if status_value_label:
			status_value_label.modulate = Color(1.0, 0.15 + hp_pulse * 0.45, 0.2 + hp_pulse * 0.35, 1.0)
	elif health_cells.size() > 0 and is_instance_valid(health_cells[0]):
		health_cells[0].modulate = Color(1.0, 1.0, 1.0, 1.0)

func set_convergence(pct: float):
	_ensure_nodes()
	if convergence_bar:
		convergence_bar.value = clampf(pct, 0.0, 100.0)
		if convergence_label:
			convergence_label.text = "CHRONO-CONVERGENCE: %.1f%%" % convergence_bar.value

func _set_health(amount: int):
	_ensure_nodes()
	if not style_cell_full:
		_init_styles()
		
	var max_hp = Global.get_effective_max_health()
	var prev_health = current_health
	current_health = clampi(amount, 0, max_hp)
	
	if health_container:
		health_cells.clear()
		for child in health_container.get_children():
			if child is Panel:
				health_cells.append(child)
				
		while health_cells.size() < max_hp:
			var new_cell = Panel.new()
			new_cell.custom_minimum_size = Vector2(0, 8)
			new_cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			health_container.add_child(new_cell)
			health_cells.append(new_cell)
			
		for i in range(health_cells.size()):
			health_cells[i].visible = (i < max_hp)

	var pct = int(round(float(current_health) / float(max_hp) * 100.0)) if max_hp > 0 else 0
	if status_value_label:
		if current_health <= 0:
			status_value_label.text = "0% [OFFLINE]"
			status_value_label.modulate = Color(0.6, 0.2, 0.2)
		elif current_health == 1:
			status_value_label.text = "%d%% [CRITICAL]" % pct
			status_value_label.modulate = Color(1.0, 0.2, 0.25)
		elif pct <= 50:
			status_value_label.text = "%d%% [CAUTION]" % pct
			status_value_label.modulate = Color(1.0, 0.75, 0.15)
		elif pct < 100:
			status_value_label.text = "%d%% [OPERATIONAL]" % pct
			status_value_label.modulate = Color(0.3, 0.85, 1.0)
		else:
			status_value_label.text = "100% [OPTIMAL]"
			status_value_label.modulate = Color(0.1, 1.0, 0.75)
				
	for i in range(mini(max_hp, health_cells.size())):
		var cell = health_cells[i]
		if not cell or not cell.visible:
			continue
		if i < current_health:
			if current_health == 1:
				cell.add_theme_stylebox_override("panel", style_cell_critical)
			elif pct <= 50:
				cell.add_theme_stylebox_override("panel", style_cell_caution)
			else:
				cell.add_theme_stylebox_override("panel", style_cell_full)
		else:
			cell.add_theme_stylebox_override("panel", style_cell_empty)
			
	if current_health < prev_health:
		for i in range(mini(current_health, health_cells.size())):
			var cell = health_cells[i]
			if cell and cell.visible:
				cell.modulate = Color(3.5, 3.5, 3.5, 1.0)
				var tw = create_tween()
				tw.tween_property(cell, "modulate", Color.WHITE, 0.18)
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
