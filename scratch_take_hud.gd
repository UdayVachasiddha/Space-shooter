extends Node

var story_scene: PackedScene = preload("res://Scenes/Story/story_level.tscn")
var inst: Node2D = null

func _ready():
	inst = story_scene.instantiate()
	add_child(inst)
	
	# Start gameplay immediately to bypass intro dialogue
	if inst.has_method("_start_gameplay"):
		inst._start_gameplay()
		
	# Let frames render
	await get_tree().create_timer(0.4).timeout
	take_shot("C:/Users/Uday/.gemini/antigravity-ide/brain/58e6a8d2-c0c6-42bc-9ce4-8504c0deb359/hud_full_health.png")
	
	# Damage to 2 HP
	inst.health = 2
	inst.hud._set_health(2)
	await get_tree().create_timer(0.3).timeout
	take_shot("C:/Users/Uday/.gemini/antigravity-ide/brain/58e6a8d2-c0c6-42bc-9ce4-8504c0deb359/hud_damaged_2hp.png")
	
	# Damage to 1 HP
	inst.health = 1
	inst.hud._set_health(1)
	await get_tree().create_timer(0.3).timeout
	take_shot("C:/Users/Uday/.gemini/antigravity-ide/brain/58e6a8d2-c0c6-42bc-9ce4-8504c0deb359/hud_critical_1hp.png")
	
	get_tree().quit(0)

func take_shot(path: String):
	var img = get_viewport().get_texture().get_image()
	img.save_png(path)
	print("Saved screenshot: " + path)
