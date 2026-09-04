extends Control

var level_scene: PackedScene = load("res://Scenes/level.tscn")
@onready var score_label = $CenterContainer/VBoxContainer/Label2
@onready var personal_best_label = $MarginContainer2/PersonalBest

var is_new_record: bool = false
var animated_score: int = 0

func _ready():
	$GameOver.play()
	
	var final_score = Global.score
	if final_score > Global.best_score:
		Global.best_score = final_score
		Global.save_highscore(Global.best_score)
		is_new_record = true
		
	personal_best_label.text = "Personal Best: " + str(Global.best_score)
	score_label.text = "Score: 0"
	
	# Smoothly count score up to final score over 1.2 seconds
	var tween = create_tween()
	tween.tween_method(update_displayed_score, 0, final_score, 1.2).set_trans(Tween.TRANS_CIRC).set_ease(Tween.EASE_OUT)
	
	if is_new_record and final_score > 0:
		tween.chain().tween_callback(flash_new_record)

func update_displayed_score(val: int):
	animated_score = val
	score_label.text = "Score: " + str(val)

func flash_new_record():
	personal_best_label.text = "★ NEW BEST: " + str(Global.best_score) + " ★"
	personal_best_label.modulate = Color(1.0, 0.85, 0.2)
	var pulse_tween = create_tween().set_loops(4)
	pulse_tween.tween_property(personal_best_label, "modulate:a", 0.3, 0.15)
	pulse_tween.tween_property(personal_best_label, "modulate:a", 1.0, 0.15)

func _process(_delta):
	if Input.is_action_just_pressed("skip"):
		Global.score = 0
		get_tree().change_scene_to_packed(level_scene)
