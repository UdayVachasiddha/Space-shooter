extends Node2D

const STAR_WARS_FONT = preload("res://Graphics/Bonus/Starjedi.ttf")
const KENNY_FONT = preload("res://Graphics/Bonus/kenvector_future.ttf")
const INTER_FONT = preload("res://Graphics/Bonus/Inter.ttf")

var laser_scene: PackedScene = preload("res://Scenes/laser.tscn")
var target_scene: PackedScene = preload("res://Scenes/training_target.tscn")
var popup_scene: PackedScene = preload("res://Scenes/score_popup.tscn")
var coin_scene: PackedScene = preload("res://Scenes/coin.tscn")

var powerup_shield_scene: PackedScene = preload("res://Scenes/powerup.tscn")
var powerup_health_scene: PackedScene = preload("res://Scenes/health_powerup.tscn")
var powerup_bomb_scene: PackedScene = preload("res://Scenes/bomb_powerup.tscn")
var powerup_rapid_scene: PackedScene = preload("res://Scenes/rapid_powerup.tscn")
var powerup_spread_scene: PackedScene = preload("res://Scenes/spread_powerup.tscn")

# Audio Streams
var sfx_hover: AudioStream = preload("res://Audio/sfx_twoTone.ogg")
var sfx_click: AudioStream = preload("res://Audio/sfx_shieldUp.ogg")
var sfx_emp: AudioStream = preload("res://Audio/sfx_shieldDown.ogg")
var sfx_success: AudioStream = preload("res://Audio/sfx_zap.ogg")

# Character Portrait
var reyes_portrait_tex: Texture2D = preload("res://Graphics/PNG/Portraits/reyes_portrait.jpg")

enum TutorialState {
	FLIGHT_CALIBRATION,
	PRIMARY_BLASTERS,
	COIN_RECOVERY,
	POWERUP_SHIELD,
	POWERUP_HEALTH,
	POWERUP_RAPID,
	POWERUP_SPREAD,
	POWERUP_BOMB,
	GOALS_EVALUATION,
	GRADUATION
}

var current_state: TutorialState = TutorialState.FLIGHT_CALIBRATION

# Calibration metrics
var calibration_flight_time: float = 0.0
const REQUIRED_FLIGHT_TIME: float = 2.5

# Step tracking
var stage_targets_destroyed: int = 0
var stage_targets_required: int = 3
var shield_test_spawned: bool = false
var shield_test_completed: bool = false
var powerup_collected_flag: bool = false
var is_stage_transitioning: bool = false
var stage_initial_credits: int = 0
var powerup_respawn_timer: float = 0.0
var state_generation: int = 0

# Evaluation Goals (Stage 9)
var goal_kills_count: int = 0
const GOAL_KILLS_TARGET: int = 15

var goal_powerups_count: int = 0
const GOAL_POWERUPS_TARGET: int = 3

var goal_bomb_count: int = 0
const GOAL_BOMB_TARGET: int = 1

var goal_combo_highest: int = 0
const GOAL_COMBO_TARGET: int = 3

# Flags to trigger audio feedback on individual goal completion
var goal1_notified: bool = false
var goal2_notified: bool = false
var goal3_notified: bool = false
var goal4_notified: bool = false

var eval_spawn_timer: float = 0.0
var eval_powerup_timer: float = 0.0
var evaluation_completed: bool = false

# Combo Tracking
var combo_count: int = 0
var combo_timer: float = 0.0
const COMBO_TIMEOUT: float = 1.8

# Starfighter health buffer
var player_health: float = 100.0

@onready var player = $Player
@onready var lasers_node = $Lasers
@onready var targets_node = $Targets
@onready var powerups_node = $Powerups
@onready var coins_node = $Coins
@onready var ui = $UI
@onready var music = $Music

# Instructor Banner Nodes
@onready var instructor_banner = $AcademyHUD/InstructorBanner
@onready var instructor_portrait = $AcademyHUD/InstructorBanner/Margin/HBox/PortraitRect
@onready var instructor_tag_label = $AcademyHUD/InstructorBanner/Margin/HBox/TextVBox/Header/SpeakerTag
@onready var instructor_title_label = $AcademyHUD/InstructorBanner/Margin/HBox/TextVBox/Header/StageTitle
@onready var instructor_text_label: RichTextLabel = $AcademyHUD/InstructorBanner/Margin/HBox/TextVBox/InstructionLabel
@onready var instructor_progress_bar: ProgressBar = $AcademyHUD/InstructorBanner/Margin/HBox/TextVBox/ProgressHBox/ProgressBar
@onready var instructor_progress_label: Label = $AcademyHUD/InstructorBanner/Margin/HBox/TextVBox/ProgressHBox/ProgressLabel
@onready var skip_btn: Button = $AcademyHUD/InstructorBanner/Margin/HBox/SkipBtn

