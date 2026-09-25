extends Node

func _ready():
	var menu_scene = load("res://Scenes/main_menu.tscn")
	var inst = menu_scene.instantiate()
	add_child(inst)
	
	var btn = inst.get_node("SettingsBtn")
	print("SettingsBtn size: ", btn.size)
	print("SettingsBtn pivot_offset: ", btn.pivot_offset)
	assert(btn.pivot_offset == Vector2(26, 26), "Pivot offset must be (26, 26)")
	print("✓ SettingsBtn pivot_offset is perfectly centered at (26, 26)")
	
	inst.queue_free()
	get_tree().quit(0)
