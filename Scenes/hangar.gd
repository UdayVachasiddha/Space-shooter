extends Control

const STAR_WARS_FONT = preload("res://Graphics/Bonus/Starjedi.ttf")

const SHIP_ORDER: Array[String] = ["vanguard", "phantom", "titan", "sovereign"]

var current_ship_index: int = 0
var current_ship_id: String = "vanguard"

@onready var credits_val_label: Label = $TopBar/ResourcesContainer/CreditsPod/HBox/CreditsValue
@onready var keys_val_label: Label = $TopBar/ResourcesContainer/KeysPod/HBox/KeysValue
@onready var score_val_label: Label = $TopBar/ResourcesContainer/ScorePod/HBox/ScoreValue
@onready var reset_score_modal: ColorRect = $ResetScoreModal
@onready var reset_score_highlight: Label = $ResetScoreModal/Panel/VBox/ScoreHighlight

# Showcase Nodes
@onready var ship_name_label: Label = $MainLayout/LeftShowcase/VesselCard/VBox/ShowcaseHeader/NavRow/ShipNameLabel
@onready var ship_class_label: Label = $MainLayout/LeftShowcase/VesselCard/VBox/ShowcaseHeader/ShipClassLabel
@onready var ship_preview: Sprite2D = $MainLayout/LeftShowcase/VesselCard/VBox/PreviewViewport/TurntablePad/ShipPreviewSprite
@onready var ship_ability_label: Label = $MainLayout/LeftShowcase/VesselCard/VBox/AbilityBox/AbilityLabel
@onready var skin_buttons_container: HBoxContainer = $MainLayout/LeftShowcase/VesselCard/VBox/SkinSection/SkinButtons

# Stat Progress Bars
@onready var speed_bar: ProgressBar = $MainLayout/LeftShowcase/VesselCard/VBox/StatsContainer/SpeedRow/ProgressBar
@onready var speed_val: Label = $MainLayout/LeftShowcase/VesselCard/VBox/StatsContainer/SpeedRow/ValueLabel
@onready var armor_bar: ProgressBar = $MainLayout/LeftShowcase/VesselCard/VBox/StatsContainer/ArmorRow/ProgressBar
@onready var armor_val: Label = $MainLayout/LeftShowcase/VesselCard/VBox/StatsContainer/ArmorRow/ValueLabel
@onready var fire_bar: ProgressBar = $MainLayout/LeftShowcase/VesselCard/VBox/StatsContainer/FireRow/ProgressBar
@onready var fire_val: Label = $MainLayout/LeftShowcase/VesselCard/VBox/StatsContainer/FireRow/ValueLabel
@onready var magnet_bar: ProgressBar = $MainLayout/LeftShowcase/VesselCard/VBox/StatsContainer/MagnetRow/ProgressBar
@onready var magnet_val: Label = $MainLayout/LeftShowcase/VesselCard/VBox/StatsContainer/MagnetRow/ValueLabel

# Action Button
@onready var ship_action_btn: Button = $MainLayout/LeftShowcase/VesselCard/ActionBtn

# Navigation
@onready var prev_ship_btn: Button = $MainLayout/LeftShowcase/VesselCard/VBox/ShowcaseHeader/NavRow/PrevBtn
@onready var next_ship_btn: Button = $MainLayout/LeftShowcase/VesselCard/VBox/ShowcaseHeader/NavRow/NextBtn