# Goal Tracker Pod Nodes
@onready var goal_tracker_pod = $AcademyHUD/GoalTrackerPod
@onready var goal1_check = $AcademyHUD/GoalTrackerPod/VBox/Goal1/HBox/Check
@onready var goal1_label = $AcademyHUD/GoalTrackerPod/VBox/Goal1/HBox/Text
@onready var goal1_bar = $AcademyHUD/GoalTrackerPod/VBox/Goal1/Bar

@onready var goal2_check = $AcademyHUD/GoalTrackerPod/VBox/Goal2/HBox/Check
@onready var goal2_label = $AcademyHUD/GoalTrackerPod/VBox/Goal2/HBox/Text
@onready var goal2_bar = $AcademyHUD/GoalTrackerPod/VBox/Goal2/Bar

@onready var goal3_check = $AcademyHUD/GoalTrackerPod/VBox/Goal3/HBox/Check
@onready var goal3_label = $AcademyHUD/GoalTrackerPod/VBox/Goal3/HBox/Text
@onready var goal3_bar = $AcademyHUD/GoalTrackerPod/VBox/Goal3/Bar

@onready var goal4_check = $AcademyHUD/GoalTrackerPod/VBox/Goal4/HBox/Check
@onready var goal4_label = $AcademyHUD/GoalTrackerPod/VBox/Goal4/HBox/Text
@onready var goal4_bar = $AcademyHUD/GoalTrackerPod/VBox/Goal4/Bar

# Graduation Modal Nodes
@onready var graduation_modal = $AcademyHUD/GraduationModal
@onready var grad_title = $AcademyHUD/GraduationModal/Panel/VBox/HeaderVBox/TitleLabel
@onready var grad_reward_label = $AcademyHUD/GraduationModal/Panel/VBox/RewardCard/RewardLabel
@onready var grad_hangar_btn = $AcademyHUD/GraduationModal/Panel/VBox/BtnHBox/HangarBtn
@onready var grad_endless_btn = $AcademyHUD/GraduationModal/Panel/VBox/BtnHBox/EndlessBtn
@onready var grad_menu_btn = $AcademyHUD/GraduationModal/Panel/VBox/BtnHBox/MenuBtn
@onready var grad_replay_btn = $AcademyHUD/GraduationModal/Panel/VBox/BtnHBox/ReplayBtn

# Audio Nodes
@onready var sfx_player = $SFXPlayer

func _ready():
	Engine.time_scale = 1.0
	Global.is_story_mode = false
	player_health = Global.get_effective_max_health()
	
	if ui:
		ui._set_health(player_health)
		ui._update_score(0)
		ui._update_economy_display()
		
	if player:
		player.laser.connect(_on_player_laser)
		player.bomb_used.connect(_on_player_bomb_used)
		player.health_collected.connect(_on_player_health_collected)
		if player.has_signal("powerup_collected"):
			player.powerup_collected.connect(_on_player_powerup_collected)
		
	_setup_ui_styles()
	_enter_state(TutorialState.FLIGHT_CALIBRATION)
	
	if music and not music.playing:
		music.play()

func play_sfx(stream: AudioStream, pitch: float = 1.0):
	if sfx_player and stream:
		sfx_player.stream = stream
		sfx_player.pitch_scale = pitch
		sfx_player.play()

func _setup_ui_styles():
	# Style Skip Button
	if skip_btn:
		var skip_sb = StyleBoxFlat.new()
		skip_sb.bg_color = Color(0.08, 0.12, 0.2, 0.85)
		skip_sb.border_width_left = 1
		skip_sb.border_width_top = 1
		skip_sb.border_width_right = 1
		skip_sb.border_width_bottom = 1
		skip_sb.border_color = Color(0.3, 0.85, 1.0, 0.7)
		skip_sb.set_corner_radius_all(6)
		skip_sb.content_margin_left = 14
		skip_sb.content_margin_right = 14
		skip_sb.content_margin_top = 6
		skip_sb.content_margin_bottom = 6
		skip_btn.add_theme_stylebox_override("normal", skip_sb)
		
		var skip_hover = skip_sb.duplicate()
		skip_hover.bg_color = Color(0.18, 0.25, 0.4, 0.95)
		skip_hover.border_color = Color(1.0, 1.0, 1.0, 1.0)
		skip_btn.add_theme_stylebox_override("hover", skip_hover)
		
		skip_btn.pressed.connect(_on_skip_pressed)
		skip_btn.mouse_entered.connect(func(): play_sfx(sfx_hover, 1.0))
		
	# Style Graduation Buttons
	var grad_buttons = [grad_hangar_btn, grad_endless_btn, grad_menu_btn, grad_replay_btn]
	for btn in grad_buttons:
		if btn:
			var btn_sb = StyleBoxFlat.new()
			btn_sb.bg_color = Color(0.06, 0.1, 0.18, 0.9)
			btn_sb.border_width_left = 2
			btn_sb.border_width_top = 2
			btn_sb.border_width_right = 2
			btn_sb.border_width_bottom = 2
			btn_sb.border_color = Color(0.2, 0.85, 1.0, 0.8)
			btn_sb.set_corner_radius_all(6)
			btn_sb.content_margin_left = 16
			btn_sb.content_margin_right = 16
			btn_sb.content_margin_top = 8
			btn_sb.content_margin_bottom = 8
			btn.add_theme_stylebox_override("normal", btn_sb)
			
			var btn_hov = btn_sb.duplicate()
			btn_hov.bg_color = Color(0.15, 0.25, 0.45, 0.95)
			btn_hov.border_color = Color(1.0, 1.0, 1.0, 1.0)
			btn.add_theme_stylebox_override("hover", btn_hov)
			
			btn.mouse_entered.connect(func(): play_sfx(sfx_hover, 1.05))

	if grad_hangar_btn:
		grad_hangar_btn.pressed.connect(_on_grad_hangar_pressed)
	if grad_endless_btn:
		grad_endless_btn.pressed.connect(_on_grad_endless_pressed)
	if grad_menu_btn:
		grad_menu_btn.pressed.connect(_on_grad_menu_pressed)
	if grad_replay_btn:
		grad_replay_btn.pressed.connect(_on_grad_replay_pressed)

