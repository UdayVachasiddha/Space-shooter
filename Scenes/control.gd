extends Control

var level_scene: PackedScene = load("res://Scenes/level.tscn")
@onready var personal_best_label = $MarginContainer2/PersonalBest

func _ready():
	$GameOver.play()
	$CenterContainer/VBoxContainer/Label2.text = $CenterContainer/VBoxContainer/Label2.text + str(Global.score)
	
func show_game_over():
	show()
	
	# Check for a new high score
	if Global.current_score > Global.best_score:
		Global.best_score = Global.current_score
		Global.save_highscore(Global.best_score)
		
	$MarginContainer2/PersonalBest.text = "" + str(Global.best_score)
	
# Called when the node enters the scene tree for the first time.
func _process(_delta):
	if Input.is_action_just_pressed("skip"):
		get_tree().change_scene_to_packed(level_scene)