# Upgrade Card references (Consolidated Avionics Subsystems Dashboard)
@onready var upgrade_cards: Dictionary = {
	"hull": {
		"container": $MainLayout/RightMatrix/MatrixCard/VBox/SubsystemsList/HullCard,
		"tier_label": $MainLayout/RightMatrix/MatrixCard/VBox/SubsystemsList/HullCard/VBox/Header/TierLabel,
		"pips_container": $MainLayout/RightMatrix/MatrixCard/VBox/SubsystemsList/HullCard/VBox/Body/PipsContainer,
		"stat_label": $MainLayout/RightMatrix/MatrixCard/VBox/SubsystemsList/HullCard/VBox/Body/StatLabel,
		"btn": $MainLayout/RightMatrix/MatrixCard/VBox/SubsystemsList/HullCard/VBox/Body/UpgradeBtn
	},
	"cannons": {
		"container": $MainLayout/RightMatrix/MatrixCard/VBox/SubsystemsList/CannonsCard,
		"tier_label": $MainLayout/RightMatrix/MatrixCard/VBox/SubsystemsList/CannonsCard/VBox/Header/TierLabel,
		"pips_container": $MainLayout/RightMatrix/MatrixCard/VBox/SubsystemsList/CannonsCard/VBox/Body/PipsContainer,
		"stat_label": $MainLayout/RightMatrix/MatrixCard/VBox/SubsystemsList/CannonsCard/VBox/Body/StatLabel,
		"btn": $MainLayout/RightMatrix/MatrixCard/VBox/SubsystemsList/CannonsCard/VBox/Body/UpgradeBtn
	},
	"thrusters": {
		"container": $MainLayout/RightMatrix/MatrixCard/VBox/SubsystemsList/ThrustersCard,
		"tier_label": $MainLayout/RightMatrix/MatrixCard/VBox/SubsystemsList/ThrustersCard/VBox/Header/TierLabel,
		"pips_container": $MainLayout/RightMatrix/MatrixCard/VBox/SubsystemsList/ThrustersCard/VBox/Body/PipsContainer,
		"stat_label": $MainLayout/RightMatrix/MatrixCard/VBox/SubsystemsList/ThrustersCard/VBox/Body/StatLabel,
		"btn": $MainLayout/RightMatrix/MatrixCard/VBox/SubsystemsList/ThrustersCard/VBox/Body/UpgradeBtn
	},
	"magnet": {
		"container": $MainLayout/RightMatrix/MatrixCard/VBox/SubsystemsList/MagnetCard,
		"tier_label": $MainLayout/RightMatrix/MatrixCard/VBox/SubsystemsList/MagnetCard/VBox/Header/TierLabel,
		"pips_container": $MainLayout/RightMatrix/MatrixCard/VBox/SubsystemsList/MagnetCard/VBox/Body/PipsContainer,
		"stat_label": $MainLayout/RightMatrix/MatrixCard/VBox/SubsystemsList/MagnetCard/VBox/Body/StatLabel,
		"btn": $MainLayout/RightMatrix/MatrixCard/VBox/SubsystemsList/MagnetCard/VBox/Body/UpgradeBtn
	}
}

# Audio
@onready var hover_sound: AudioStreamPlayer = $Audio/HoverSound
@onready var click_sound: AudioStreamPlayer = $Audio/ClickSound
@onready var upgrade_sound: AudioStreamPlayer = $Audio/UpgradeSound
@onready var denied_sound: AudioStreamPlayer = $Audio/DeniedSound

var preview_tween: Tween

func _ready():
	# Ensure economy and hangar state are loaded
	Global.load_economy()
	Global.load_hangar()
	
	# Focus currently equipped ship initially
	var equipped_idx = SHIP_ORDER.find(Global.equipped_ship)
	if equipped_idx != -1:
		current_ship_index = equipped_idx
	else:
		current_ship_index = 0
	current_ship_id = SHIP_ORDER[current_ship_index]
	
	# Connect global events safely
	if not Global.credits_changed.is_connected(_on_credits_changed):
		Global.credits_changed.connect(_on_credits_changed)
	if not Global.keys_changed.is_connected(_on_keys_changed):
		Global.keys_changed.connect(_on_keys_changed)
	if not Global.theme_color_changed.is_connected(_on_theme_color_changed):
		Global.theme_color_changed.connect(_on_theme_color_changed)
	if not Global.font_changed.is_connected(_on_font_changed):
		Global.font_changed.connect(_on_font_changed)
	
	_hook_button_sounds(self)
	_start_ship_floating_anim()
	_apply_star_wars_font()
	_update_highscore_display()
	_refresh_hangar_ui()
	_apply_theme_colors()

