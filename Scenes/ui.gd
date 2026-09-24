extends CanvasLayer

@onready var score_label = $ScorePod/VBoxContainer/Label
@onready var canopy_reticles = $CanopyReticles
@onready var pilot_status_pod = $PilotStatusPod
@onready var health_bar: ProgressBar = get_node_or_null("PilotStatusPod/VBoxContainer/HealthBar")
@onready var powerup_container = $PowerupContainer

var time_elapsed: int = 0
var mystery_time: float = 0.0
var critical_pulse_timer: float = 0.0
var current_health: float = 100.0
var hull_pct_label: Label = null

var style_health_fill: StyleBoxFlat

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
	if score_label == null:
		score_label = get_node_or_null("ScorePod/VBoxContainer/Label")
		canopy_reticles = get_node_or_null("CanopyReticles")
		pilot_status_pod = get_node_or_null("PilotStatusPod")
		health_bar = get_node_or_null("PilotStatusPod/VBoxContainer/HealthBar")
		hull_pct_label = get_node_or_null("PilotStatusPod/VBoxContainer/Header/HullPctLabel")
		powerup_container = get_node_or_null("PowerupContainer")

@onready var credit_label = get_node_or_null("EconomyPod/HBox/CreditItem/CreditValue")
@onready var key_label = get_node_or_null("EconomyPod/HBox/KeyItem/KeyValue")
@onready var sector_pod = get_node_or_null("SectorPod")
@onready var sector_title_label = get_node_or_null("SectorPod/VBox/SectorTitle")
@onready var sector_risk_label = get_node_or_null("SectorPod/VBox/SectorRisk")
@onready var warp_banner = get_node_or_null("WarpBanner")
@onready var warp_header_label = get_node_or_null("WarpBanner/Panel/VBox/HeaderLabel")
@onready var warp_dest_label = get_node_or_null("WarpBanner/Panel/VBox/DestLabel")
@onready var warp_detail_label = get_node_or_null("WarpBanner/Panel/VBox/DetailLabel")

func _ready():
	add_to_group('ui')
	_init_styles()
	_ensure_nodes()
	Global.score = 0
	_update_score(Global.score)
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

