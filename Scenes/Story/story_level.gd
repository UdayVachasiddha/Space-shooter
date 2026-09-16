extends Node2D

const StoryData = preload("res://Scenes/Story/story_data.gd")

var meteor_scene: PackedScene = preload("res://Scenes/meteor.tscn")
var laser_scene: PackedScene = preload("res://Scenes/laser.tscn")
var enemy_scene: PackedScene = preload("res://Scenes/enemy.tscn")
var popup_scene: PackedScene = preload("res://Scenes/score_popup.tscn")
var explosion_scene: PackedScene = preload("res://Scenes/explosion.tscn")
var boss_scene: PackedScene = preload("res://Scenes/Story/boss_mothership.tscn")
var ch1_cutscene_scene: PackedScene = preload("res://Scenes/Story/ch1_cutscene.tscn")
var prologue_cutscene_scene: PackedScene = preload("res://Scenes/Story/prologue_cutscene.tscn")
var player_death_scene: PackedScene = preload("res://Scenes/player_death_effect.tscn")
var revive_modal_scene: PackedScene = preload("res://Scenes/revive_modal.tscn")
var active_revive_modal: Node = null

var powerup_scenes: Array[PackedScene] = [
	preload("res://Scenes/powerup.tscn"),
	preload("res://Scenes/health_powerup.tscn"),
	preload("res://Scenes/bomb_powerup.tscn"),
	preload("res://Scenes/rapid_powerup.tscn"),
	preload("res://Scenes/spread_powerup.tscn")
]

var chapter_index: int = 1
var chapter_data: Dictionary = {}
var health: int = 3
var max_health: int = 3
var is_revive_pending: bool = false
var convergence_pct: float = 0.0
var target_score: int = 300
var current_chapter_score: int = 0
var is_gameplay_active: bool = false
var mid_event_triggered: bool = false
var boss_spawned: bool = false
var active_boss: Node2D = null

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
	
	var sector_for_chapter = "debris"
	match chapter_index:
		1: sector_for_chapter = "debris"
		2: sector_for_chapter = "cygnus"
		3: sector_for_chapter = "corona"
		4, 5: sector_for_chapter = "void"
	Global.set_current_sector(sector_for_chapter)
	if has_node("SpaceBackground"):
		$SpaceBackground.set_sector_instant(sector_for_chapter)
		
	max_health = Global.get_effective_max_health()
	health = max_health
	hud._set_health(health)
	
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
	
	# Temporary Dialogue Simulation Overlay (ignored when file deleted or mode 0)
	_setup_debug_simulation_overlay()
	
	# Check if Prologue Cutscene should play (Chapter 1 first run)
	if chapter_index == 1 and not Global.prologue_seen:
		_play_prologue_cutscene()
	else:
		_start_intro_briefing()

func _play_prologue_cutscene() -> void:
	if music and music.playing:
		music.stop()
	if player:
		player.hide()
		if player.has_method("set_control_enabled"):
			player.set_control_enabled(false)
	if hud:
		hud.hide()
		
	var cutscene = prologue_cutscene_scene.instantiate()
	add_child(cutscene)
	cutscene.cutscene_finished.connect(func():
		Global.prologue_seen = true
		if music and not music.playing:
			music.play()
		if player:
			player.show()
		if hud:
			hud.show()
		_start_intro_briefing()
	, CONNECT_ONE_SHOT)

func _start_intro_briefing() -> void:
	var intro_lines = chapter_data.get("intro", [])
	if intro_lines.size() > 0:
		# Skip All is strictly ONLY for Chapter > 1 AND if player has died at least once in this chapter
		var allow_skip = (chapter_index > 1) and (Global.get_chapter_deaths(chapter_index) >= 1)
		dialogue_box.start_dialogue(intro_lines, false, allow_skip)
		dialogue_box.dialogue_finished.connect(_on_intro_finished, CONNECT_ONE_SHOT)
	else:
		_start_gameplay()