func _update_highscore_display():
	var hs = Global.load_highscore()
	if score_val_label:
		score_val_label.text = "%s PTS" % str(hs)
	if reset_score_highlight:
		reset_score_highlight.text = "CURRENT RECORD: %s PTS" % str(hs)

func _on_reset_score_btn_pressed():
	play_click()
	_update_highscore_display()
	if reset_score_modal:
		reset_score_modal.show()
		var p = reset_score_modal.get_node_or_null("Panel")
		if p:
			p.scale = Vector2(0.92, 0.92)
			p.modulate.a = 0.0
			var tw = create_tween()
			tw.parallel().tween_property(p, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			tw.parallel().tween_property(p, "modulate:a", 1.0, 0.15)

func _on_confirm_reset_score():
	play_upgrade()
	Global.reset_highscore()
	_update_highscore_display()
	if reset_score_modal:
		reset_score_modal.hide()

func _on_cancel_reset_score():
	play_click()
	if reset_score_modal:
		reset_score_modal.hide()

func _apply_star_wars_font():
	var sw_font: Font = STAR_WARS_FONT
	if sw_font:
		var back_btn = get_node_or_null("TopBar/BackBtn")
		if back_btn:
			back_btn.add_theme_font_override("font", sw_font)
			back_btn.text = "Main Menu"
		var hangar_title = get_node_or_null("TopBar/TitleBox/Title")
		if hangar_title:
			hangar_title.add_theme_font_override("font", sw_font)
			hangar_title.text = "Spacecraft Hangar"
		var matrix_title = get_node_or_null("MainLayout/RightMatrix/MatrixCard/VBox/MatrixHeader/HeaderLabel")
		if matrix_title:
			matrix_title.add_theme_font_override("font", sw_font)
			matrix_title.text = "Subsystems Matrix"
		var reset_title = get_node_or_null("ResetScoreModal/Panel/VBox/Title")
		if reset_title:
			reset_title.add_theme_font_override("font", sw_font)
			reset_title.text = "Reset High Score?"
		if ship_name_label:
			ship_name_label.add_theme_font_override("font", sw_font)
		if ship_action_btn:
			ship_action_btn.add_theme_font_override("font", sw_font)
		if prev_ship_btn:
			prev_ship_btn.add_theme_font_override("font", sw_font)
			prev_ship_btn.text = "◀ Prev"
		if next_ship_btn:
			next_ship_btn.add_theme_font_override("font", sw_font)
			next_ship_btn.text = "Next ▶"

func _hook_button_sounds(node: Node):
	if node is Button:
		if not node.mouse_entered.is_connected(play_hover):
			node.mouse_entered.connect(play_hover)
	for child in node.get_children():
		_hook_button_sounds(child)

func play_hover():
	if hover_sound:
		hover_sound.pitch_scale = randf_range(0.96, 1.05)
		hover_sound.play()

func play_click():
	if click_sound:
		click_sound.pitch_scale = randf_range(0.96, 1.04)
		click_sound.play()

func play_upgrade():
	if upgrade_sound:
		upgrade_sound.pitch_scale = randf_range(0.98, 1.05)
		upgrade_sound.play()

func play_denied():
	if denied_sound:
		denied_sound.pitch_scale = randf_range(0.85, 0.95)
		denied_sound.play()

func _start_ship_floating_anim():
	if not ship_preview:
		return
	if preview_tween and preview_tween.is_valid():
		preview_tween.kill()
		
	var orig_y = 0.0
	ship_preview.position.y = orig_y
	preview_tween = create_tween().set_loops()
	preview_tween.tween_property(ship_preview, "position:y", orig_y - 8.0, 1.6).set_trans(Tween.TRANS_SINE)
	preview_tween.tween_property(ship_preview, "position:y", orig_y + 8.0, 1.6).set_trans(Tween.TRANS_SINE)

func _on_credits_changed(total: int, _delta: int):
	if credits_val_label:
		credits_val_label.text = str(total)
		var t = create_tween()
		t.tween_property(credits_val_label, "scale", Vector2(1.25, 1.25), 0.08)
		t.tween_property(credits_val_label, "scale", Vector2.ONE, 0.12)
	_refresh_action_button()
	_refresh_all_upgrade_cards()

func _on_keys_changed(total: int, _delta: int):
	if keys_val_label:
		keys_val_label.text = str(total)
		var t = create_tween()
		t.tween_property(keys_val_label, "scale", Vector2(1.25, 1.25), 0.08)
		t.tween_property(keys_val_label, "scale", Vector2.ONE, 0.12)
	_refresh_action_button()

func _on_theme_color_changed(_color: Color, _id: String):
	_apply_theme_colors()

func _on_font_changed(font: FontFile, _id: String):
	if font:
		Global._apply_font_recursively(self, font)

func _apply_theme_colors():
	var theme_col = Global.get_current_theme_color()
	if ship_name_label:
		ship_name_label.add_theme_color_override("font_color", theme_col)

# --- Navigation ---
func _on_prev_btn_pressed():
	play_click()
	current_ship_index = (current_ship_index - 1 + SHIP_ORDER.size()) % SHIP_ORDER.size()
	current_ship_id = SHIP_ORDER[current_ship_index]
	_refresh_hangar_ui()

func _on_next_btn_pressed():
	play_click()
	current_ship_index = (current_ship_index + 1) % SHIP_ORDER.size()
	current_ship_id = SHIP_ORDER[current_ship_index]
	_refresh_hangar_ui()

func _on_back_btn_pressed():
	play_click()
	get_tree().change_scene_to_file("res://Scenes/main_menu.tscn")

# --- UI Refresh ---
func _refresh_hangar_ui():
	if not Global.SHIPS.has(current_ship_id):
		return
		
	var ship_data = Global.SHIPS[current_ship_id]
	var is_unlocked = Global.unlocked_ships.has(current_ship_id)
	var is_equipped = (Global.equipped_ship == current_ship_id)
	
	# Header & Telemetry
	if credits_val_label:
		credits_val_label.text = str(Global.credits)
	if keys_val_label:
		keys_val_label.text = str(Global.keys)
		
	# Vessel Information
	if ship_name_label:
		ship_name_label.text = ship_data.name
	if ship_class_label:
		ship_class_label.text = "[ %s ]" % ship_data.class
	if ship_ability_label:
		ship_ability_label.text = ship_data.ability
		
	# Ship Sprite Texture
	if ship_preview:
		var tex_path = Global.get_ship_texture(current_ship_id)
		if ResourceLoader.exists(tex_path):
			ship_preview.texture = load(tex_path)
			
	# Skins
	_refresh_skin_swatches(ship_data)
	
	# Effective Stats Bars
	_refresh_stat_bars()
	
	# Main Action Button (Buy / Equip / Deployed)
	_refresh_action_button()
	
	# Subsystem Upgrade Cards (Per-Ship Hardware)
	_refresh_all_upgrade_cards()

func _refresh_skin_swatches(ship_data: Dictionary):
	if not skin_buttons_container:
		return
		
	# Clean existing buttons
	for child in skin_buttons_container.get_children():
		child.queue_free()
		
	var current_skin = Global.get_ship_skin(current_ship_id)
	var skins_dict: Dictionary = ship_data.get("skins", {})
	var theme_col = Global.get_current_theme_color()
	
	for skin_key in skins_dict.keys():
		var btn = Button.new()
		btn.custom_minimum_size = Vector2(76, 32)
		btn.text = skin_key.to_upper()
		btn.focus_mode = Control.FOCUS_NONE
		
		# Color palette for button tint
		var col = Color(0.8, 0.85, 0.95)
		match skin_key:
			"red": col = Color(1.0, 0.35, 0.35)
			"blue": col = Color(0.35, 0.75, 1.0)
			"green": col = Color(0.35, 1.0, 0.55)
			"orange": col = Color(1.0, 0.65, 0.25)
			"yellow": col = Color(1.0, 0.9, 0.25)
			
		var style = StyleBoxFlat.new()
		style.set_corner_radius_all(4)
		style.content_margin_left = 6
		style.content_margin_right = 6
		style.content_margin_top = 4
		style.content_margin_bottom = 4
		
		if skin_key == current_skin:
			style.bg_color = Color(col.r * 0.3, col.g * 0.3, col.b * 0.3, 0.9)
			style.border_color = theme_col
			style.set_border_width_all(2)
			btn.add_theme_color_override("font_color", Color.WHITE)
		else:
			style.bg_color = Color(0.08, 0.1, 0.16, 0.8)
			style.border_color = Color(col.r, col.g, col.b, 0.45)
			style.set_border_width_all(1)
			btn.add_theme_color_override("font_color", col)
			
		btn.add_theme_stylebox_override("normal", style)
		btn.add_theme_stylebox_override("hover", style)
		btn.add_theme_stylebox_override("pressed", style)
		
		var k = skin_key
		btn.pressed.connect(func(): _on_skin_selected(k))
		btn.mouse_entered.connect(play_hover)
		skin_buttons_container.add_child(btn)

func _on_skin_selected(skin_key: String):
	play_click()
	Global.set_ship_skin(current_ship_id, skin_key)
	_refresh_hangar_ui()

func _refresh_stat_bars():
	var eff_spd = Global.get_effective_speed(current_ship_id)
	var eff_hp = Global.get_effective_max_health(current_ship_id)
	var eff_fr = Global.get_effective_fire_rate(current_ship_id)
	var eff_mag = Global.get_effective_magnet_radius(current_ship_id)
	
	if speed_bar and speed_val:
		speed_bar.max_value = 800.0
		speed_bar.value = eff_spd
		speed_val.text = "%d px/s" % int(eff_spd)
		
	if armor_bar and armor_val:
		var cur_dmg = Global.get_effective_meteor_damage(current_ship_id)
		armor_bar.max_value = 100.0
		# Durability scale: higher value as damage taken decreases
		armor_bar.value = clampf(100.0 - (cur_dmg * 2.0), 20.0, 100.0)
		armor_val.text = "%.0f%% DMG/HIT" % cur_dmg
		
	if fire_bar and fire_val:
		# Fire rate: faster means smaller fire interval (inverted for bar feel)
		# 0.40s interval is lowest, 0.08s is highest
		fire_bar.max_value = 100.0
		var fr_score = clampf((0.40 - eff_fr) / (0.40 - 0.08) * 100.0, 10.0, 100.0)
		fire_bar.value = fr_score
		fire_val.text = "%.2fs DELAY" % eff_fr
		
	if magnet_bar and magnet_val:
		magnet_bar.max_value = 450.0
		magnet_bar.value = eff_mag
		magnet_val.text = "%d px" % int(eff_mag)

func _refresh_action_button():
	if not ship_action_btn:
		return
		
	var is_unlocked = Global.unlocked_ships.has(current_ship_id)
	var is_equipped = (Global.equipped_ship == current_ship_id)
	var ship_data = Global.SHIPS[current_ship_id]
	var credit_cost = ship_data.get("cost_credits", 0)
	var key_cost = ship_data.get("cost_keys", 0)
	
	var style = StyleBoxFlat.new()
	style.set_corner_radius_all(6)
	style.content_margin_top = 10
	style.content_margin_bottom = 10
	
	if is_equipped:
		ship_action_btn.disabled = true
		ship_action_btn.text = "CURRENTLY DEPLOYED IN ACTIVE SERVICE"
		style.bg_color = Color(0.04, 0.16, 0.12, 0.95)
		style.border_color = Color(0.9, 0.93, 1.0, 0.75)
		style.set_border_width_all(2)
		ship_action_btn.add_theme_color_override("font_disabled_color", Color(0.9, 0.95, 1.0))
	elif is_unlocked:
		ship_action_btn.disabled = false
		ship_action_btn.text = "DEPLOY THIS STARFIGHTER"
		style.bg_color = Color(0.06, 0.12, 0.22, 0.95)
		style.border_color = Color(0.9, 0.93, 1.0, 0.85)
		style.set_border_width_all(2)
		ship_action_btn.add_theme_color_override("font_color", Color.WHITE)
	else:
		var can_afford = (Global.credits >= credit_cost and Global.keys >= key_cost)
		var cost_str = "%d CREDITS" % credit_cost
		if key_cost > 0:
			cost_str += " + %d WARP KEYS" % key_cost
			
		ship_action_btn.text = "COMMISSION VESSEL [ %s ]" % cost_str
		if can_afford:
			ship_action_btn.disabled = false
			style.bg_color = Color(0.18, 0.14, 0.04, 0.95)
			style.border_color = Color(1.0, 0.8, 0.2, 0.9)
			style.set_border_width_all(2)
			ship_action_btn.add_theme_color_override("font_color", Color(1.0, 0.9, 0.4))
		else:
			ship_action_btn.disabled = true
			style.bg_color = Color(0.12, 0.06, 0.06, 0.85)
			style.border_color = Color(0.6, 0.25, 0.25, 0.6)
			style.set_border_width_all(1)
			ship_action_btn.add_theme_color_override("font_disabled_color", Color(0.8, 0.45, 0.45))
			
	ship_action_btn.add_theme_stylebox_override("normal", style)
	ship_action_btn.add_theme_stylebox_override("hover", style)
	ship_action_btn.add_theme_stylebox_override("disabled", style)

func _on_action_btn_pressed():
	var is_unlocked = Global.unlocked_ships.has(current_ship_id)
	var is_equipped = (Global.equipped_ship == current_ship_id)
	
	if is_equipped:
		return
		
	if is_unlocked:
		# Equip ship
		play_upgrade()
		Global.equip_ship(current_ship_id)
		_refresh_hangar_ui()
	else:
		# Attempt purchase
		if Global.unlock_ship(current_ship_id):
			play_upgrade()
			Global.equip_ship(current_ship_id)
			_refresh_hangar_ui()
		else:
			play_denied()

# --- Subsystem Upgrades (Per-Ship Hardware) ---
func _refresh_all_upgrade_cards():
	var is_unlocked = Global.unlocked_ships.has(current_ship_id)
	
	_update_upgrade_card("hull", is_unlocked)
	_update_upgrade_card("cannons", is_unlocked)
	_update_upgrade_card("thrusters", is_unlocked)
	_update_upgrade_card("magnet", is_unlocked)

func _update_upgrade_card(subsystem: String, is_ship_unlocked: bool):
	if not upgrade_cards.has(subsystem):
		return
		
	var card = upgrade_cards[subsystem]
	var cur_lvl = Global.get_ship_subsystem_level(current_ship_id, subsystem)
	var tier_label: Label = card.tier_label
	var pips_container: HBoxContainer = card.pips_container
	var stat_label: Label = card.stat_label
	var btn: Button = card.btn
	
	tier_label.text = "TIER %d / 5" % cur_lvl
	
	# Pips indicator: 5 boxes
	for child in pips_container.get_children():
		child.queue_free()
		
	var theme_col = Global.get_current_theme_color()
	for i in range(1, 6):
		var pip = Panel.new()
		pip.custom_minimum_size = Vector2(24, 10)
		var pstyle = StyleBoxFlat.new()
		pstyle.set_corner_radius_all(2)
		if i <= cur_lvl:
			pstyle.bg_color = theme_col
			pstyle.border_color = Color.WHITE
			pstyle.set_border_width_all(1)
		else:
			pstyle.bg_color = Color(0.1, 0.14, 0.22, 0.7)
			pstyle.border_color = Color(0.2, 0.3, 0.45, 0.5)
			pstyle.set_border_width_all(1)
		pip.add_theme_stylebox_override("panel", pstyle)
		pips_container.add_child(pip)
		
	# Delta stat text
	match subsystem:
		"hull":
			var cur_dmg = Global.get_effective_meteor_damage(current_ship_id)
			if cur_lvl < 5:
				var sid = current_ship_id
				var base_mult: float = 1.0
				match sid:
					"vanguard": base_mult = 1.0
					"phantom": base_mult = 1.2
					"titan": base_mult = 0.8
					"sovereign": base_mult = 0.9333
					_: base_mult = 1.0
				var next_factor: float = 1.0 - (float(cur_lvl) * (1.0 / 6.0))
				var next_dmg = snappedf(30.0 * base_mult * next_factor, 0.1)
				stat_label.text = "Impact Dmg: %.0f%%  ➔  Next: %.0f%%" % [cur_dmg, next_dmg]
			else:
				stat_label.text = "Impact Dmg: %.0f%%  [ MAXIMUM ARMOR DAMPENING ]" % cur_dmg
		"cannons":
			var cur_fr = Global.get_effective_fire_rate(current_ship_id)
			if cur_lvl < 5:
				var base_fr = Global.SHIPS[current_ship_id].base_fire_rate
				var next_fr = maxf(base_fr * (1.0 - (cur_lvl * 0.08)), 0.08)
				stat_label.text = "Cycle Delay: %.2fs  ➔  Next: %.2fs" % [cur_fr, next_fr]
			else:
				stat_label.text = "Cycle Delay: %.2fs  [ MAX OVERCLOCK SPEED ]" % cur_fr
		"thrusters":
			var cur_spd = Global.get_effective_speed(current_ship_id)
			if cur_lvl < 5:
				var next_spd = cur_spd + 35.0
				stat_label.text = "Velocity: %d px/s  ➔  Next: %d px/s" % [int(cur_spd), int(next_spd)]
			else:
				stat_label.text = "Velocity: %d px/s  [ WARP IMPULSE PEAK ]" % int(cur_spd)
		"magnet":
			var cur_mag = Global.get_effective_magnet_radius(current_ship_id)
			if cur_lvl < 5:
				var next_mag = cur_mag + 45.0
				stat_label.text = "Attraction Field: %d px  ➔  Next: %d px" % [int(cur_mag), int(next_mag)]
			else:
				stat_label.text = "Attraction Field: %d px  [ MAX HARVEST AURA ]" % int(cur_mag)
				
	# Button state
	var bstyle = StyleBoxFlat.new()
	bstyle.set_corner_radius_all(4)
	bstyle.content_margin_left = 12
	bstyle.content_margin_right = 12
	bstyle.content_margin_top = 6
	bstyle.content_margin_bottom = 6
	
	if not is_ship_unlocked:
		btn.disabled = true
		btn.text = "VESSEL LOCKED"
		bstyle.bg_color = Color(0.1, 0.08, 0.12, 0.6)
		bstyle.border_color = Color(0.4, 0.35, 0.45, 0.4)
		bstyle.set_border_width_all(1)
		btn.add_theme_color_override("font_disabled_color", Color(0.5, 0.5, 0.6))
	elif cur_lvl >= 5:
		btn.disabled = true
		btn.text = "MAXIMUM TIER"
		bstyle.bg_color = Color(0.08, 0.16, 0.12, 0.7)
		bstyle.border_color = Color(0.3, 0.7, 0.4, 0.5)
		bstyle.set_border_width_all(1)
		btn.add_theme_color_override("font_disabled_color", Color(0.4, 0.85, 0.5))
	else:
		var cost = Global.get_subsystem_cost(cur_lvl)
		btn.text = "UPGRADE [ %d CREDITS ]" % cost
		if Global.credits >= cost:
			btn.disabled = false
			bstyle.bg_color = Color(0.07, 0.14, 0.24, 0.92)
			bstyle.border_color = theme_col
			bstyle.set_border_width_all(1)
			btn.add_theme_color_override("font_color", Color(0.9, 0.96, 1.0))
		else:
			btn.disabled = true
			bstyle.bg_color = Color(0.12, 0.08, 0.08, 0.7)
			bstyle.border_color = Color(0.6, 0.3, 0.3, 0.4)
			bstyle.set_border_width_all(1)
			btn.add_theme_color_override("font_disabled_color", Color(0.7, 0.45, 0.45))
			
	btn.add_theme_stylebox_override("normal", bstyle)
	btn.add_theme_stylebox_override("hover", bstyle)
	btn.add_theme_stylebox_override("disabled", bstyle)

func _on_upgrade_pressed(subsystem: String):
	if Global.upgrade_ship_subsystem(current_ship_id, subsystem):
		play_upgrade()
		_refresh_hangar_ui()
	else:
		play_denied()
