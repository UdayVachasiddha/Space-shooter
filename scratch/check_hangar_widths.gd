extends Node

func _ready():
	var hangar_scene = load("res://Scenes/hangar.tscn")
	var inst = hangar_scene.instantiate()
	add_child(inst)
	
	var main_layout = inst.get_node("MainLayout")
	_print_min_sizes(main_layout, 0)
	
	inst.queue_free()
	get_tree().quit(0)

func _print_min_sizes(node: Node, depth: int):
	if node is Control:
		var ms = node.get_combined_minimum_size()
		if ms.x > 400:
			var indent = "  ".repeat(depth)
			print("%s%s (%s): min_size = %s" % [indent, node.name, node.get_class(), str(ms)])
	for c in node.get_children():
		_print_min_sizes(c, depth + 1)
