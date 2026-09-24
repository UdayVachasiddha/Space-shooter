extends Control

var level_scene: PackedScene = load("res://Scenes/level.tscn")
var runner_scene: PackedScene = load("res://Scenes/Endless/runner_level.tscn")
var menu_scene: PackedScene = load("res://Scenes/main_menu.tscn")
@onready var score_label = $CenterContainer/VBoxContainer/Label2
@onready var credits_earned_label = $CenterContainer/VBoxContainer/CreditsEarned
@onready var total_bank_label = $CenterContainer/VBoxContainer/TotalBank
@onready var personal_best_label = $MarginContainer2/PersonalBest

var is_new_record: bool = false
var animated_score: int = 0
var score_tween: Tween
var active_best: int = 0

func _ready():
	# Always restore engine time scale to normal
	Engine.time_scale = 1.0
	$GameOver.play()
	
	Global.set_current_sector("debris")
	if PhantomThemeManager.is_phantom_active:
		PhantomThemeManager.deactivate_phantom_mode(true)
	
	var final_score = Global.score
	if Global.is_runner_mode:
		active_best = Global.load_runner_highscore(Global.selected_runner_map)
		if final_score > active_best:
			active_best = final_score
			Global.save_runner_highscore(Global.selected_runner_map, active_best)
			is_new_record = true
		personal_best_label.text = "Runner Map %d Best: %d" % [Global.selected_runner_map, active_best]
	else:
		active_best = Global.best_score
		if final_score > active_best:
			active_best = final_score
			Global.best_score = active_best
			Global.save_highscore(active_best)
			is_new_record = true
		personal_best_label.text = "Chaos Mode Best: %d" % active_best
		
	score_label.text = "Score: 0"
	
	if credits_earned_label:
		credits_earned_label.text = "SALVAGED CREDITS: +%d" % Global.run_credits_collected
	if total_bank_label:
		total_bank_label.text = "TOTAL STAR CREDITS: %d" % Global.credits

	# Smoothly count score up to final score in under 1 second (always well under 2s)
	var anim_duration = clampf(final_score * 0.001, 0.35, 0.9)
	if final_score <= 0:
		anim_duration = 0.1
	
	score_tween = create_tween()
	score_tween.tween_method(update_displayed_score, 0, final_score, anim_duration).set_trans(Tween.TRANS_CIRC).set_ease(Tween.EASE_OUT)
	
	if is_new_record and final_score > 0:
		score_tween.chain().tween_callback(flash_new_record)

func update_displayed_score(val: int):
	animated_score = val
	score_label.text = "Score: " + str(val)

func flash_new_record():
	var prefix = "RUNNER MAP %d" % Global.selected_runner_map if Global.is_runner_mode else "CHAOS MODE"
	personal_best_label.text = "NEW BEST (%s): %d" % [prefix, active_best]
	personal_best_label.modulate = Color(1.0, 0.85, 0.2)
	var pulse_tween = create_tween().set_loops(4)
	pulse_tween.tween_property(personal_best_label, "modulate:a", 0.3, 0.15)
	pulse_tween.tween_property(personal_best_label, "modulate:a", 1.0, 0.15)

func _process(_delta):
	if Input.is_action_just_pressed("skip"):
		# If the counter is still running, immediately snap to the final score
		if score_tween and score_tween.is_running():
			score_tween.kill()
			update_displayed_score(Global.score)
			if is_new_record and Global.score > 0:
				flash_new_record()
			return
		
		# Restart the game with clean state and verified time scale
		Engine.time_scale = 1.0
		Global.score = 0
		if Global.is_runner_mode:
			get_tree().change_scene_to_packed(runner_scene)
		else:
			get_tree().change_scene_to_packed(level_scene)
		
	if Input.is_key_pressed(KEY_M):
		Engine.time_scale = 1.0
		Global.score = 0
		if Global.has_method("set_current_sector"):
			Global.set_current_sector("debris")
		get_tree().change_scene_to_packed(menu_scene)
