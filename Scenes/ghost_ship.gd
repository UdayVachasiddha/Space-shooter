extends CharacterBody2D

var history: Array = []
var delay_time: float = 0.3
var time_passed: float = 0.0

var main_player_ref: Node = null

func _ready():
	add_to_group("player")
	
func setup(player_node: Node, tex: Texture2D):
	main_player_ref = player_node
	$Sprite2D.texture = tex
	$Sprite2D.modulate = Color(0.6, 0.6, 0.6, 0.9) # Shadow-Craft Color

func _physics_process(delta):
	if not is_instance_valid(main_player_ref):
		return
	
	var rot = 0.0
	if main_player_ref.has_node("PlayerImage"):
		rot = main_player_ref.get_node("PlayerImage").rotation
		
	history.append({"pos": main_player_ref.global_position, "rot": rot})
	time_passed += delta
	
	if time_passed >= delay_time and history.size() > 0:
		var state = history.pop_front()
		global_position = state["pos"]
		$Sprite2D.rotation = state["rot"]

func collect_powerup(type: int):
	# Relay powerup to the main player!
	if is_instance_valid(main_player_ref) and main_player_ref.has_method("collect_powerup"):
		main_player_ref.collect_powerup(type)
