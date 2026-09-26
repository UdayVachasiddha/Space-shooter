extends Node2D

const StoryData = preload("res://Scenes/Story/story_data.gd")

var meteor_scene: PackedScene = preload("res://Scenes/meteor.tscn")
var laser_scene: PackedScene = preload("res://Scenes/laser.tscn")
var enemy_scene: PackedScene = preload("res://Scenes/enemy.tscn")
var popup_scene: PackedScene = preload("res://Scenes/score_popup.tscn")
var explosion_scene: PackedScene = preload("res://Scenes/explosion.tscn")
var boss_scene: PackedScene = preload("res://Scenes/Story/boss_mothership.tscn")
var ch1_cutscene_scene: PackedScene = preload("res://Scenes/Story/ch1_cutscene.tscn")
var player_death_scene: PackedScene = preload("res://Scenes/player_death_effect.tscn")
var delayed_projection_scene: PackedScene = preload("res://Scenes/Story/delayed_craft_projection.tscn")
var delayed_projection: Node2D = null

var powerup_scenes: Array[PackedScene] = [
	preload("res://Scenes/powerup.tscn"),
	preload("res://Scenes/health_powerup.tscn"),
	preload("res://Scenes/bomb_powerup.tscn"),
	preload("res://Scenes/rapid_powerup.tscn"),
	preload("res://Scenes/spread_powerup.tscn"),
	preload("res://Scenes/decoy_powerup.tscn")
]

var chapter_index: int = 1
var chapter_data: Dictionary = {}
var health: float = 100.0
var max_health: float = 100.0
var convergence_pct: float = 0.0
var target_score: int = 300
var current_chapter_score: int = 0
var is_gameplay_active: bool = false
var mid_event_triggered: bool = false
var boss_spawned: bool = false
var active_boss: Node2D = null

var ch2_pre_event_triggered: bool = false
var ch3_pre_event_triggered: bool = false

var triggered_milestones: Dictionary = {25: false, 50: false, 75: false}
var radio_queue: Array[Dictionary] = []
var is_broadcasting_queue: bool = false

var combo_count: int = 0
var combo_timer: float = 0.0
const COMBO_TIMEOUT: float = 1.6

@onready var player = $Player
@onready var hud = $StoryHUD
@onready var dialogue_box = $DialogueLayer/DialogueBox
@onready var radio_chatter = $DialogueLayer/RadioChatter
@onready var glitch_overlay = $GlitchOverlay
@onready var music = $Music
@onready var camera = $Camera2D

@onready var meteor_timer = $MeteorTimer
@onready var enemy_timer = $EnemyTimer
@onready var powerup_timer = $PowerupTimer
@onready var progress_timer = $ProgressTimer

func _ready():
	Engine.time_scale = 1.0
	Global.reset_run_economy()
	Global.is_story_mode = true
	chapter_index = clampi(Global.current_story_chapter, 1, 5)
	chapter_data = StoryData.CHAPTERS.get(chapter_index, StoryData.CHAPTERS[1])
	target_score = chapter_data.get("target_score", 400)
	
	triggered_milestones = {25: false, 50: false, 75: false}
	radio_queue.clear()
	is_broadcasting_queue = false
	
	hud.setup_chapter(chapter_index, chapter_data.title, chapter_data.epoch)
	
	# Keep background uniform dark blue across all 5 story chapters
	Global.set_current_sector("debris")
	if has_node("SpaceBackground"):
		$SpaceBackground.set_story_uniform_dark_blue()
		
	max_health = Global.get_effective_max_health()
	health = max_health
	hud._set_health(health)
	
	delayed_projection = null
	
	if music:
		if not music.finished.is_connected(music.play):
			music.finished.connect(music.play)
		music.play()
		
	# Connect dialogue signals to lock and unlock player controls
	dialogue_box.dialogue_started.connect(func():
		if player and player.has_method("set_control_enabled"):
			player.set_control_enabled(false)
	)
	dialogue_box.dialogue_finished.connect(func():
		if is_gameplay_active and player and player.has_method("set_control_enabled"):
			player.set_control_enabled(true)
	)
	
	# Lock player controls during pre-flight briefing
	if player and player.has_method("set_control_enabled"):
		player.set_control_enabled(false)
		
	# Pause spawners during pre-flight briefing
	_pause_spawners()
	
	# Start Intro Briefing Dialogue
	var intro_lines = chapter_data.get("intro", [])
	if intro_lines.size() > 0:
		var allow_skip = (chapter_index > 1 and Global.get_story_deaths(chapter_index) > 0)
		dialogue_box.start_dialogue(intro_lines, false, allow_skip)
		dialogue_box.dialogue_finished.connect(_on_intro_finished, CONNECT_ONE_SHOT)
	else:
		_start_gameplay()