func _setup_debug_simulation_overlay() -> void:
	if ResourceLoader.exists("res://Scenes/Story/story_debug_overlay.gd"):
		var script = load("res://Scenes/Story/story_debug_overlay.gd")
		if script:
			var overlay = script.new()
			add_child(overlay)
			overlay.setup(self, dialogue_box)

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
	
	# Chapter 3 Mid-Event check at 50% (screen-cleared safe cutscene)
	if chapter_index == 3 and convergence_pct >= 50.0 and not mid_event_triggered:
		_trigger_chapter_3_revelation()
		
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
	
	if player and player.has_method("activate_shield"):
		player.activate_shield()
	
	# Chapter 1 Asteroid Hit Cutscene
	if chapter_index == 1:
		_play_chapter_1_comet_cutscene()
		return
		
	# Play Outro Dialogue & Transition
	var outro_lines = chapter_data.get("outro", [])
	if outro_lines.size() > 0:
		dialogue_box.start_dialogue(outro_lines, false, false)
		dialogue_box.dialogue_finished.connect(_advance_next_chapter, CONNECT_ONE_SHOT)
	else:
		_advance_next_chapter()

func _play_chapter_1_comet_cutscene():
	is_gameplay_active = false
	if player and player.has_method("set_control_enabled"):
		player.set_control_enabled(false)
	radio_queue.clear()
	is_broadcasting_queue = false
	_pause_spawners()
	_clear_all_hazards()
	
	var cutscene = ch1_cutscene_scene.instantiate()
	add_child(cutscene)
	cutscene.cutscene_finished.connect(func():
		_advance_next_chapter()
	, CONNECT_ONE_SHOT)
	cutscene.play_cutscene(player, dialogue_box, glitch_overlay)

func _advance_next_chapter():
	var next_ch = chapter_index + 1
	Global.reset_chapter_deaths(next_ch)
	Global.save_story_progress(next_ch, false)
	Global.current_story_chapter = next_ch
	
	# Epoch Whiteout Transition
	await glitch_overlay.flash_whiteout(0.4, 0.2, 0.5)
	get_tree().reload_current_scene()

func _trigger_chapter_3_revelation():
	mid_event_triggered = true
	is_gameplay_active = false
	if player and player.has_method("set_control_enabled"):
		player.set_control_enabled(false)
	_pause_spawners()
	progress_timer.stop()
	_clear_all_hazards()
	
	# Safeguard player during the emotional revelation
	player.activate_shield()
	glitch_overlay.flash_glitch(0.8, 0.4)
	trigger_camera_shake(0.4)
	
	var mid_lines = chapter_data.get("mid_event", [])
	if mid_lines.size() > 0:
		dialogue_box.start_dialogue(mid_lines, false, false)
		dialogue_box.dialogue_finished.connect(func():
			hud.set_flatline_state(true)
			
			# Brief grace period before combat resumes
			await get_tree().create_timer(1.2).timeout
			is_gameplay_active = true
			if player and player.has_method("set_control_enabled"):
				player.set_control_enabled(true)
			_resume_spawners()
			progress_timer.start(1.0)
		, CONNECT_ONE_SHOT)