func _get_active_target_count() -> int:
	var count = 0
	for c in targets_node.get_children():
		if is_instance_valid(c) and not c.is_queued_for_deletion() and not c.get("is_dead"):
			count += 1
	return count

func _get_active_powerup_count() -> int:
	var count = 0
	for c in powerups_node.get_children():
		if is_instance_valid(c) and not c.is_queued_for_deletion():
			count += 1
	return count

func _process(delta: float):
	# Safe hull maintenance during flight academy (player cannot die)
	if current_state != TutorialState.GRADUATION:
		if player_health < 40.0:
			player_health = minf(player_health + delta * 15.0, Global.get_effective_max_health())
			if ui:
				ui._set_health(player_health)
			if has_node("PostProcessingOverlay"):
				$PostProcessingOverlay.set_critical_hull(player_health <= 35.0)

	# Combo decay
	if combo_timer > 0.0:
		combo_timer -= delta
		if combo_timer <= 0.0:
			combo_count = 0

	# Process active tutorial state
	match current_state:
		TutorialState.FLIGHT_CALIBRATION:
			var dir = Input.get_vector("Left", "Right", "Up", "Down")
			if dir.length_squared() > 0.1:
				calibration_flight_time += delta
				var pct = clampf(calibration_flight_time / REQUIRED_FLIGHT_TIME, 0.0, 1.0)
				instructor_progress_bar.value = pct * 100.0
				instructor_progress_label.text = "%d%% CALIBRATED" % int(pct * 100.0)
				if calibration_flight_time >= REQUIRED_FLIGHT_TIME and not is_stage_transitioning:
					is_stage_transitioning = true
					play_sfx(sfx_success, 1.2)
					instructor_text_label.text = "[color=#00e5ff]Dr. Sarah Reyes:[/color] Thruster telemetry green across all axes! Proceeding to primary weapon systems."
					var gen = state_generation
					await get_tree().create_timer(1.2).timeout
					if gen != state_generation:
						return
					_enter_state(TutorialState.PRIMARY_BLASTERS)

		TutorialState.PRIMARY_BLASTERS:
			var remaining = _get_active_target_count()
			var pct = clampf(float(stage_targets_destroyed) / float(stage_targets_required), 0.0, 1.0)
			instructor_progress_bar.value = pct * 100.0
			instructor_progress_label.text = "%d / %d TARGETS" % [stage_targets_destroyed, stage_targets_required]
			if stage_targets_destroyed >= stage_targets_required and remaining == 0 and not is_stage_transitioning:
				is_stage_transitioning = true
				play_sfx(sfx_success, 1.2)
				instructor_text_label.text = "[color=#00e5ff]Dr. Sarah Reyes:[/color] Direct hits! Cannon calibration verified. Targets dropping high-value salvage."
				var gen = state_generation
				await get_tree().create_timer(1.2).timeout
				if gen != state_generation:
					return
				_enter_state(TutorialState.COIN_RECOVERY)

		TutorialState.COIN_RECOVERY:
			# Advance when player collects the 3 coins
			var collected = Global.credits - stage_initial_credits
			if collected >= 3 and not is_stage_transitioning:
				is_stage_transitioning = true
				play_sfx(sfx_success, 1.25)
				instructor_text_label.text = "[color=#00e5ff]Dr. Sarah Reyes:[/color] Induction field nominal! Energy Credits secured in ship reserves."
				var gen = state_generation
				await get_tree().create_timer(1.4).timeout
				if gen != state_generation:
					return
				_enter_state(TutorialState.POWERUP_SHIELD)
			elif coins_node.get_child_count() == 0 and not is_stage_transitioning:
				powerup_respawn_timer += delta
				if powerup_respawn_timer >= 1.0:
					powerup_respawn_timer = 0.0
					instructor_text_label.text = "[color=#00e5ff]Dr. Sarah Reyes:[/color] Keep within magnetic induction range! Re-deploying salvage crystals..."
					var px = player.position.x
					var coin_positions = [Vector2(px - 90, 300), Vector2(px, 260), Vector2(px + 90, 300)]
					for pos in coin_positions:
						var coin = coin_scene.instantiate()
						coin.position = pos
						coins_node.add_child(coin)

		TutorialState.POWERUP_SHIELD:
			# Auto-respawn shield capsule if missed and fallen off-screen
			if not player.has_shield and not shield_test_spawned:
				if _get_active_powerup_count() == 0:
					powerup_respawn_timer += delta
					if powerup_respawn_timer >= 1.0:
						powerup_respawn_timer = 0.0
						var pup = powerup_shield_scene.instantiate()
						pup.position = Vector2(640, 150)
						powerups_node.add_child(pup)
						
			# When player collects shield, spawn the test drone
			if player.has_shield and not shield_test_spawned:
				shield_test_spawned = true
				_spawn_shield_test_drone()
				
			if shield_test_completed and not is_stage_transitioning:
				is_stage_transitioning = true
				play_sfx(sfx_success, 1.2)
				var gen = state_generation
				await get_tree().create_timer(1.5).timeout
				if gen != state_generation:
					return
				_enter_state(TutorialState.POWERUP_HEALTH)

		TutorialState.POWERUP_HEALTH:
			# Auto-respawn health capsule if missed
			if not powerup_collected_flag and _get_active_powerup_count() == 0:
				powerup_respawn_timer += delta
				if powerup_respawn_timer >= 1.0:
					powerup_respawn_timer = 0.0
					var pup = powerup_health_scene.instantiate()
					pup.position = Vector2(640, 150)
					powerups_node.add_child(pup)
					
			if powerup_collected_flag and not is_stage_transitioning:
				is_stage_transitioning = true
				play_sfx(sfx_success, 1.2)
				instructor_text_label.text = "[color=#00e5ff]Dr. Sarah Reyes:[/color] Nanite synthesis confirmed! Hull integrity restored by +20%."
				var gen = state_generation
				await get_tree().create_timer(1.4).timeout
				if gen != state_generation:
					return
				_enter_state(TutorialState.POWERUP_RAPID)

		TutorialState.POWERUP_RAPID:
			# Auto-respawn rapid fire capsule if missed and not collected
			if not powerup_collected_flag and _get_active_powerup_count() == 0:
				powerup_respawn_timer += delta
				if powerup_respawn_timer >= 1.0:
					powerup_respawn_timer = 0.0
					var pup = powerup_rapid_scene.instantiate()
					pup.position = Vector2(640, 150)
					powerups_node.add_child(pup)
					
			var remaining = _get_active_target_count()
			if remaining == 0 and stage_targets_destroyed >= stage_targets_required and not is_stage_transitioning:
				is_stage_transitioning = true
				play_sfx(sfx_success, 1.2)
				instructor_text_label.text = "[color=#00e5ff]Dr. Sarah Reyes:[/color] Target cluster obliterated! High-frequency cycle rate verified."
				var gen = state_generation
				await get_tree().create_timer(1.4).timeout
				if gen != state_generation:
					return
				_enter_state(TutorialState.POWERUP_SPREAD)

		TutorialState.POWERUP_SPREAD:
			# Auto-respawn spread fire capsule if missed and not collected
			if not powerup_collected_flag and _get_active_powerup_count() == 0:
				powerup_respawn_timer += delta
				if powerup_respawn_timer >= 1.0:
					powerup_respawn_timer = 0.0
					var pup = powerup_spread_scene.instantiate()
					pup.position = Vector2(640, 150)
					powerups_node.add_child(pup)
					
			var remaining = _get_active_target_count()
			if remaining == 0 and stage_targets_destroyed >= stage_targets_required and not is_stage_transitioning:
				is_stage_transitioning = true
				play_sfx(sfx_success, 1.2)
				instructor_text_label.text = "[color=#00e5ff]Dr. Sarah Reyes:[/color] Formation neutralized! 3-way divergence cannons operational."
				var gen = state_generation
				await get_tree().create_timer(1.4).timeout
				if gen != state_generation:
					return
				_enter_state(TutorialState.POWERUP_BOMB)

		TutorialState.POWERUP_BOMB:
			# Auto-respawn bomb capsule if missed and player doesn't have bomb
			if not player.has_bomb and not powerup_collected_flag and _get_active_powerup_count() == 0:
				powerup_respawn_timer += delta
				if powerup_respawn_timer >= 1.0:
					powerup_respawn_timer = 0.0
					var pup = powerup_bomb_scene.instantiate()
					pup.position = Vector2(640, 200)
					powerups_node.add_child(pup)
					
			# If player collected bomb, update instruction prompt
			if player.has_bomb and not is_stage_transitioning:
				instructor_text_label.text = "[color=#00e5ff]Dr. Sarah Reyes:[/color] Singularity Bomb primed! Press [color=#ffdd44][E][/color] NOW to trigger EMP shockwave!"

		TutorialState.GOALS_EVALUATION:
			_process_evaluation(delta)