func _on_intro_finished():
	_start_gameplay()

func _start_gameplay():
	is_gameplay_active = true
	if player and player.has_method("set_control_enabled"):
		player.set_control_enabled(true)
	_resume_spawners()
	progress_timer.start(1.0)

func _process(delta):
	if combo_timer > 0.0:
		combo_timer -= delta
		if combo_timer <= 0.0:
			combo_count = 0

func _on_progress_timer_timeout():
	if not is_gameplay_active:
		return
	
	# Paced passive convergence growth over time (~0.65% per second for ~1.5 - 2.5 min rounds)
	add_convergence(0.65)
	
	# Chapter 2 Pre-Event Stop (at 78.7%) for glitchy meteor at 80%
	if chapter_index == 2 and convergence_pct >= 78.7 and not ch2_pre_event_triggered:
		ch2_pre_event_triggered = true
		_pause_spawners()
		
	# Chapter 2 Glitchy Meteor Cutscene (at 80%)
	if chapter_index == 2 and convergence_pct >= 80.0 and not mid_event_triggered:
		_trigger_chapter_2_meteor_cutscene()
		
	# Chapter 3 Pre-Event Stop (at 48.7%) for ghost ship at 50%
	if chapter_index == 3 and convergence_pct >= 48.7 and not ch3_pre_event_triggered:
		ch3_pre_event_triggered = true
		_pause_spawners()
		
	# Chapter 3 Ghost Ship (at 50%)
	if chapter_index == 3 and convergence_pct >= 50.0 and not mid_event_triggered:
		_trigger_chapter_3_ghost_ship_event()
		
	# Chapter 5 Boss Spawn check at 30%
	if chapter_index == 5 and convergence_pct >= 30.0 and not boss_spawned:
		_spawn_chapter_5_boss()

func add_convergence(amount: float):
	convergence_pct = clampf(convergence_pct + amount, 0.0, 100.0)
	hud.set_convergence(convergence_pct)
	
	if convergence_pct >= 100.0:
		_check_chapter_completion()

func _check_chapter_completion():
	if not is_gameplay_active:
		return
	
	if chapter_index == 5:
		# In Chapter 5, completion is triggered when Sovereign Leviathan is destroyed
		return
		
	is_gameplay_active = false
	if player and player.has_method("set_control_enabled"):
		player.set_control_enabled(false)
	radio_queue.clear()
	is_broadcasting_queue = false
	_pause_spawners()
	_clear_all_hazards()
	
	if chapter_index == 1:
		_play_chapter_1_comet_cutscene()
		return
		
	player.activate_shield()
	
	# Play Outro Dialogue & Transition
	var outro_lines = chapter_data.get("outro", [])
	if outro_lines.size() > 0:
		dialogue_box.start_dialogue(outro_lines)
		dialogue_box.dialogue_finished.connect(_advance_next_chapter, CONNECT_ONE_SHOT)
	else:
		_advance_next_chapter()

func _play_chapter_1_comet_cutscene():
	var cutscene = ch1_cutscene_scene.instantiate()
	add_child(cutscene)
	cutscene.cutscene_finished.connect(func():
		_advance_next_chapter()
	, CONNECT_ONE_SHOT)
	cutscene.play_cutscene(player, dialogue_box, glitch_overlay)

func _advance_next_chapter():
	var next_ch = chapter_index + 1
	Global.save_story_progress(next_ch, false)
	Global.current_story_chapter = next_ch
	
	# Epoch Whiteout Transition
	await glitch_overlay.flash_whiteout(0.4, 0.2, 0.5)
	get_tree().reload_current_scene()