func _spawn_chapter_5_boss():
	boss_spawned = true
	_pause_spawners()
	_clear_all_hazards()
	player.activate_shield()
	
	# Instantiate Sovereign Leviathan
	active_boss = boss_scene.instantiate()
	add_child(active_boss)
	active_boss.health_changed.connect(hud.update_boss_health)
	active_boss.boss_defeated.connect(_on_final_boss_defeated)
	active_boss.phase_changed.connect(_on_boss_phase_changed)
	hud.show_boss_bar("SOVEREIGN LEVIATHAN // FLAGSHIP DREADNOUGHT", active_boss.max_health)
	
	trigger_camera_shake(0.6)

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
	
	Global.save_story_progress(5, true)
	get_tree().change_scene_to_file("res://Scenes/Story/story_ending.tscn")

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
	if is_revive_pending or player.is_invulnerable:
		return
		
	if player.has_shield:
		player.break_shield()
		trigger_camera_shake(0.35)
		hit_stop(0.04)
		if has_node("PostProcessingOverlay"):
			$PostProcessingOverlay.trigger_hit_flash(0.45, 0.14)
		if chapter_index >= 2:
			glitch_overlay.flash_glitch(0.5, 0.2)
	else:
		health -= 1
		hud._set_health(health)
		trigger_camera_shake(0.55)
		if has_node("PostProcessingOverlay"):
			$PostProcessingOverlay.trigger_hit_flash(0.85, 0.22)
			if health == 1:
				$PostProcessingOverlay.set_critical_hull(true)
		
		# Glitch progression on impact
		if chapter_index >= 2:
			glitch_overlay.flash_glitch(0.8, 0.3)
			
		if health <= 0:
			if Global.can_revive():
				_trigger_revive_prompt()
				return
			_handle_model_failure()
			return
			
		hit_stop(0.06)
		player.play_collision_sound()

func _trigger_revive_prompt():
	is_revive_pending = true
	player.is_invulnerable = true
	if player and player.has_method("set_control_enabled"):
		player.set_control_enabled(false)
	if not active_revive_modal:
		active_revive_modal = revive_modal_scene.instantiate()
		add_child(active_revive_modal)
		active_revive_modal.revive_confirmed.connect(_on_player_revived)
		active_revive_modal.revive_declined.connect(_handle_model_failure)
	active_revive_modal.show_revive_prompt()

func _on_player_revived():
	is_revive_pending = false
	health = max_health
	hud._set_health(health)
	if has_node("PostProcessingOverlay"):
		$PostProcessingOverlay.set_critical_hull(false)
		$PostProcessingOverlay.trigger_hit_flash(0.8, 0.3)
	_trigger_emp_screen_clear()
	player.grant_revive_shield(3.5)

func _trigger_emp_screen_clear():
	trigger_camera_shake(0.85)
	var boom = AudioStreamPlayer.new()
	boom.stream = preload("res://Audio/sfx_shieldDown.ogg")
	boom.pitch_scale = 0.65
	boom.volume_db = 4.0
	add_child(boom)
	boom.play()
	boom.finished.connect(boom.queue_free)
	
	for m in $Meteors.get_children():
		if m.has_method("explode"):
			m.explode()
		else:
			m.queue_free()
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if enemy.has_method("explode"):
			enemy.explode()

func _handle_model_failure():
	is_revive_pending = false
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
	
	Global.record_chapter_death(chapter_index)
	
	death_effect.death_finished.connect(func():
		# Epoch Reset Sequence (read dynamically from story_data.gd)
		var fail_lines: Array = chapter_data.get("player_death", [])
		if fail_lines.is_empty():
			fail_lines = chapter_data.get("death", [])
		if fail_lines.is_empty():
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
		dialogue_box.start_dialogue(fail_lines, false, false)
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
	trigger_camera_shake(0.45)
	glitch_overlay.flash_glitch(0.6, 0.3)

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
	if chapter_index < 2:
		return
	var random_powerup_scene = powerup_scenes.pick_random()
	var powerup = random_powerup_scene.instantiate()
	add_child(powerup)
	
	var width = ProjectSettings.get_setting("display/window/size/viewport_width")
	var rng = RandomNumberGenerator.new()
	powerup.position = Vector2(rng.randi_range(50, width - 50), -25)

func _on_player_health_collected():
	if health < max_health:
		health += 1
		hud._set_health(health)
		if health > 1 and has_node("PostProcessingOverlay"):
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
			
	for child in get_children():
		if child != player and child != explosion and child.has_method("explode"):
			child.explode()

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