func _enter_state(new_state: TutorialState):
	current_state = new_state
	state_generation += 1
	stage_targets_destroyed = 0
	powerup_collected_flag = false
	is_stage_transitioning = false
	powerup_respawn_timer = 0.0
	
	# Clear previous lingering objects
	for c in targets_node.get_children():
		c.queue_free()
	for c in powerups_node.get_children():
		c.queue_free()
	for c in coins_node.get_children():
		c.queue_free()

	match current_state:
		TutorialState.FLIGHT_CALIBRATION:
			instructor_title_label.text = "STAGE 1 // FLIGHT & THRUSTER CALIBRATION"
			instructor_text_label.text = "[color=#00e5ff]Dr. Sarah Reyes:[/color] Welcome to the EDF Flight Academy, Pilot. Let's calibrate your starfighter thrusters. Use [color=#ffdd44][W, A, S, D][/color] or [color=#ffdd44]Arrow Keys[/color] to navigate your craft and test lateral banking."
			instructor_progress_bar.show()
			instructor_progress_label.show()
			instructor_progress_bar.value = 0.0
			instructor_progress_label.text = "0% CALIBRATED"
			calibration_flight_time = 0.0

		TutorialState.PRIMARY_BLASTERS:
			stage_targets_required = 3
			instructor_title_label.text = "STAGE 2 // PRIMARY BLASTER SYSTEMS"
			instructor_text_label.text = "[color=#00e5ff]Dr. Sarah Reyes:[/color] Thrusters nominal! Now test your primary cannons. Press [color=#ffdd44][SPACEBAR][/color] or [color=#ffdd44][LEFT MOUSE BUTTON][/color] to fire twin blasters at the holographic target drones."
			instructor_progress_bar.show()
			instructor_progress_label.show()
			instructor_progress_bar.value = 0.0
			instructor_progress_label.text = "0 / 3 TARGETS"
			
			# Spawn 3 stationary practice drones across the screen
			_spawn_dummy_target(Vector2(400, 200))
			_spawn_dummy_target(Vector2(640, 160))
			_spawn_dummy_target(Vector2(880, 200))

		TutorialState.COIN_RECOVERY:
			stage_initial_credits = Global.credits
			instructor_title_label.text = "STAGE 3 // ENERGY CREDIT INDUCTION"
			instructor_text_label.text = "[color=#00e5ff]Dr. Sarah Reyes:[/color] Destroyed targets drop high-density [color=#ffdd44]Energy Credits[/color]. Your vessel's magnetic induction aura will automatically reel in nearby credits. Fly forward to collect them!"
			instructor_progress_bar.hide()
			instructor_progress_label.hide()
			
			# Spawn 3 hovering coins directly ahead of the player
			var px = player.position.x
			var coin_positions = [Vector2(px - 100, 320), Vector2(px, 280), Vector2(px + 100, 320)]
			for pos in coin_positions:
				var coin = coin_scene.instantiate()
				coin.position = pos
				coins_node.add_child(coin)

		TutorialState.POWERUP_SHIELD:
			shield_test_spawned = false
			shield_test_completed = false
			instructor_title_label.text = "POWERUP MASTERCLASS // 1. HARMONIC VOID SHIELD"
			instructor_text_label.text = "[color=#00e5ff]Dr. Sarah Reyes:[/color] The [color=#33c4ff]Void Shield[/color] creates a kinetic deflection barrier that completely absorbs one fatal impact. Fly into the blue shield capsule now."
			instructor_progress_bar.hide()
			instructor_progress_label.hide()
			
			var pup = powerup_shield_scene.instantiate()
			pup.position = Vector2(640, 150)
			powerups_node.add_child(pup)

		TutorialState.POWERUP_HEALTH:
			instructor_title_label.text = "POWERUP MASTERCLASS // 2. NANITE REPAIR KIT"
			instructor_text_label.text = "[color=#00e5ff]Dr. Sarah Reyes:[/color] When your hull sustains kinetic damage, [color=#33ff88]Nanite Repair Kits[/color] instantly regenerate +20% hull integrity. Fly into the green repair capsule to test hull recovery."
			instructor_progress_bar.hide()
			instructor_progress_label.hide()
			
			# Safe hull calibration to demonstrate healing
			player_health = 65.0
			if ui:
				ui._set_health(player_health)
				
			var pup = powerup_health_scene.instantiate()
			pup.position = Vector2(640, 150)
			powerups_node.add_child(pup)

		TutorialState.POWERUP_RAPID:
			stage_targets_required = 4
			instructor_title_label.text = "POWERUP MASTERCLASS // 3. TEMPORAL ACCELERATOR (RAPID)"
			instructor_text_label.text = "[color=#00e5ff]Dr. Sarah Reyes:[/color] The [color=#ffaa22]Temporal Accelerator[/color] overclocks blaster cycle frequency to 0.10s with red-hot plasma rounds. Collect the capsule and wipe out the cluster!"
			instructor_progress_bar.hide()
			instructor_progress_label.hide()
			
			var pup = powerup_rapid_scene.instantiate()
			pup.position = Vector2(640, 150)
			powerups_node.add_child(pup)
			
			# Spawn 4 targets in an offensive cluster
			_spawn_dummy_target(Vector2(500, 220))
			_spawn_dummy_target(Vector2(600, 180))
			_spawn_dummy_target(Vector2(680, 180))
			_spawn_dummy_target(Vector2(780, 220))

		TutorialState.POWERUP_SPREAD:
			stage_targets_required = 5
			instructor_title_label.text = "POWERUP MASTERCLASS // 4. DIMENSIONAL SCATTER (SPREAD)"
			instructor_text_label.text = "[color=#00e5ff]Dr. Sarah Reyes:[/color] [color=#22ffaa]Dimensional Scatter[/color] engages wing-mounted divergence cannons, unleashing a wide 3-way barrage. Collect the capsule and clear the wide formation!"
			instructor_progress_bar.hide()
			instructor_progress_label.hide()
			
			var pup = powerup_spread_scene.instantiate()
			pup.position = Vector2(640, 150)
			powerups_node.add_child(pup)
			
			# Spawn 5 targets in a wide echelon
			for i in range(5):
				_spawn_dummy_target(Vector2(320 + i * 160, 200))

		TutorialState.POWERUP_BOMB:
			stage_targets_required = 6
			instructor_title_label.text = "POWERUP MASTERCLASS // 5. SINGULARITY EMP BOMB"
			instructor_text_label.text = "[color=#00e5ff]Dr. Sarah Reyes:[/color] When overwhelmed, deploy the [color=#ff3366]Singularity EMP Bomb[/color]. Collect the bomb capsule, then press [color=#ffdd44][E][/color] to obliterate all surrounding hostiles!"
			instructor_progress_bar.hide()
			instructor_progress_label.hide()
			
			var pup = powerup_bomb_scene.instantiate()
			pup.position = Vector2(640, 200)
			powerups_node.add_child(pup)
			
			# Spawn 6 surrounding targets
			_spawn_dummy_target(Vector2(350, 160))
			_spawn_dummy_target(Vector2(500, 130))
			_spawn_dummy_target(Vector2(640, 120))
			_spawn_dummy_target(Vector2(780, 130))
			_spawn_dummy_target(Vector2(930, 160))
			_spawn_dummy_target(Vector2(640, 260))

		TutorialState.GOALS_EVALUATION:
			instructor_title_label.text = "ACADEMY COMBAT EVALUATION // LIVE PROVING GROUNDS"
			instructor_text_label.text = "[color=#00e5ff]Dr. Sarah Reyes:[/color] All systems calibrated, Pilot. Now prove your combat readiness in live simulation! Complete all [color=#ffdd44]4 Operational Goals[/color] on your HUD to graduate."
			instructor_progress_bar.hide()
			instructor_progress_label.hide()
			skip_btn.hide()
			goal_tracker_pod.show()
			_update_goal_ui()

		TutorialState.GRADUATION:
			instructor_banner.hide()
			goal_tracker_pod.hide()
			_trigger_graduation_ceremony()