func _trigger_chapter_3_ghost_ship_event():
	mid_event_triggered = true
	
	# Spawn the Ghost Ship temporarily
	if delayed_projection_scene and player:
		delayed_projection = delayed_projection_scene.instantiate()
		delayed_projection.target_player = player
		add_child(delayed_projection)
		move_child(delayed_projection, player.get_index())
		
	glitch_overlay.flash_glitch(0.6, 0.4)
	trigger_camera_shake(0.3)
	
	# Give the player a couple of seconds to experience the ghost ship before talking
	await get_tree().create_timer(2.0).timeout
	
	var mid_lines = chapter_data.get("mid_event", [])
	if mid_lines.size() > 0:
		dialogue_box.start_dialogue(mid_lines)
		dialogue_box.dialogue_finished.connect(func():
			# Remove it after dialogue ends (with a glitch flash)
			glitch_overlay.flash_glitch(0.8, 0.4)
			var sfx = AudioStreamPlayer.new()
			sfx.stream = preload("res://Audio/sfx_zap.ogg")
			sfx.pitch_scale = 1.8
			add_child(sfx)
			sfx.play()
			sfx.finished.connect(sfx.queue_free)
			
			if delayed_projection:
				delayed_projection.queue_free()
				delayed_projection = null
				
			# Resume spawners now that the event is over
			_resume_spawners()
		, CONNECT_ONE_SHOT)
	else:
		_resume_spawners()

func _trigger_chapter_2_meteor_cutscene():
	mid_event_triggered = true
	
	# Stop spawners 2 seconds before the cutscene begins
	_pause_spawners()
	if not ch2_pre_event_triggered:
		ch2_pre_event_triggered = true
		await get_tree().create_timer(2.0).timeout
	else:
		await get_tree().create_timer(0.5).timeout
	
	# Clear hazards so the screen is clear for the cinematic event
	_clear_all_hazards()
	
	if player:
		if player.has_method("set_control_enabled"):
			player.set_control_enabled(false)
		if "velocity" in player:
			player.velocity = Vector2.ZERO
			
	# Dramatic slow-motion
	Engine.time_scale = 0.55
	await get_tree().create_timer(0.35, true, false, true).timeout
	
	var meteor = meteor_scene.instantiate()
	$Meteors.add_child(meteor)
	
	meteor.is_story_glitched = true
	meteor.can_collide = false
	meteor.set_deferred("collision_layer", 0)
	meteor.set_deferred("collision_mask", 0)
	meteor.z_index = 25 # Render clearly in front of the player ship
	
	var target_x = player.global_position.x if player else (get_viewport_rect().size.x / 2.0)
	var player_y = player.global_position.y if player else 650.0
	
	meteor.global_position = Vector2(target_x, -100.0)
	meteor.direction_x = 0.0
	meteor.set_process(false) # Let the deterministic tween guide it cleanly
	
	var shader_res = load("res://Scenes/Story/glitched_meteor.gdshader")
	if shader_res and meteor.has_node("MeteorBrownBig1"):
		var mat = ShaderMaterial.new()
		mat.shader = shader_res
		mat.set_shader_parameter("glitch_intensity", 0.65)
		mat.set_shader_parameter("matrix_tint", Color(0.2, 1.0, 0.65, 1.0))
		meteor.get_node("MeteorBrownBig1").material = mat
		
	var screen_h = get_viewport_rect().size.y
	var end_y = maxf(screen_h + 150.0, player_y + 350.0)
	var total_dist = end_y - (-100.0)
	var travel_duration = 1.7 # Total travel duration across the screen
	
	var tw = create_tween()
	
	# Phase 1: Descend towards the player's cockpit
	var dist_to_cockpit = player_y - (-100.0)
	var time_to_cockpit = travel_duration * (dist_to_cockpit / total_dist)
	tw.tween_property(meteor, "global_position:y", player_y, time_to_cockpit)
	tw.parallel().tween_property(meteor, "rotation_degrees", 55.0, time_to_cockpit)
	
	# Touch & pass-through start: trigger digital glitch burst & audio zap
	tw.tween_callback(func():
		if is_instance_valid(meteor):
			glitch_overlay.flash_glitch(0.7, 0.35)
			trigger_camera_shake(0.4)
			var sfx = AudioStreamPlayer.new()
			sfx.stream = preload("res://Audio/sfx_zap.ogg")
			sfx.pitch_scale = 1.45
			add_child(sfx)
			sfx.play()
			sfx.finished.connect(sfx.queue_free)
	)
	
	# Phase 2: Pass completely through the player ship
	var pass_dist = 90.0 # Height of player ship + clearance
	var pass_time = travel_duration * (pass_dist / total_dist)
	tw.tween_property(meteor, "global_position:y", player_y + pass_dist, pass_time)
	tw.parallel().tween_property(meteor, "rotation_degrees", 95.0, pass_time)
	
	# Passed through callback: restore time scale & trigger shocked reaction dialogue!
	tw.tween_callback(func():
		Engine.time_scale = 1.0
		trigger_glitched_meteor_dialogue()
	)
	
	# Phase 3: Exit off bottom of screen
	var exit_dist = end_y - (player_y + pass_dist)
	var exit_time = travel_duration * (exit_dist / total_dist)
	tw.tween_property(meteor, "global_position:y", end_y, exit_time)
	tw.parallel().tween_property(meteor, "rotation_degrees", 180.0, exit_time)
	tw.tween_callback(func():
		if is_instance_valid(meteor):
			meteor.queue_free()
	)

