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
	if new_sector_id == "ghost":
		_apply_phantom_light_theme()
	else:
		_restore_default_theme()

var _original_ui_colors: Dictionary = {}
var _is_light_theme: bool = false
var _ui_sketch_shader: Shader = null

func _get_ui_sketch_shader() -> Shader:
	if _ui_sketch_shader == null:
		_ui_sketch_shader = Shader.new()
		_ui_sketch_shader.code = """
shader_type canvas_item;
void fragment() {
	vec4 col = texture(TEXTURE, UV);
	if (col.a == 0.0) {
		COLOR = col;
	} else {
		float gray = dot(col.rgb, vec3(0.299, 0.587, 0.114));
		if (gray > 0.4) {
			COLOR = vec4(0.0, 0.0, 0.0, col.a);
		} else {
			COLOR = vec4(1.0, 1.0, 1.0, col.a);
		}
	}
}
"""
	return _ui_sketch_shader

func _apply_phantom_light_theme():
	if _is_light_theme: return
	_is_light_theme = true
	_original_ui_colors.clear()
	_apply_light_theme_recursive(self)

func _apply_light_theme_recursive(node: Node):
	if node is Label:
		_original_ui_colors[node] = {"modulate": node.modulate}
		node.add_theme_color_override("font_color", Color.BLACK)
		node.add_theme_color_override("font_outline_color", Color.WHITE)
		node.modulate = Color.WHITE
	elif node is Panel or node is PanelContainer:
		var sb = StyleBoxFlat.new()
		sb.bg_color = Color(0.95, 0.95, 0.95, 0.95)
		sb.border_width_bottom = 2
		sb.border_width_top = 2
		sb.border_width_left = 2
		sb.border_width_right = 2
		sb.border_color = Color.BLACK
		node.add_theme_stylebox_override("panel", sb)
	elif node is TextureRect or node is Sprite2D:
		if not _original_ui_colors.has(node):
			_original_ui_colors[node] = {"material": node.material, "modulate": node.modulate}
		var mat = ShaderMaterial.new()
		mat.shader = _get_ui_sketch_shader()
		node.material = mat
		node.modulate = Color.WHITE
	elif node is ProgressBar:
		if not _original_ui_colors.has(node):
			var data = {"modulate": node.modulate, "bg": null, "fill": null}
			if node.has_theme_stylebox_override("background"):
				data["bg"] = node.get_theme_stylebox("background")
			if node.has_theme_stylebox_override("fill"):
				data["fill"] = node.get_theme_stylebox("fill")
			_original_ui_colors[node] = data
		var sb_bg = StyleBoxFlat.new()
		sb_bg.bg_color = Color.WHITE
		sb_bg.border_width_bottom = 2
		sb_bg.border_width_top = 2
		sb_bg.border_width_left = 2
		sb_bg.border_width_right = 2
		sb_bg.border_color = Color.BLACK
		node.add_theme_stylebox_override("background", sb_bg)
		var sb_fill = StyleBoxFlat.new()
		sb_fill.bg_color = Color.BLACK
		node.add_theme_stylebox_override("fill", sb_fill)
		node.modulate = Color.WHITE
		
	for child in node.get_children():
		_apply_light_theme_recursive(child)

func _restore_default_theme():
	if not _is_light_theme: return
	_is_light_theme = false
	for node in _original_ui_colors:
		if is_instance_valid(node):
			var data = _original_ui_colors[node]
			if data.has("modulate"):
				node.modulate = data["modulate"]
			if data.has("material"):
				node.material = data["material"]
			if data.has("bg"):
				if data["bg"] != null:
					node.add_theme_stylebox_override("background", data["bg"])
				else:
					node.remove_theme_stylebox_override("background")
			if data.has("fill"):
				if data["fill"] != null:
					node.add_theme_stylebox_override("fill", data["fill"])
				else:
					node.remove_theme_stylebox_override("fill")
			
	_remove_light_theme_recursive(self)
	_original_ui_colors.clear()
	_update_sector_display(Global.current_sector_id, Global.get_current_sector_data())

func _remove_light_theme_recursive(node: Node):
	if node is Label:
		node.remove_theme_color_override("font_color")
		node.remove_theme_color_override("font_outline_color")
	elif node is Panel or node is PanelContainer:
		node.remove_theme_stylebox_override("panel")
	elif node is ProgressBar:
		pass # Restored explicitly in _restore_default_theme
	for child in node.get_children():
		_remove_light_theme_recursive(child)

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
			if not _is_light_theme:
				health_bar.modulate = Color(1.0 + hp_pulse * 0.8, 1.0 - hp_pulse * 0.4, 1.0 - hp_pulse * 0.4, 1.0)
			else:
				health_bar.modulate = Color.WHITE
	elif health_bar:
		if not _is_light_theme:
			health_bar.modulate = Color(1.0, 1.0, 1.0, 1.0)
		else:
			health_bar.modulate = Color.WHITE

func _set_health(amount: Variant):
	_ensure_nodes()
	if not style_health_fill:
		_init_styles()
	if not hull_pct_label:
		hull_pct_label = get_node_or_null("PilotStatusPod/VBoxContainer/Header/HullPctLabel")
		
	var max_hp = Global.get_effective_max_health()
	var prev_health = current_health
	current_health = clampf(float(amount), 0.0, max_hp)
	
	if hull_pct_label:
		hull_pct_label.text = "%d%%" % int(round(current_health))
		if current_health <= 30.0:
			hull_pct_label.modulate = Color(1.0, 0.25, 0.25)
		elif current_health <= 55.0:
			hull_pct_label.modulate = Color(1.0, 0.75, 0.2)
		else:
			hull_pct_label.modulate = Color(0.3, 0.9, 1.0)
			
	if health_bar:
		health_bar.max_value = float(max_hp)
		var tw = create_tween()
		tw.tween_property(health_bar, "value", float(current_health), 0.25).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		
	if style_health_fill:
		if current_health > 55.0:
			style_health_fill.bg_color = Color(1.0, 1.0, 1.0, 0.95)
		elif current_health <= 30.0:
			style_health_fill.bg_color = Color(1.0, 0.2, 0.25, 0.95)
		else:
			style_health_fill.bg_color = Color(1.0, 0.72, 0.15, 0.95)
			
	if current_health < prev_health:
		if health_bar:
			if not _is_light_theme:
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
	if _is_light_theme:
		_apply_light_theme_recursive(bar)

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