func damage_player(amount: float = 15.0):
	if not player or not is_instance_valid(player):
		return
	if player.has_shield:
		player.break_shield()
		return
	player_health = maxf(player_health - amount, 15.0)
	if ui:
		ui._set_health(player_health)
	get_tree().call_group("camera", "add_trauma", 0.35)
	if player.has_method("play_collision_sound"):
		player.play_collision_sound()

func _spawn_dummy_target(pos: Vector2):
	var tgt = target_scene.instantiate()
	tgt.position = pos
	tgt.is_dummy = true
	tgt.target_destroyed.connect(_on_target_destroyed)
	tgt.hit_player.connect(func(_node): damage_player(15.0))
	targets_node.add_child(tgt)

func _spawn_shield_test_drone():
	instructor_text_label.text = "[color=#00e5ff]Dr. Sarah Reyes:[/color] [color=#33c4ff]Shield Active![/color] Stand firm and let the test drone impact your shield to verify kinetic deflection."
	var tgt = target_scene.instantiate()
	tgt.position = Vector2(player.position.x, 80.0)
	tgt.is_dummy = false
	tgt.is_shield_tester = true
	tgt.speed = 130.0
	tgt.hit_player.connect(func(_node):
		if player.has_shield or shield_test_completed:
			shield_test_completed = true
			instructor_text_label.text = "[color=#00e5ff]Dr. Sarah Reyes:[/color] Deflection confirmed! Hull sustained zero damage. Shield protocol fully operational."
		else:
			instructor_text_label.text = "[color=#00e5ff]Dr. Sarah Reyes:[/color] Hull impact registered! Collect the Void Shield capsule before engaging."
			shield_test_spawned = false
	)
	tgt.target_destroyed.connect(func(pos, _node):
		_on_target_destroyed(pos, _node)
		# If drone was shot down instead of impacted, acknowledge and respawn
		if not shield_test_completed and current_state == TutorialState.POWERUP_SHIELD:
			instructor_text_label.text = "[color=#00e5ff]Dr. Sarah Reyes:[/color] Quick reflexes, but allow the drone to strike your shield! Spawning another test drone..."
			var gen = state_generation
			await get_tree().create_timer(1.2).timeout
			if gen != state_generation:
				return
			if current_state == TutorialState.POWERUP_SHIELD and not shield_test_completed:
				if not player.has_shield:
					shield_test_spawned = false
				else:
					_spawn_shield_test_drone()
	)
	targets_node.add_child(tgt)

