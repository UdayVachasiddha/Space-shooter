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


func _on_score_timer_timeout():
	time_elapsed += 1
	$Label.text = str(time_elapsed)
	Global.score = time_elapsed
