extends CanvasLayer

var image = load("res://Graphics/PNG/UI/playerLife1_red.png")
var time_elapsed := 0
# Called when the node enters the scene tree for the first time.
func _set_health(amount):
	#remove all children
	for child in $MarginContainer/HBoxContainer.get_children():
		child.queue_free()
		
	#create new children amount is set by health
	for i in amount:
		var text_rect = TextureRect.new()
		text_rect.texture = image
		$MarginContainer/HBoxContainer.add_child(text_rect)
		text_rect.stretch_mode = TextureRect.STRETCH_KEEP
		text_rect.size += Vector2(120, 250)


func _ready():
	add_to_group('ui')
	Global.score = 0
	_update_score(Global.score)

func _update_score(amount: int):
	$Label.text = str(amount)

func _on_score_timer_timeout():
	time_elapsed += 1
	Global.score += 2
	_update_score(Global.score)

# --- Powerup Timer Bars (Subway Surfers Style) ---
var powerup_bar_scene: PackedScene = preload("res://Scenes/powerup_bar.tscn")

var tex_rapid: Texture2D = preload("res://Graphics/PNG/Power-ups/bolt_gold.png")
var tex_spread: Texture2D = preload("res://Graphics/PNG/Power-ups/powerupGreen_bolt.png")
var tex_shield: Texture2D = preload("res://Graphics/PNG/Power-ups/shield_gold.png")
var tex_bomb: Texture2D = preload("res://Graphics/PNG/Power-ups/bold_silver.png")

func show_powerup_bar(id: String, title: String, tex: Texture2D, color: Color, duration: float, is_timed: bool = true):
	if not has_node("PowerupContainer"):
		return
		
	# If already active, refresh duration
	for child in $PowerupContainer.get_children():
		if child.powerup_id == id:
			child.refresh(duration)
			return
			
	var bar = powerup_bar_scene.instantiate()
	$PowerupContainer.add_child(bar)
	bar.setup(id, title, tex, color, duration, is_timed)

func remove_powerup_bar(id: String):
	if not has_node("PowerupContainer"):
		return
	for child in $PowerupContainer.get_children():
		if child.powerup_id == id:
			child.finish()

func _on_powerup_activated(type: int, duration: float):
	match type:
		3: # RAPID FIRE
			show_powerup_bar("rapid", "RAPID FIRE", tex_rapid, Color(1.0, 0.85, 0.15), duration, true)
		4: # SPREAD FIRE
			show_powerup_bar("spread", "SPREAD FIRE", tex_spread, Color(0.2, 1.0, 0.4), duration, true)

func _on_shield_updated(active: bool):
	if active:
		show_powerup_bar("shield", "SHIELD", tex_shield, Color(0.25, 0.85, 1.0), 0.0, false)
	else:
		remove_powerup_bar("shield")

func _on_bomb_updated(active: bool):
	if active:
		show_powerup_bar("bomb", "EMP BOMB", tex_bomb, Color(1.0, 0.35, 0.35), 0.0, false)
	else:
		remove_powerup_bar("bomb")