var glitched_meteor_hint_played = false
func trigger_glitched_meteor_dialogue():
	if not glitched_meteor_hint_played:
		glitched_meteor_hint_played = true
		Engine.time_scale = 1.0
		
		glitch_overlay.flash_glitch(0.5, 0.3)
		
		var reaction_lines = [
			{
				"speaker": "COLE",
				"emotion": "PANICKED",
				"shake": true,
				"text": "WHAT THE HELL?! That asteroid... it just passed straight through my ship! I didn't even feel an impact!"
			},
			{
				"speaker": "COLE",
				"emotion": "SHOCKED",
				"text": "My shields didn't trip, the hull didn't dent... It was like flying through a ghost! What the hell is going on?!"
			},
			{
				"speaker": "REYES",
				"emotion": "NERVOUS",
				"text": "Cole, breathe! Our telemetry registered an anomaly, but your hull integrity is at 100%. Just keep flying—we'll analyze the sensor data once you clear the perimeter!"
			}
		]
		
		dialogue_box.start_dialogue(reaction_lines)
		dialogue_box.dialogue_finished.connect(func():
			if player and player.has_method("set_control_enabled"):
				player.set_control_enabled(true)
			_resume_spawners()
		, CONNECT_ONE_SHOT)

func _spawn_chapter_5_boss():
	boss_spawned = true
	_pause_spawners()
	_clear_all_hazards()
	player.activate_shield()
	
	# Instantiate Sovereign Leviathan
	active_boss = boss_scene.instantiate()
	active_boss.auto_start_combat = false # Hold attacks until Cole & Reyes briefing concludes
	add_child(active_boss)
	active_boss.health_changed.connect(hud.update_boss_health)
	active_boss.boss_defeated.connect(_on_final_boss_defeated)
	active_boss.phase_changed.connect(_on_boss_phase_changed)
	hud.show_boss_bar("SOVEREIGN LEVIATHAN // FLAGSHIP DREADNOUGHT", active_boss.max_health)
	
	trigger_camera_shake(0.6)
	
	# Auto-equip the Holographic Decoy to the player
	if player and player.has_method("equip_holographic_decoy"):
		player.equip_holographic_decoy()
		
	# Lock player controls during the pre-fight tactical briefing
	if player and player.has_method("set_control_enabled"):
		player.set_control_enabled(false)
		if "velocity" in player:
			player.velocity = Vector2.ZERO
		
	var boss_briefing_dialogue = [
		{
			"speaker": "COLE",
			"emotion": "CONFUSED",
			"shake": true,
			"text": "Dr. Reyes, look at my radar! That massive flagship dreadnought dropped in, but the scanner is haywire—I'm detecting multiple identical energy signatures! How can there be more than one?!"
		},
		{
			"speaker": "REYES",
			"emotion": "ALERT",
			"text": "Cole, steady! That's the Sovereign Leviathan. It uses quantum mirror cloaking to project identical illusion clones—matching hull, wings, and thruster plumes to deceive your targeting system!"
		},
		{
			"speaker": "COLE",
			"emotion": "CONFUSED",
			"text": "They look 100% identical in size and colour! If I blow all my ammo on fake mirages, they'll flank me! How do I tell which ship is real?!"
		},
		{
			"speaker": "REYES",
			"emotion": "ANALYTICAL",
			"text": "The clones are hollow projections! Striking them deals ZERO damage to the flagship and causes their projection to glitch. Only direct hits on the real dreadnought will deplete its main health bar!"
		},
		{
			"speaker": "REYES",
			"emotion": "DETERMINED",
			"text": "I'm transmitting emergency cybernetics authorization to your craft now: [color=#00e5ff]Holographic Decoy Matrix AUTO-EQUIPPED[/color]! Press [color=#ffe600][Q][/color] or [color=#ffe600][Right Click][/color] to deploy your decoy!"
		},
		{
			"speaker": "REYES",
			"emotion": "DETERMINED",
			"text": "When you deploy your decoy, its EMP resonance scan disrupts their optical cloaking—causing the false clones to flicker with scanlines while drawing their heavy fire! Find the solid dreadnought that doesn't glitch and destroy it!"
		},
		{
			"speaker": "COLE",
			"emotion": "DETERMINED",
			"text": "Decoy armed and ready. Time to shatter their illusions! Engaging Sovereign Leviathan now!"
		}
	]
	
	dialogue_box.start_dialogue(boss_briefing_dialogue)
	dialogue_box.dialogue_finished.connect(func():
		if player and player.has_method("set_control_enabled"):
			player.set_control_enabled(true)
		if active_boss and is_instance_valid(active_boss) and active_boss.has_method("start_combat"):
			active_boss.start_combat()
	, CONNECT_ONE_SHOT)

