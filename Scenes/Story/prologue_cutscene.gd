extends Control

# Cinema Stage & Act Frames
@onready var cinema_stage = $CinemaStage
@onready var act1_base = $CinemaStage/Act1_Base
@onready var act2_charge = $CinemaStage/Act2_Charge
@onready var act3_blast = $CinemaStage/Act3_Blast
@onready var act4_debris = $CinemaStage/Act4_Debris

# VFX Layer
@onready var charge_arcs = $VFXLayer/ChargeArcs
@onready var blast_sparks = $VFXLayer/BlastSparks
@onready var blast_fire = $VFXLayer/BlastFire
@onready var red_alert_tint = $VFXLayer/RedAlertTint
@onready var meteors_container = $VFXLayer/FallingMeteorsContainer

# HUD
@onready var ticker_banner = $HUD/TickerBanner
@onready var ticker_text = $HUD/TickerBanner/HBox/TickerText
@onready var icon_l = $HUD/TickerBanner/HBox/IconL
@onready var icon_r = $HUD/TickerBanner/HBox/IconR
@onready var subtitle_bar = $HUD/SubtitleBar
@onready var portrait_rect = $HUD/SubtitleBar/HBox/PortraitFrame/PortraitRect
@onready var speaker_name_label = $HUD/SubtitleBar/HBox/TextVBox/HeaderHBox/SpeakerName
@onready var speaker_tag_label = $HUD/SubtitleBar/HBox/TextVBox/HeaderHBox/SpeakerTag
@onready var advance_prompt = $HUD/SubtitleBar/HBox/TextVBox/HeaderHBox/AdvancePrompt
@onready var subtitle_content: RichTextLabel = $HUD/SubtitleBar/HBox/TextVBox/SubtitleContent
@onready var skip_prompt = $HUD/SkipPrompt
@onready var impact_flash = $ImpactFlash
@onready var fade_overlay = $FadeOverlay

# Audio Players
@onready var bgm = $BGM
@onready var sfx_warp = $AudioWarp
@onready var sfx_rumble = $AudioRumble
@onready var sfx_alarm = $AudioAlarm
@onready var sfx_charge = $AudioCharge
@onready var sfx_laser = $AudioSuperLaser

# Preloaded Assets
const METEOR_TEXTURES = [
	preload("res://Graphics/PNG/Meteors/meteorGrey_big1.png"),
	preload("res://Graphics/PNG/Meteors/meteorGrey_big2.png"),
	preload("res://Graphics/PNG/Meteors/meteorGrey_med1.png"),
	preload("res://Graphics/PNG/Meteors/meteorBrown_big1.png")
]

const PORTRAIT_ARTEMIS = preload("res://Graphics/PNG/Portraits/artemis_portrait.png")
const PORTRAIT_ARIA = preload("res://Graphics/PNG/Portraits/aria_portrait.jpg")
const PORTRAIT_REYES = preload("res://Graphics/PNG/Portraits/reyes_portrait.jpg")

