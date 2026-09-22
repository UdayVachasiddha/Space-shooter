extends Node2D

const VANISHING_POINT = Vector2(640, -120)
const GRID_COLOR = Color(0.1, 0.5, 0.8, 0.18)

func _draw():
	var view_w = 1280.0
	var view_h = 720.0
	
	# Draw perspective rays from vanishing point to bottom border
	for x in range(0, int(view_w) + 120, 120):
		var bottom_pt = Vector2(x, view_h + 50.0)
		draw_line(VANISHING_POINT, bottom_pt, GRID_COLOR, 1.5)
		
	# Draw horizontal depth rings
	for d in [0.2, 0.35, 0.5, 0.65, 0.8, 0.95]:
		var y = lerpf(100.0, view_h, d)
		draw_line(Vector2(0, y), Vector2(view_w, y), Color(0.1, 0.4, 0.7, 0.08 + d * 0.12), 1.0)