# Standard kill registry compatible with meteors, enemies, and targets
func register_kill(pos: Vector2, base_points: int = 20, _kill_type: String = "TARGET"):
	_on_target_destroyed(pos, null, base_points)

func _on_target_destroyed(pos: Vector2, _target_node: Node2D = null, base_points: int = 20):
	stage_targets_destroyed += 1
	
	# Combo calculation
	combo_timer = COMBO_TIMEOUT
	combo_count += 1
	if combo_count > goal_combo_highest:
		goal_combo_highest = combo_count
		
	var pts = base_points * combo_count
	Global.score += pts
	if ui:
		ui._update_score(Global.score)
		
	# Floating score popup
	var popup = popup_scene.instantiate()
	popup.global_position = pos
	add_child(popup)
	var col = Color(0.2, 0.9, 1.0) if combo_count <= 1 else Color(1.0, 0.7, 0.1)
	popup.setup("+%d" % pts, col)
	
	if current_state == TutorialState.GOALS_EVALUATION:
		goal_kills_count = mini(goal_kills_count + 1, GOAL_KILLS_TARGET)
		_update_goal_ui()
		_check_evaluation_completion()

func _on_player_laser(pos, color, dir):
	var laser = laser_scene.instantiate()
	laser.laser_modulate = color
	laser.direction = dir
	laser.position = pos
	lasers_node.add_child(laser)