const STEPS = [
	{
		"speaker": "EDF LUNAR COMMAND",
		"tag": "BASE ARTEMIS-9 // CISLUNAR SECTOR 4",
		"portrait": PORTRAIT_ARTEMIS,
		"color": Color(0.3, 0.85, 1.0),
		"text": "Artemis Command to Earth Defense. Cislunar orbit is quiet. Radar sweeps clean across all sectors.",
		"ticker": "EDF LUNAR RECONNAISSANCE // CISLUNAR SECTOR 4: NOMINAL",
		"ticker_color": Color(0.3, 0.85, 1.0),
		"auto_duration": 6.5
	},
	{
		"speaker": "A.R.I.A.",
		"tag": "DEFENSE NETWORK AI",
		"portrait": PORTRAIT_ARIA,
		"color": Color(1.0, 0.35, 0.5),
		"text": "[color=#ff3366]CRITICAL ALERT.[/color] Massive hyperspace rupture detected! Alien flagship—the [color=#ff3366]Sovereign Leviathan[/color]—has locked orbit directly above Artemis Base!",
		"ticker": "⚠ THREAT DETECTED: HOSTILE DREADNOUGHT IN LOW LUNAR ORBIT ⚠",
		"ticker_color": Color(1.0, 0.28, 0.22),
		"auto_duration": 6.5
	},
	{
		"speaker": "EDF LUNAR COMMAND",
		"tag": "BASE ARTEMIS-9 // CISLUNAR SECTOR 4",
		"portrait": PORTRAIT_ARTEMIS,
		"color": Color(1.0, 0.35, 0.25),
		"text": "Their spinal array is glowing! Tachyon energy levels are off the scale! All personnel, EVACUATE—THEY'RE TARGETING THE BASE—",
		"ticker": "⚠ CRITICAL: TACHYON FLUX 1400% // PLANETARY SUPERWEAPON CHARGING ⚠",
		"ticker_color": Color(1.0, 0.15, 0.2),
		"auto_duration": 6.0
	},
	{
		"speaker": "A.R.I.A.",
		"tag": "DEFENSE NETWORK AI",
		"portrait": PORTRAIT_ARIA,
		"color": Color(1.0, 0.35, 0.5),
		"text": "Catastrophic kinetic impact confirmed. [color=#ff3366]Artemis Base obliterated.[/color] Lunar mantle has fractured—massive orbital debris wave forming!",
		"ticker": "🚨 DIRECT HIT CONFIRMED // ARTEMIS BASE DESTROYED // SEISMIC MANTLE FRACTURE 🚨",
		"ticker_color": Color(1.0, 0.1, 0.1),
		"auto_duration": 6.5
	},
	{
		"speaker": "DR. SARAH REYES",
		"tag": "CHIEF CYBERNETICS // EDF COMMAND",
		"portrait": PORTRAIT_REYES,
		"color": Color(1.0, 0.8, 0.25),
		"text": "Cole, our moon base is gone! The blast shattered the lunar mantle—a massive meteor storm is crashing into Earth's orbit! [color=#ffcc00]Scramble your ship immediately![/color]",
		"ticker": "🚨 PLANETARY DEFENSE EMERGENCY: SCRAMBLE ALL EARTH INTERCEPTORS 🚨",
		"ticker_color": Color(1.0, 0.75, 0.2),
		"auto_duration": 7.5
	}
]

var current_step_idx: int = -1
var is_skipping: bool = false
var trauma: float = 0.0
var active_meteors: Array = []
var alert_pulse_time: float = 0.0
var is_alert_active: bool = false

# Dialogue pacing state
var is_typing: bool = false
var typewriter_timer: float = 0.0
var step_timer: float = 0.0
var current_auto_duration: float = 6.0

func _ready():
	add_to_group("dialogue")
	add_to_group("preserve_font")
	fade_overlay.color = Color(0, 0, 0, 1)
	impact_flash.color = Color(1, 1, 1, 0)
	ticker_banner.modulate.a = 0.0
	subtitle_bar.modulate.a = 0.0
	advance_prompt.modulate.a = 0.0
	
	act1_base.modulate.a = 1.0
	act2_charge.modulate.a = 0.0
	act3_blast.modulate.a = 0.0
	act4_debris.modulate.a = 0.0
	
	if bgm:
		bgm.volume_db = -8.0
		bgm.play()
		
	# Initial fade in
	var start_tw = create_tween()
	start_tw.tween_property(fade_overlay, "color:a", 0.0, 1.2)
	start_tw.parallel().tween_property(ticker_banner, "modulate:a", 1.0, 0.8)
	start_tw.parallel().tween_property(subtitle_bar, "modulate:a", 1.0, 0.8)
	start_tw.chain().tween_callback(func(): _start_step(0))

