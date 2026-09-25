extends Node

func _ready():
	print("Loading multiplayer_menu scene...")
	var scene = load("res://Scenes/Multiplayer/multiplayer_menu.tscn")
	assert(scene != null, "Failed to load multiplayer_menu.tscn")
	var inst = scene.instantiate()
	add_child(inst)
	print("✓ multiplayer_menu.tscn instantiated successfully!")
	inst.queue_free()
	get_tree().quit(0)