func _on_player_powerup_collected(_powerup_type: int):
	powerup_collected_flag = true
	if current_state == TutorialState.GOALS_EVALUATION:
		goal_powerups_count = mini(goal_powerups_count + 1, GOAL_POWERUPS_TARGET)
		_update_goal_ui()
		_check_evaluation_completion()

func _on_player_health_collected():
	powerup_collected_flag = true
	player_health = minf(player_health + 20.0, Global.get_effective_max_health())
	if ui:
		ui._set_health(player_health)
	var popup = popup_scene.instantiate()
	popup.global_position = player.global_position + Vector2(0, -32)
	add_child(popup)
	popup.setup("+20% HP", Color(0.2, 1.0, 0.4))
	if has_node("PostProcessingOverlay"):
		$PostProcessingOverlay.set_critical_hull(player_health <= 35.0)

func _on_player_bomb_used():
	play_sfx(sfx_emp, 0.75)
	
	# Shake camera
	get_tree().call_group("camera", "add_trauma", 0.85)
	
	# Clear all targets
	for t in targets_node.get_children():
		if is_instance_valid(t):
			if t.has_method("destroy_target"):
				t.destroy_target()
			else:
				t.queue_free()
			
	if current_state == TutorialState.POWERUP_BOMB and not is_stage_transitioning:
		is_stage_transitioning = true
		powerup_collected_flag = true
		instructor_text_label.text = "[color=#00e5ff]Dr. Sarah Reyes:[/color] EMP Singularity confirmed! All hostile signatures erased."
		play_sfx(sfx_success, 1.3)
		var gen = state_generation
		await get_tree().create_timer(1.6).timeout
		if gen != state_generation:
			return
		_enter_state(TutorialState.GOALS_EVALUATION)
		
	if current_state == TutorialState.GOALS_EVALUATION:
		goal_bomb_count = mini(goal_bomb_count + 1, GOAL_BOMB_TARGET)
		_update_goal_ui()
		_check_evaluation_completion()

# Evaluation Simulation Spawner
func _process_evaluation(delta: float):
	eval_spawn_timer += delta
	eval_powerup_timer += delta
	
	# Spawn targets every 1.5 seconds
	if eval_spawn_timer >= 1.5:
		eval_spawn_timer = 0.0
		var tgt = target_scene.instantiate()
		var rand_x = randf_range(120.0, get_viewport_rect().size.x - 120.0)
		tgt.position = Vector2(rand_x, -40.0)
		tgt.is_dummy = false
		tgt.speed = randf_range(90.0, 160.0)
		tgt.target_destroyed.connect(_on_target_destroyed)
		tgt.hit_player.connect(func(_node): damage_player(15.0))
		targets_node.add_child(tgt)
		
	# Spawn powerups every 4.0 seconds (prioritizing bomb if player hasn't deployed one yet)
	if eval_powerup_timer >= 4.0:
		eval_powerup_timer = 0.0
		var chosen: PackedScene = null
		if goal_bomb_count == 0 and not player.has_bomb and randf() < 0.6:
			chosen = powerup_bomb_scene
		else:
			var scenes = [
				powerup_shield_scene,
				powerup_health_scene,
				powerup_bomb_scene,
				powerup_rapid_scene,
				powerup_spread_scene
			]
			chosen = scenes.pick_random()
			
		var pup = chosen.instantiate()
		pup.position = Vector2(randf_range(160.0, get_viewport_rect().size.x - 160.0), -30.0)
		powerups_node.add_child(pup)