func _process(delta: float):
	# Camera Shake decay
	if trauma > 0.001:
		trauma = maxf(0.0, trauma - delta * 0.5)
		var shake = trauma * trauma * 28.0
		cinema_stage.position = Vector2(
			randf_range(-shake, shake),
			randf_range(-shake, shake)
		)
	else:
		cinema_stage.position = Vector2.ZERO
		
	# Red alert ambient pulse
	if is_alert_active:
		alert_pulse_time += delta * 4.0
		red_alert_tint.color.a = (sin(alert_pulse_time) * 0.5 + 0.5) * 0.15
	else:
		red_alert_tint.color.a = 0.0
		
	# Typewriter text reveal & auto-advance timer
	if current_step_idx >= 0 and current_step_idx < STEPS.size() and not is_skipping:
		step_timer += delta
		
		if is_typing:
			typewriter_timer += delta
			var visible_count = int(typewriter_timer * 42.0)
			subtitle_content.visible_characters = visible_count
			if visible_count >= subtitle_content.get_total_character_count():
				subtitle_content.visible_characters = -1
				is_typing = false
				advance_prompt.modulate.a = 1.0
		else:
			# Pulse the NEXT prompt softly
			var pulse = (sin(Time.get_ticks_msec() * 0.005) * 0.3 + 0.7)
			advance_prompt.modulate.a = pulse
			
		# Auto-advance when generous reading timer expires
		if step_timer >= current_auto_duration:
			_advance_step()
			
	# Update active flying meteors
	var to_remove = []
	for m in active_meteors:
		m["node"].position += m["velocity"] * delta
		m["node"].rotation += m["spin"] * delta
		m["scale"] += m["scale_growth"] * delta
		m["node"].scale = Vector2(m["scale"], m["scale"])
		if m["node"].position.y > 800 or m["node"].position.x < -150:
			to_remove.append(m)
			
	for m in to_remove:
		active_meteors.erase(m)
		if is_instance_valid(m["node"]):
			m["node"].queue_free()

func _input(event):
	if is_skipping:
		return
		
	# Escape key skips entire cutscene immediately
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		_skip_cutscene()
		return
		
	# Space, Enter, or Click advances text / step
	if event.is_action_pressed("ui_accept") or event.is_action_pressed("ui_select") \
		or (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT) \
		or (event is InputEventKey and event.pressed and (event.keycode == KEY_SPACE or event.keycode == KEY_ENTER)):
		
		if is_typing:
			# If text is still typing out, instantly complete text on first press
			subtitle_content.visible_characters = -1
			is_typing = false
			advance_prompt.modulate.a = 1.0
		else:
			# If text is already fully displayed, advance to the next cinematic beat
			_advance_step()

func _advance_step():
	if is_skipping:
		return
	var next_idx = current_step_idx + 1
	if next_idx < STEPS.size():
		_start_step(next_idx)
	else:
		_finish_cutscene()

func _start_step(step_idx: int):
	current_step_idx = step_idx
	step_timer = 0.0
	typewriter_timer = 0.0
	is_typing = true
	advance_prompt.modulate.a = 0.0
	
	var step = STEPS[step_idx]
	current_auto_duration = step["auto_duration"]
	
	# Update Header & Ticker
	_set_ticker(step["ticker"], step["ticker_color"])
	
	# Set Subtitle & Speaker
	if portrait_rect and step["portrait"]:
		portrait_rect.texture = step["portrait"]
	if speaker_name_label:
		speaker_name_label.text = step["speaker"]
		speaker_name_label.add_theme_color_override("font_color", step["color"])
	if speaker_tag_label:
		speaker_tag_label.text = step["tag"]
	if subtitle_content:
		subtitle_content.text = step["text"]
		subtitle_content.visible_characters = 0
		
	# Subtle pop animation on subtitle panel
	subtitle_bar.scale = Vector2(1.02, 1.02)
	var tw = create_tween()
	tw.tween_property(subtitle_bar, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_SINE)
	
	# Trigger cinematic visual/audio event for this step
	_execute_step_vfx(step_idx)

