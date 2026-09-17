extends Node

func _ready():
	print("Loading lobby_room scene...")
	var scene = load("res://Scenes/Multiplayer/lobby_room.tscn")
	assert(scene != null, "Failed to load lobby_room.tscn")
	var inst = scene.instantiate()
	add_child(inst)
	print("✓ lobby_room.tscn instantiated successfully!")
	inst.queue_free()
	get_tree().quit(0)
