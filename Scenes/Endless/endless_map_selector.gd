extends Control

signal map_selected(map_id: String, scene_path: String)
signal closed()

@onready var m1_score = $Panel/VBoxContainer/GridContainer/Card1/VBox/ScoreLabel
@onready var m2_score = $Panel/VBoxContainer/GridContainer/Card2/VBox/ScoreLabel
@onready var m3_score = $Panel/VBoxContainer/GridContainer/Card3/VBox/ScoreLabel
@onready var m4_score = $Panel/VBoxContainer/GridContainer/Card4/VBox/ScoreLabel

func _ready():
	_refresh_scores()

func _refresh_scores():
	if m1_score: m1_score.text = "BEST: %d" % Global.get_map_highscore("map1_inertia")
	if m2_score: m2_score.text = "BEST: %d" % Global.get_map_highscore("map2_depth")
	if m3_score: m3_score.text = "BEST: %d" % Global.get_map_highscore("map3_ghost")
	if m4_score: m4_score.text = "BEST: %d" % Global.get_map_highscore("map4_mirror")

func _on_map1_launch_pressed():
	_launch_map("map1_inertia")

func _on_map2_launch_pressed():
	_launch_map("map2_depth")

func _on_map3_launch_pressed():
	_launch_map("map3_ghost")

func _on_map4_launch_pressed():
	_launch_map("map4_mirror")

func _launch_map(map_id: String):
	Global.current_endless_map = map_id
	var map_info = Global.ENDLESS_MAPS.get(map_id, Global.ENDLESS_MAPS["map1_inertia"])
	map_selected.emit(map_id, map_info.scene)
	get_tree().change_scene_to_file(map_info.scene)

func _on_close_btn_pressed():
	closed.emit()
	hide()
