extends Node2D


var meteor_scene: PackedScene = preload ("res://Scenes/meteor.tscn")
var laser_scene: PackedScene = preload ("res://Scenes/laser.tscn")

var health: int = 3

func _ready():
	get_tree().call_group('ui', '_set_health', health)
	$Music.play()

func _on_meteor_timer_timeout():
	var meteor = meteor_scene.instantiate()
	$Meteors.add_child(meteor)

	#connect the signal
	meteor.connect('collision', _on_meteor_collision)

func _on_meteor_collision():
	health -= 1
	get_tree().call_group('ui', '_set_health', health)
	
	if health <= 0:
		get_tree().change_scene_to_file("res://Scenes/control.tscn")
	$Player.play_collision_sound()

func _on_player_laser(pos):
	var laser = laser_scene.instantiate()
	$Lasers.add_child(laser)
	laser.position = pos
