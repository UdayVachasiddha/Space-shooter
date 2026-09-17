extends Node

func _ready():
	var mp_scene = load("res://Scenes/Multiplayer/multiplayer_menu.tscn")
	var inst = mp_scene.instantiate()
	add_child(inst)
	
	var vbox = inst.get_node("VBox")
	_print_min_sizes(vbox, 0)
	
	inst.queue_free()
	get_tree().quit(0)

func _print_min_sizes(node: Node, depth: int):
	if node is Control:
		var ms = node.get_combined_minimum_size()
		if ms.x > 500:
			var indent = "  ".repeat(depth)
			print("%s%s (%s): min_size = %s" % [indent, node.name, node.get_class(), str(ms)])
	for c in node.get_children():
		_print_min_sizes(c, depth + 1)