func show_warp_announcement(dest_sector_id: String):
	_ensure_nodes()
	if not warp_banner:
		warp_banner = get_node_or_null("WarpBanner")
	if not warp_banner:
		return
	if not warp_header_label:
		warp_header_label = get_node_or_null("WarpBanner/Panel/VBox/HeaderLabel")
	if not warp_dest_label:
		warp_dest_label = get_node_or_null("WarpBanner/Panel/VBox/DestLabel")
	if not warp_detail_label:
		warp_detail_label = get_node_or_null("WarpBanner/Panel/VBox/DetailLabel")
		
	var data = SectorData.get_sector(dest_sector_id)
	var theme_col: Color = data.get("theme_color", Color.CYAN)
	if warp_header_label:
		warp_header_label.modulate = theme_col
	if warp_dest_label:
		warp_dest_label.text = "WARP TO: %s // %s" % [data.get("code", "SECTOR"), data.get("name", "")]
	if warp_detail_label:
		warp_detail_label.text = "%s  |  %s\n%s" % [
			data.get("risk_level", ""),
			data.get("reward_level", ""),
			data.get("modifier_desc", "")
		]
	warp_banner.visible = true
	warp_banner.modulate.a = 0.0
	warp_banner.position.y = -60.0
	
	var t = create_tween()
	t.tween_property(warp_banner, "position:y", 75.0, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.parallel().tween_property(warp_banner, "modulate:a", 1.0, 0.25)
	t.tween_interval(2.2)
	t.tween_property(warp_banner, "position:y", -60.0, 0.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.parallel().tween_property(warp_banner, "modulate:a", 0.0, 0.3)
	t.tween_callback(func():
		warp_banner.visible = false
	)

func show_wormhole_detected_alert(dest_sector_id: String):
	_ensure_nodes()
	if not warp_banner:
		warp_banner = get_node_or_null("WarpBanner")
	if not warp_banner:
		return
	if not warp_header_label:
		warp_header_label = get_node_or_null("WarpBanner/Panel/VBox/HeaderLabel")
	if not warp_dest_label:
		warp_dest_label = get_node_or_null("WarpBanner/Panel/VBox/DestLabel")
	if not warp_detail_label:
		warp_detail_label = get_node_or_null("WarpBanner/Panel/VBox/DetailLabel")
		
	var data = SectorData.get_sector(dest_sector_id)
	var theme_col: Color = data.get("theme_color", Color.CYAN)
	if warp_header_label:
		warp_header_label.text = "⚠️ ANOMALOUS WORMHOLE DETECTED INBOUND ⚠️"
		warp_header_label.modulate = Color(1.0, 0.85, 0.2)
	if warp_dest_label:
		warp_dest_label.text = "GATEWAY: %s // %s" % [data.get("code", "SECTOR"), data.get("name", "")]
		warp_dest_label.modulate = theme_col
	if warp_detail_label:
		warp_detail_label.text = "FLY INTO VORTEX TO WARP  |  STEER CLEAR TO REMAIN IN SECTOR"
		warp_detail_label.modulate = Color(0.9, 0.95, 1.0)
		
	warp_banner.visible = true
	warp_banner.modulate.a = 0.0
	warp_banner.position.y = -60.0
	
	var t = create_tween()
	t.tween_property(warp_banner, "position:y", 75.0, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.parallel().tween_property(warp_banner, "modulate:a", 1.0, 0.25)
	t.tween_interval(3.2)
	t.tween_property(warp_banner, "position:y", -60.0, 0.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.parallel().tween_property(warp_banner, "modulate:a", 0.0, 0.3)
	t.tween_callback(func():
		warp_banner.visible = false
	)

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


func _process(delta):
	mystery_time += delta
	if canopy_reticles:
		var reticle_alpha = 0.4 + (sin(mystery_time * 2.2) + 1.0) * 0.15
		canopy_reticles.modulate.a = reticle_alpha

	# Critical health pulse (<= 30.0% Hull)
	if current_health <= 30.0 and current_health > 0.0:
		critical_pulse_timer += delta
		var hp_pulse = (sin(critical_pulse_timer * 8.5) + 1.0) * 0.5
		if health_bar:
			health_bar.modulate = Color(1.0 + hp_pulse * 0.8, 1.0 - hp_pulse * 0.4, 1.0 - hp_pulse * 0.4, 1.0)
	elif health_bar:
		health_bar.modulate = Color(1.0, 1.0, 1.0, 1.0)

func _set_health(amount: Variant):
	_ensure_nodes()
	if not style_health_fill:
		_init_styles()
	if not hull_pct_label:
		hull_pct_label = get_node_or_null("PilotStatusPod/VBoxContainer/Header/HullPctLabel")
		
	var max_hp = Global.get_effective_max_health()
	var prev_health = current_health
	current_health = clampf(float(amount), 0.0, max_hp)
	var hp_pct = (current_health / maxf(1.0, max_hp)) * 100.0
	
	if hull_pct_label:
		hull_pct_label.text = "%d%%" % int(round(hp_pct))
		if hp_pct <= 30.0:
			hull_pct_label.modulate = Color(1.0, 0.25, 0.25)
		elif hp_pct <= 55.0:
			hull_pct_label.modulate = Color(1.0, 0.75, 0.2)
		else:
			hull_pct_label.modulate = Color(0.3, 0.9, 1.0)
			
	if health_bar:
		health_bar.max_value = float(max_hp)
		var tw = create_tween()
		tw.tween_property(health_bar, "value", float(current_health), 0.25).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		
	if style_health_fill:
		if hp_pct > 55.0:
			style_health_fill.bg_color = Color(1.0, 1.0, 1.0, 0.95)
		elif hp_pct <= 30.0:
			style_health_fill.bg_color = Color(1.0, 0.2, 0.25, 0.95)
		else:
			style_health_fill.bg_color = Color(1.0, 0.72, 0.15, 0.95)
			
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

var tex_rapid: Texture2D = preload("res://Graphics/PNG/Powerups/rapid_icon.png")
var tex_spread: Texture2D = preload("res://Graphics/PNG/Powerups/spread_icon.png")
var tex_shield: Texture2D = preload("res://Graphics/PNG/Powerups/shield_icon.png")
var tex_bomb: Texture2D = preload("res://Graphics/PNG/Powerups/bomb_icon.png")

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
