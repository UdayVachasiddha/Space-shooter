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
@onready var subtitle_content = $HUD/SubtitleBar/HBox/TextVBox/SubtitleContent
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

var is_skipping: bool = false
var anim_tween: Tween
var trauma: float = 0.0
var active_meteors: Array = []
var alert_pulse_time: float = 0.0
var is_alert_active: bool = false

func _ready():
	fade_overlay.color = Color(0, 0, 0, 1)
	impact_flash.color = Color(1, 1, 1, 0)
	ticker_banner.modulate.a = 0.0
	subtitle_bar.modulate.a = 0.0
	
	act1_base.modulate.a = 1.0
	act2_charge.modulate.a = 0.0
	act3_blast.modulate.a = 0.0
	act4_debris.modulate.a = 0.0
	
	if bgm:
		bgm.volume_db = -8.0
		bgm.play()
		
	_start_cinematic()

func _process(delta: float):
	# Camera Shake decay
	if trauma > 0.001:
		trauma = maxf(0.0, trauma - delta * 0.6)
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
	if event.is_action_pressed("ui_accept") or event.is_action_pressed("ui_select") \
		or (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT) \
		or (event is InputEventKey and event.pressed and (event.keycode == KEY_SPACE or event.keycode == KEY_ENTER or event.keycode == KEY_ESCAPE)):
		_skip_cutscene()

func _start_cinematic():
	anim_tween = create_tween()
	
	# =========================================================================
	# ACT 1: TRANQUIL CISLUNAR ORBIT (0.0s - 3.8s)
	# =========================================================================
	anim_tween.tween_property(fade_overlay, "color:a", 0.0, 1.2)
	anim_tween.parallel().tween_property(ticker_banner, "modulate:a", 1.0, 0.8)
	anim_tween.parallel().tween_property(subtitle_bar, "modulate:a", 1.0, 0.8)
	anim_tween.parallel().tween_property(act1_base, "scale", Vector2(1.04, 1.04), 3.8).set_trans(Tween.TRANS_SINE)
	
	anim_tween.tween_callback(func():
		_set_subtitle(
			PORTRAIT_ARTEMIS,
			"EDF LUNAR COMMAND",
			"BASE ARTEMIS-9 // CISLUNAR SECTOR 4",
			"Artemis Command to Earth Defense. Cislunar orbit is quiet. Radar sweeps clean across all sectors.",
			Color(0.3, 0.85, 1.0)
		)
	)
	
	# =========================================================================
	# ACT 2A: HYPERSPACE RIFT & INVASION FLEET ARRIVAL (3.8s - 6.0s)
	# =========================================================================
	anim_tween.chain().tween_callback(func():
		if sfx_warp:
			sfx_warp.play()
		if sfx_rumble:
			sfx_rumble.play()
		trauma = 0.65
		is_alert_active = true
		if sfx_alarm:
			sfx_alarm.play()
			
		_set_ticker(
			"⚠ THREAT DETECTED: HOSTILE DREADNOUGHT IN LOW LUNAR ORBIT ⚠",
			Color(1.0, 0.28, 0.22)
		)
		
		_set_subtitle(
			PORTRAIT_ARIA,
			"A.R.I.A.",
			"DEFENSE NETWORK AI",
			"[color=#ff3366]CRITICAL ALERT.[/color] Massive hyperspace rupture detected! Alien flagship—the [color=#ff3366]Sovereign Leviathan[/color]—has locked orbit directly above Artemis Base!",
			Color(1.0, 0.35, 0.5)
		)
	)
	
	# Cross-dissolve to Sovereign Leviathan in orbit over 0.5s, zoom for 2.2s
	anim_tween.parallel().tween_property(act2_charge, "modulate:a", 1.0, 0.5)
	anim_tween.parallel().tween_property(act2_charge, "scale", Vector2(1.025, 1.025), 2.2).set_trans(Tween.TRANS_SINE)
	
	# =========================================================================
	# ACT 2B: SUPER LASER CHARGING SEQUENCE (6.0s - 8.6s)
	# =========================================================================
	anim_tween.chain().tween_callback(func():
		if sfx_charge:
			sfx_charge.play()
		charge_arcs.emitting = true
		trauma = 0.45
		
		_set_ticker(
			"⚠ CRITICAL: TACHYON FLUX 1400% // PLANETARY SUPERWEAPON CHARGING ⚠",
			Color(1.0, 0.15, 0.2)
		)
		
		_set_subtitle(
			PORTRAIT_ARTEMIS,
			"EDF LUNAR COMMAND",
			"BASE ARTEMIS-9 // CISLUNAR SECTOR 4",
			"Their spinal array is glowing! Tachyon energy levels are off the scale! All personnel, EVACUATE—THEY'RE TARGETING THE BASE—",
			Color(1.0, 0.35, 0.25)
		)
	)
	
	anim_tween.parallel().tween_property(act2_charge, "scale", Vector2(1.055, 1.055), 2.6).set_trans(Tween.TRANS_SINE)
	anim_tween.parallel().tween_property(self, "trauma", 0.8, 2.6)
	
	# =========================================================================
	# ACT 3: PLANETARY SUPER LASER STRIKE & BASE OBLITERATION (8.6s - 13.2s)
	# =========================================================================
	anim_tween.chain().tween_callback(func():
		charge_arcs.emitting = false
		if sfx_laser:
			sfx_laser.play()
		if sfx_rumble:
			sfx_rumble.play()
			
		trauma = 1.0 # Maximum violent shake
		
		# Blinding full-screen white flash
		impact_flash.color = Color(1.0, 1.0, 1.0, 1.0)
		var flash_tw = create_tween()
		flash_tw.tween_property(impact_flash, "color:a", 0.0, 0.75).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		
		# Sparks & blast fire burst
		blast_sparks.restart()
		blast_fire.restart()
		
		_set_ticker(
			"🚨 DIRECT HIT CONFIRMED // ARTEMIS BASE DESTROYED // SEISMIC MANTLE FRACTURE 🚨",
			Color(1.0, 0.1, 0.1)
		)
		
		_set_subtitle(
			PORTRAIT_ARIA,
			"A.R.I.A.",
			"DEFENSE NETWORK AI",
			"Catastrophic kinetic impact confirmed. [color=#ff3366]Artemis Base obliterated.[/color] Lunar mantle has fractured—massive orbital debris wave forming!",
			Color(1.0, 0.35, 0.5)
		)
	)
	
	# Reveal the nuclear-scale obliteration of the Moon Base
	anim_tween.parallel().tween_property(act3_blast, "modulate:a", 1.0, 0.2)
	anim_tween.parallel().tween_property(act3_blast, "scale", Vector2(1.05, 1.05), 4.6).set_trans(Tween.TRANS_SINE)
	
	# =========================================================================
	# ACT 4: LUNAR FRACTURE & METEOR STORM CASCADING TO EARTH (13.2s - 17.8s)
	# =========================================================================
	anim_tween.chain().tween_callback(func():
		_set_ticker(
			"🚨 PLANETARY DEFENSE EMERGENCY: SCRAMBLE ALL EARTH INTERCEPTORS 🚨",
			Color(1.0, 0.75, 0.2)
		)
		
		_spawn_flying_meteors(8)
		
		_set_subtitle(
			PORTRAIT_REYES,
			"DR. SARAH REYES",
			"CHIEF CYBERNETICS // EDF COMMAND",
			"Cole, our moon base is gone! The blast shattered the lunar mantle—a massive meteor storm is crashing into Earth's orbit! [color=#ffcc00]Scramble your ship immediately![/color]",
			Color(1.0, 0.8, 0.25)
		)
	)
	
	# Cross-dissolve into the fractured Moon raining debris toward Earth
	anim_tween.parallel().tween_property(act4_debris, "modulate:a", 1.0, 0.7)
	anim_tween.parallel().tween_property(act4_debris, "scale", Vector2(1.04, 1.04), 4.6).set_trans(Tween.TRANS_SINE)
	
	# Fade out smoothly into Chapter 1
	anim_tween.chain().tween_property(fade_overlay, "color:a", 1.0, 0.9)
	anim_tween.chain().tween_callback(_on_cutscene_finished)

