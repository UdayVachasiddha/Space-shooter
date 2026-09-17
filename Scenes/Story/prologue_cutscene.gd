extends Control

@onready var earth_sprite = $EarthContainer/EarthOrbitSprite
@onready var mothership = $MothershipContainer
@onready var warning_panel = $HUD/WarningPanel
@onready var warning_title = $HUD/WarningPanel/HBox/WarningTitle
@onready var skip_prompt = $HUD/SkipPrompt
@onready var fade_overlay = $FadeOverlay
@onready var bgm = $BGM
@onready var sfx_warp = $AudioWarp
@onready var sfx_rumble = $AudioRumble
@onready var sfx_alarm = $AudioAlarm
@onready var jets_left = $EscortJetsLeft
@onready var jets_right = $EscortJetsRight

var is_skipping: bool = false
var anim_tween: Tween

func _ready():
	fade_overlay.color = Color(0, 0, 0, 1)
	warning_panel.modulate.a = 0.0
	
	_setup_earth_texture()
	
	if bgm:
		bgm.volume_db = -8.0
		bgm.play()
		
	# Start Cinematic Animation Sequence
	_start_cinematic()

func _setup_earth_texture():
	if not earth_sprite:
		return
	var path = "res://Graphics/Backgrounds/earth_globe.png"
	if ResourceLoader.exists(path):
		var res = load(path)
		if res:
			earth_sprite.texture = res
			return
	var abs_path = ProjectSettings.globalize_path(path)
	if FileAccess.file_exists(path):
		var img = Image.load_from_file(abs_path)
		if img:
			earth_sprite.texture = ImageTexture.create_from_image(img)

func _process(delta):
	if earth_sprite:
		earth_sprite.rotation += delta * 0.01

func _input(event):
	if is_skipping:
		return
	if event.is_action_pressed("ui_accept") or event.is_action_pressed("ui_select") or (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT) or (event is InputEventKey and event.pressed and (event.keycode == KEY_SPACE or event.keycode == KEY_ENTER or event.keycode == KEY_ESCAPE)):
		_skip_cutscene()

func _start_cinematic():
	anim_tween = create_tween()
	
	# 1. Fade in from black to space view
	anim_tween.tween_property(fade_overlay, "color:a", 0.0, 1.2)
	
	# 2. Warp flash sound and camera rumble as Leviathan emerges from hyperspace
	anim_tween.chain().tween_callback(func():
		if sfx_warp:
			sfx_warp.play()
		if sfx_rumble:
			sfx_rumble.play()
	)
	
	# 3. Warning banner entrance: pop in with alert pulses
	anim_tween.tween_property(warning_panel, "modulate:a", 1.0, 0.4)
	anim_tween.tween_callback(func():
		if sfx_alarm:
			sfx_alarm.play()
		_pulse_warning_panel()
	)
	
	# 4. Mothership and escort jets descent towards Earth
	# Position moves smoothly from deep space (-180y) to menacing low orbit (370y)
	anim_tween.parallel().tween_property(mothership, "position:y", 210.0, 5.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	anim_tween.parallel().tween_property(mothership, "scale", Vector2(1.15, 1.15), 5.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	
	# Escort jets flank on both sides
	anim_tween.parallel().tween_property(jets_left, "position:y", 250.0, 5.2).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	anim_tween.parallel().tween_property(jets_right, "position:y", 250.0, 5.2).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	
	# 5. Brief ominous pause in orbit before transitioning
	anim_tween.chain().tween_interval(1.2)
	
	# 6. Fade out to Chapter 1
	anim_tween.chain().tween_property(fade_overlay, "color:a", 1.0, 0.9)
	anim_tween.chain().tween_callback(_on_cutscene_finished)

func _pulse_warning_panel():
	var pulse = create_tween().set_loops(6)
	pulse.tween_property(warning_panel, "modulate", Color(1.0, 0.4, 0.4, 1.0), 0.25)
	pulse.tween_property(warning_panel, "modulate", Color(1.0, 1.0, 1.0, 1.0), 0.25)

func _skip_cutscene():
	if is_skipping:
		return
	is_skipping = true
	if anim_tween and anim_tween.is_valid():
		anim_tween.kill()
		
	var fade_out = create_tween()
	if bgm:
		fade_out.parallel().tween_property(bgm, "volume_db", -35.0, 0.35)
	fade_out.parallel().tween_property(fade_overlay, "color:a", 1.0, 0.35)
	fade_out.chain().tween_callback(_on_cutscene_finished)

func _on_cutscene_finished():
	Global.is_story_mode = true
	Global.current_story_chapter = 1
	get_tree().change_scene_to_file("res://Scenes/Story/story_level.tscn")
