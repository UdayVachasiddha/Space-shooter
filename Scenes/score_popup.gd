extends Node2D

func setup(text_content: String, color: Color = Color(1.0, 0.88, 0.2)):
	$Label.text = text_content
	$Label.modulate = color

func _ready():
	var tween = create_tween().set_parallel(true)
	tween.tween_property(self, "position:y", position.y - 45.0, 0.65).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "modulate:a", 0.0, 0.65).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.chain().tween_callback(queue_free)