func _execute_step_vfx(step_idx: int):
	match step_idx:
		0:
			# Step 0: Act 1 Base - Slow Ken Burns zoom
			var z_tw = create_tween()
			z_tw.tween_property(act1_base, "scale", Vector2(1.05, 1.05), current_auto_duration).set_trans(Tween.TRANS_SINE)
			
		1:
			# Step 1: Act 2A Fleet Emergence
			if sfx_warp:
				sfx_warp.play()
			if sfx_rumble:
				sfx_rumble.play()
			if sfx_alarm:
				sfx_alarm.play()
			trauma = 0.65
			is_alert_active = true
			
			var tw = create_tween()
			tw.tween_property(act2_charge, "modulate:a", 1.0, 0.6)
			tw.parallel().tween_property(act2_charge, "scale", Vector2(1.03, 1.03), current_auto_duration).set_trans(Tween.TRANS_SINE)
			
		2:
			# Step 2: Act 2B Super Laser Power Charge
			if sfx_charge:
				sfx_charge.play()
			charge_arcs.emitting = true
			trauma = 0.45
			
			var tw = create_tween()
			tw.tween_property(act2_charge, "scale", Vector2(1.06, 1.06), current_auto_duration).set_trans(Tween.TRANS_SINE)
			tw.parallel().tween_property(self, "trauma", 0.8, current_auto_duration * 0.8)
			
		3:
			# Step 3: Act 3 Super Laser Blast & Base Obliteration
			charge_arcs.emitting = false
			if sfx_laser:
				sfx_laser.play()
			if sfx_rumble:
				sfx_rumble.play()
			trauma = 1.0 # Violent screen tremor
			
			# Full screen white impact flash
			impact_flash.color = Color(1.0, 1.0, 1.0, 1.0)
			var flash_tw = create_tween()
			flash_tw.tween_property(impact_flash, "color:a", 0.0, 0.8).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			
			# Sparks & blast fire
			blast_sparks.restart()
			blast_fire.restart()
			
			act3_blast.modulate.a = 1.0
			var tw = create_tween()
			tw.tween_property(act3_blast, "scale", Vector2(1.05, 1.05), current_auto_duration).set_trans(Tween.TRANS_SINE)
			
		4:
			# Step 4: Act 4 Lunar Mantle Fracture & Meteor Shower
			act4_debris.modulate.a = 1.0
			var tw = create_tween()
			tw.tween_property(act4_debris, "scale", Vector2(1.04, 1.04), current_auto_duration).set_trans(Tween.TRANS_SINE)
			_spawn_flying_meteors(8)

func _set_ticker(text: String, color: Color):
	if ticker_text:
		ticker_text.text = text
		ticker_text.add_theme_color_override("font_color", color)
	if icon_l:
		icon_l.add_theme_color_override("font_color", color)
	if icon_r:
		icon_r.add_theme_color_override("font_color", color)
		
	var pulse = create_tween()
	pulse.tween_property(ticker_banner, "modulate", Color(1.3, 1.3, 1.3, 1.0), 0.15)
	pulse.tween_property(ticker_banner, "modulate", Color(1.0, 1.0, 1.0, 1.0), 0.2)

func _spawn_flying_meteors(count: int):
	for i in range(count):
		var s = Sprite2D.new()
		s.texture = METEOR_TEXTURES[i % METEOR_TEXTURES.size()]
		s.position = Vector2(
			randf_range(800.0, 1250.0),
			randf_range(60.0, 300.0)
		)
		s.scale = Vector2(0.25, 0.25)
		s.rotation = randf_range(0, TAU)
		s.modulate = Color(1.0, 0.85, 0.7, 0.95)
		meteors_container.add_child(s)
		
		var vel = Vector2(
			randf_range(-340.0, -180.0),
			randf_range(120.0, 260.0)
		)
		var spin = randf_range(-2.5, 2.5)
		var growth = randf_range(0.2, 0.45)
		
		active_meteors.append({
			"node": s,
			"velocity": vel,
			"spin": spin,
			"scale": 0.25,
			"scale_growth": growth
		})

func _finish_cutscene():
	if is_skipping:
		return
	is_skipping = true
	var fade_out = create_tween()
	if bgm:
		fade_out.parallel().tween_property(bgm, "volume_db", -35.0, 0.9)
	fade_out.parallel().tween_property(fade_overlay, "color:a", 1.0, 0.9)
	fade_out.chain().tween_callback(_on_cutscene_finished)

func _skip_cutscene():
	if is_skipping:
		return
	is_skipping = true
	
	var fade_out = create_tween()
	if bgm:
		fade_out.parallel().tween_property(bgm, "volume_db", -35.0, 0.3)
	if sfx_charge and sfx_charge.playing:
		sfx_charge.stop()
	if sfx_laser and sfx_laser.playing:
		sfx_laser.stop()
		
	fade_out.parallel().tween_property(fade_overlay, "color:a", 1.0, 0.3)
	fade_out.chain().tween_callback(_on_cutscene_finished)

func _on_cutscene_finished():
	Global.is_story_mode = true
	Global.current_story_chapter = 1
	get_tree().change_scene_to_file("res://Scenes/Story/story_level.tscn")
