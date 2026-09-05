extends Node2D


var meteor_scene: PackedScene = preload ("res://Scenes/meteor.tscn")
var laser_scene: PackedScene = preload ("res://Scenes/laser.tscn")
var powerup_scenes: Array[PackedScene] = [
	preload("res://Scenes/powerup.tscn"),
	preload("res://Scenes/health_powerup.tscn"), 
	preload("res://Scenes/bomb_powerup.tscn"),
	preload("res://Scenes/rapid_powerup.tscn"),
	preload("res://Scenes/spread_powerup.tscn")
	]
var explosion_scene: PackedScene = preload("res://Scenes/explosion.tscn")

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
	# Check if the player has the shield active
	if $Player.has_shield:
		# Break the shield, but don't touch the health!
		$Player.break_shield()
	else:
		# Normal damage logic
		health -= 1
		get_tree().call_group('ui', '_set_health', health)
		
		if health <= 0:
			get_tree().change_scene_to_file("res://Scenes/control.tscn")
		
		$Player.play_collision_sound()

func _on_player_laser(pos, custom_color = Color(1, 1, 1)):
	var laser = laser_scene.instantiate()
	
	# 1. Set the color and position BEFORE adding it to the tree 
	# (so _ready() picks up the correct color immediately)
	laser.laser_modulate = custom_color
	laser.position = pos
	
	# 2. Now add it to the scene tree
	$Lasers.add_child(laser)

func _on_powerup_timer_timeout():
	# Randomly pick either the Shield or Health scene from our array
	var random_powerup_scene = powerup_scenes.pick_random()
	var powerup = random_powerup_scene.instantiate()
	add_child(powerup)
	
	# Keep the X position random so the player has to move for it, 
	# but spawn it cleanly above the screen
	var width = ProjectSettings.get_setting("display/window/size/viewport_width")
	var rng = RandomNumberGenerator.new()
	var random_x = rng.randi_range(50, width - 50) # Keeps it away from the extreme edges
	
	powerup.position = Vector2(random_x, -25)
	
func _on_player_health_collected():
	if health < 3:
		health += 1
		get_tree().call_group('ui', '_set_health', health)

func _on_player_bomb_collected():
	# Grab every active meteor currently inside the Meteors node
	var active_meteors = $Meteors.get_children()
	
	for meteor in active_meteors:
		# Trigger the meteor's destruction logic so it plays its sound and animation
		meteor._on_area_entered(self)


func _on_player_bomb_used():
	var explosion = explosion_scene.instantiate()
	explosion.explosion_position = $Player.get_global_transform_with_canvas().origin
	
	add_child(explosion)
	
	# 2. Destroy all active meteors
	var active_meteors = $Meteors.get_children()
	for meteor in active_meteors:
		if meteor.has_method("explode"):
			meteor.explode()