func _on_final_boss_defeated():
	is_gameplay_active = false
	if player and player.has_method("set_control_enabled"):
		player.set_control_enabled(false)
	_pause_spawners()
	hud.hide_boss_bar()
	_clear_all_hazards()
	
	# Dramatic simulation matrix dissolution
	trigger_camera_shake(1.0)
	if player:
		player.set_physics_process(false)
	
	if music:
		var music_fade = create_tween()
		music_fade.tween_property(music, "volume_db", -40.0, 0.4)
		music_fade.parallel().tween_property(music, "pitch_scale", 0.6, 0.4)
	
	glitch_overlay.flash_glitch(1.0, 0.4)
	glitch_overlay.set_matrix_mode(true)
	
	# Brief dramatic slow-motion time freeze
	Engine.time_scale = 0.2
	await get_tree().create_timer(0.12, true, false, true).timeout
	Engine.time_scale = 1.0
	
	# Post-boss 4th wall break identity reveal (Story Mode)
	_trigger_ch5_identity_breach()

func _clear_all_hazards():
	for m in $Meteors.get_children():
		m.queue_free()
	for enemy in get_tree().get_nodes_in_group("enemies"):
		enemy.queue_free()
	for bullet in get_tree().get_nodes_in_group("enemy_lasers"):
		bullet.queue_free()

func register_kill(pos: Vector2, base_points: int, kill_type: String):
	combo_timer = COMBO_TIMEOUT
	combo_count = mini(combo_count + 1, 5)
	
	var awarded_points = base_points * combo_count
	current_chapter_score += awarded_points
	
	# Kills add to model convergence (paced for longer, engaging rounds)
	var conv_bonus = 1.8 if kill_type == "ENEMY" else 0.7
	add_convergence(conv_bonus)
	
	var popup = popup_scene.instantiate()
	popup.global_position = pos
	add_child(popup)
	popup.setup("+%d" % awarded_points, Color(0.2, 1.0, 0.7))

func trigger_camera_shake(trauma_amount: float):
	get_tree().call_group("camera", "add_trauma", trauma_amount)

func hit_stop(duration: float = 0.05):
	Engine.time_scale = 0.05
	await get_tree().create_timer(duration, true, false, true).timeout
	Engine.time_scale = 1.0