func _set_ticker(text: String, color: Color):
	if ticker_text:
		ticker_text.text = text
		ticker_text.add_theme_color_override("font_color", color)
	if icon_l:
		icon_l.add_theme_color_override("font_color", color)
	if icon_r:
		icon_r.add_theme_color_override("font_color", color)
		
	# Ticker pulse animation
	var pulse = create_tween()
	pulse.tween_property(ticker_banner, "modulate", Color(1.3, 1.3, 1.3, 1.0), 0.15)
	pulse.tween_property(ticker_banner, "modulate", Color(1.0, 1.0, 1.0, 1.0), 0.2)

func _set_subtitle(portrait_tex: Texture2D, speaker: String, tag: String, text: String, color: Color):
	if portrait_rect and portrait_tex:
		portrait_rect.texture = portrait_tex
	if speaker_name_label:
		speaker_name_label.text = speaker
		speaker_name_label.add_theme_color_override("font_color", color)
	if speaker_tag_label:
		speaker_tag_label.text = tag
	if subtitle_content:
		subtitle_content.text = text
		
	subtitle_bar.scale = Vector2(1.02, 1.02)
	var tw = create_tween()
	tw.tween_property(subtitle_bar, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_SINE)

func _spawn_flying_meteors(count: int):
	for i in range(count):
		var s = Sprite2D.new()
		s.texture = METEOR_TEXTURES[i % METEOR_TEXTURES.size()]
		# Spawn in upper-right quadrant near fractured Moon
		s.position = Vector2(
			randf_range(800.0, 1250.0),
			randf_range(60.0, 300.0)
		)
		s.scale = Vector2(0.25, 0.25)
		s.rotation = randf_range(0, TAU)
		s.modulate = Color(1.0, 0.85, 0.7, 0.95)
		meteors_container.add_child(s)
		
		# Drift downwards and leftwards toward Earth in the foreground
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

func _skip_cutscene():
	if is_skipping:
		return
	is_skipping = true
	
	if anim_tween and anim_tween.is_valid():
		anim_tween.kill()
		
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