func _update_goal_ui():
	# Goal 1: Kills
	goal1_bar.value = float(goal_kills_count) / float(GOAL_KILLS_TARGET) * 100.0
	goal1_label.text = "NEUTRALIZE TARGETS [ %d / %d ]" % [goal_kills_count, GOAL_KILLS_TARGET]
	if goal_kills_count >= GOAL_KILLS_TARGET:
		goal1_check.text = "✓"
		goal1_check.modulate = Color(0.2, 1.0, 0.4)
		goal1_label.modulate = Color(0.2, 1.0, 0.4)
		if not goal1_notified:
			goal1_notified = true
			play_sfx(sfx_click, 1.35)
		
	# Goal 2: Powerups
	goal2_bar.value = float(goal_powerups_count) / float(GOAL_POWERUPS_TARGET) * 100.0
	goal2_label.text = "DEPLOY POWERUPS [ %d / %d ]" % [goal_powerups_count, GOAL_POWERUPS_TARGET]
	if goal_powerups_count >= GOAL_POWERUPS_TARGET:
		goal2_check.text = "✓"
		goal2_check.modulate = Color(0.2, 1.0, 0.4)
		goal2_label.modulate = Color(0.2, 1.0, 0.4)
		if not goal2_notified:
			goal2_notified = true
			play_sfx(sfx_click, 1.35)
		
	# Goal 3: Bomb Strike
	goal3_bar.value = float(goal_bomb_count) / float(GOAL_BOMB_TARGET) * 100.0
	goal3_label.text = "SINGULARITY BOMB STRIKE [ %d / %d ]" % [goal_bomb_count, GOAL_BOMB_TARGET]
	if goal_bomb_count >= GOAL_BOMB_TARGET:
		goal3_check.text = "✓"
		goal3_check.modulate = Color(0.2, 1.0, 0.4)
		goal3_label.modulate = Color(0.2, 1.0, 0.4)
		if not goal3_notified:
			goal3_notified = true
			play_sfx(sfx_click, 1.35)
		
	# Goal 4: Combo
	goal4_bar.value = float(goal_combo_highest) / float(GOAL_COMBO_TARGET) * 100.0
	goal4_label.text = "KILL MULTIPLIER [ %d / %dx ]" % [goal_combo_highest, GOAL_COMBO_TARGET]
	if goal_combo_highest >= GOAL_COMBO_TARGET:
		goal4_check.text = "✓"
		goal4_check.modulate = Color(0.2, 1.0, 0.4)
		goal4_label.modulate = Color(0.2, 1.0, 0.4)
		if not goal4_notified:
			goal4_notified = true
			play_sfx(sfx_click, 1.35)

func _check_evaluation_completion():
	if evaluation_completed:
		return
	if goal_kills_count >= GOAL_KILLS_TARGET and \
	   goal_powerups_count >= GOAL_POWERUPS_TARGET and \
	   goal_bomb_count >= GOAL_BOMB_TARGET and \
	   goal_combo_highest >= GOAL_COMBO_TARGET:
		evaluation_completed = true
		_enter_state(TutorialState.GRADUATION)

func _trigger_graduation_ceremony():
	play_sfx(sfx_click, 1.4)
	
	# Award credits and keys
	var awarded_credits = 500
	var awarded_keys = 2
	
	if not Global.practice_completed:
		Global.add_credits(awarded_credits)
		Global.add_keys(awarded_keys)
		Global.save_practice_progress(true)
		Global.practice_completed_reward_claimed.emit(awarded_credits, awarded_keys)
		grad_reward_label.text = "+500 CREDITS  •  +2 REVIVE KEYS\nACADEMY WINGS CERTIFICATION AWARDED"
	else:
		# Repeat practice bonus
		Global.add_credits(100)
		grad_reward_label.text = "+100 CREDITS (REPEAT EXCELLENCE BONUS)\nACADEMY RE-CERTIFIED"
		
	if ui:
		ui._update_economy_display()
		
	graduation_modal.show()
	graduation_modal.modulate.a = 0.0
	var tw = create_tween()
	tw.tween_property(graduation_modal, "modulate:a", 1.0, 0.35)

func _on_skip_pressed():
	play_sfx(sfx_click, 1.0)
	_enter_state(TutorialState.GOALS_EVALUATION)

func _on_grad_hangar_pressed():
	play_sfx(sfx_click, 1.0)
	get_tree().change_scene_to_file("res://Scenes/hangar.tscn")

func _on_grad_endless_pressed():
	play_sfx(sfx_click, 1.0)
	get_tree().change_scene_to_file("res://Scenes/level.tscn")

func _on_grad_menu_pressed():
	play_sfx(sfx_click, 1.0)
	get_tree().change_scene_to_file("res://Scenes/main_menu.tscn")

func _on_grad_replay_pressed():
	play_sfx(sfx_click, 1.0)
	get_tree().reload_current_scene()