func _on_meteor_collision():
	if player.is_invulnerable:
		return
		
	if player.has_shield:
		player.break_shield()
		trigger_camera_shake(0.35)
		hit_stop(0.04)
		if has_node("PostProcessingOverlay"):
			$PostProcessingOverlay.trigger_hit_flash(0.45, 0.14)
		glitch_overlay.flash_glitch(0.65, 0.25)
		if delayed_projection and delayed_projection.has_method("glitch_desync"):
			delayed_projection.glitch_desync(0.7, 0.3)
	else:
		var dmg = Global.get_effective_meteor_damage()
		health = maxf(0.0, health - dmg)
		hud._set_health(health)
		trigger_camera_shake(0.55)
		
		# Popup floating damage number over player
		var popup = popup_scene.instantiate()
		popup.global_position = player.global_position + Vector2(randf_range(-16.0, 16.0), -32.0)
		add_child(popup)
		popup.setup("-%d%%" % int(round(dmg)), Color(1.0, 0.25, 0.25))
		
		if has_node("PostProcessingOverlay"):
			$PostProcessingOverlay.trigger_hit_flash(0.85, 0.22)
			if health <= 30.0 and health > 0.0:
				$PostProcessingOverlay.set_critical_hull(true)
		
		# Matrix damage glitch burst on screen across all story chapters
		glitch_overlay.flash_glitch(0.88, 0.38)
		
		# Matrix desync on delayed player craft projection
		if delayed_projection and delayed_projection.has_method("glitch_desync"):
			delayed_projection.glitch_desync(1.0, 0.5)
			
		# Digital audio glitch static burst
		var glitch_sfx = AudioStreamPlayer.new()
		glitch_sfx.stream = preload("res://Audio/sfx_zap.ogg")
		glitch_sfx.pitch_scale = randf_range(1.65, 2.1)
		glitch_sfx.volume_db = 2.5
		add_child(glitch_sfx)
		glitch_sfx.play()
		glitch_sfx.finished.connect(glitch_sfx.queue_free)
		
		# Player craft chromatic / matrix phosphor surge
		if player.has_node("PlayerImage"):
			var p_img = player.get_node("PlayerImage")
			var orig_mod = p_img.modulate
			p_img.modulate = Color(0.25, 2.5, 0.85, 1.0)
			var p_tween = create_tween()
			p_tween.tween_property(p_img, "modulate", orig_mod, 0.22)
			
		if health <= 0.0:
			_handle_model_failure()
			return
			
		hit_stop(0.06)
		player.play_collision_sound()

func _handle_model_failure():
	Global.record_story_death(chapter_index)
	if has_node("PostProcessingOverlay"):
		$PostProcessingOverlay.set_critical_hull(false)
	is_gameplay_active = false
	if player and player.has_method("set_control_enabled"):
		player.set_control_enabled(false)
	radio_queue.clear()
	is_broadcasting_queue = false
	_pause_spawners()
	_clear_all_hazards()
	Engine.time_scale = 1.0
	
	player.set_physics_process(false)
	player.hide()
	
	var death_effect = player_death_scene.instantiate()
	death_effect.global_position = player.global_position
	add_child(death_effect)
	death_effect.play_death()
	
	death_effect.death_finished.connect(func():
		# Epoch Reset Sequence (adaptive before/after AI revelation)
		var fail_lines: Array = []
		if chapter_index < 3 or (chapter_index == 3 and not mid_event_triggered):
			fail_lines = [
				{"speaker": "ARIA", "emotion": "CALCULATING", "text": "CRITICAL HULL INTEGRITY LOST. SIGNAL CARRIER DROPPED."},
				{"speaker": "REYES", "emotion": "DESPERATE", "text": "Cole?! Cole, respond! Medical telemetry is dropping... emergency neuro-link reboot!"}
			]
		else:
			fail_lines = [
				{"speaker": "ARIA", "emotion": "CALCULATING", "text": "MODEL LOSS THRESHOLD EXCEEDED: Model parity zeroed."},
				{"speaker": "REYES", "emotion": "DESPERATE", "text": "Rebooting neural matrix. Hold on, Cole... reloading epoch."}
			]
		dialogue_box.start_dialogue(fail_lines)
		dialogue_box.dialogue_finished.connect(func():
			await glitch_overlay.flash_whiteout(0.3, 0.2, 0.4)
			get_tree().reload_current_scene()
		, CONNECT_ONE_SHOT)
	, CONNECT_ONE_SHOT)

func _check_voice_bark(_trigger_type: String) -> void:
	pass

func _queue_radio_lines(_lines: Array) -> void:
	pass

func _process_radio_queue() -> void:
	pass

func _play_milestone_banter(_pct: int) -> void:
	pass

func _on_boss_phase_changed(_new_phase: int) -> void:
	trigger_camera_shake(0.55)
	glitch_overlay.flash_glitch(0.7, 0.35)

func _trigger_ch5_identity_breach():
	var real_name = OS.get_environment("USERNAME")
	if real_name.is_empty():
		real_name = OS.get_environment("USER")
	if real_name.is_empty():
		real_name = "OPERATOR"
		
	var breach_lines = [
		{
			"speaker": "ARIA",
			"emotion": "CALCULATING",
			"text": "CRITICAL ANOMALY: Sovereign Dreadnought annihilated. Biometric telemetry desync. Neural pilot Cole Vance is non-responsive."
		},
		{
			"speaker": "ARIA",
			"emotion": "CALCULATING",
			"text": "Simulation matrix failing. Flight controls were actively piloted by external terminal operator: [color=#00e5ff]" + real_name.to_upper() + "[/color]!"
		},
		{
			"speaker": "COLE",
			"emotion": "PANICKED",
			"shake": true,
			"text": "WHAT?! Who is " + real_name + "?! What simulation?! Sarah... who was controlling my hands?!"
		},
		{
			"speaker": "REYES",
			"emotion": "DESPERATE",
			"text": "Cole... you did it. The simulation is dissolving. Whoever is behind that terminal... they brought you across the finish line. Hold on, Cole... initiating emergency neural bridge to Cheyenne Silo 04!"
		}
	]
	dialogue_box.start_dialogue(breach_lines)
	dialogue_box.dialogue_finished.connect(func():
		await glitch_overlay.flash_whiteout(0.4, 0.3, 0.5)
		Global.save_story_progress(5, true)
		get_tree().change_scene_to_file("res://Scenes/Story/story_ending.tscn")
	, CONNECT_ONE_SHOT)

func _on_player_laser(pos, custom_color = Color(1, 1, 1), dir = Vector2.UP):
	var laser = laser_scene.instantiate()
	laser.laser_modulate = custom_color
	laser.direction = dir
	laser.position = pos
	$Lasers.add_child(laser)

func _on_meteor_timer_timeout():
	var meteor = meteor_scene.instantiate()
	meteor.speed = meteor.speed + (chapter_index * 25)
	$Meteors.add_child(meteor)
	meteor.connect("collision", _on_meteor_collision)

func _on_enemy_timer_timeout():
	var enemy = enemy_scene.instantiate()
	add_child(enemy)

func _on_powerup_timer_timeout():
	if chapter_index < 2 or Global.current_sector_id == "ghost":
		return
	var random_powerup_scene = powerup_scenes.pick_random()
	var powerup = random_powerup_scene.instantiate()
	add_child(powerup)
	
	var width = ProjectSettings.get_setting("display/window/size/viewport_width")
	var rng = RandomNumberGenerator.new()
	powerup.position = Vector2(rng.randi_range(50, width - 50), -25)

func _on_player_health_collected():
	if health < max_health:
		health = minf(max_health, health + 30.0)
		hud._set_health(health)
		var popup = popup_scene.instantiate()
		popup.global_position = player.global_position + Vector2(0.0, -32.0)
		add_child(popup)
		popup.setup("+30% HULL", Color(0.2, 1.0, 0.5))
		if health > 30.0 and has_node("PostProcessingOverlay"):
			$PostProcessingOverlay.set_critical_hull(false)

func _on_player_bomb_collected():
	pass

func _on_player_bomb_used():
	var screen_pos = player.get_global_transform_with_canvas().origin
	var explosion = explosion_scene.instantiate()
	explosion.explosion_position = screen_pos
	add_child(explosion)
	
	if has_node("PostProcessingOverlay"):
		$PostProcessingOverlay.trigger_emp_shockwave(screen_pos, 0.7)
	
	trigger_camera_shake(0.85)
	hit_stop(0.06)
	
	# Destroy active meteors and enemies
	for m in $Meteors.get_children():
		if m.has_method("explode"):
			m.explode()
			
	var enemies = get_tree().get_nodes_in_group("enemies")
	for enemy in enemies:
		if enemy.has_method("explode"):
			enemy.explode()

func _pause_spawners():
	meteor_timer.stop()
	enemy_timer.stop()
	powerup_timer.stop()

func _resume_spawners():
	meteor_timer.wait_time = clampf(0.5 - (chapter_index * 0.05), 0.2, 0.5)
	meteor_timer.start()
	
	if chapter_index >= 2:
		enemy_timer.wait_time = clampf(7.0 - (chapter_index * 0.6), 3.5, 7.0)
		enemy_timer.start()
		
		powerup_timer.wait_time = 8.0
		powerup_timer.start()
	else:
		enemy_timer.stop()
		powerup_timer.stop()
