shader_type canvas_item;

uniform float horizon_tilt : hint_range(0.0, 5.0) = 0.8;
uniform float horizon_y : hint_range(-1000.0, 1000.0) = -200.0; 

void vertex() {
	// The texture is centered, so VERTEX.y goes from -height/2 to height/2
	float y_norm = (VERTEX.y - horizon_y) / 500.0;
	// Only widen the bottom part (y_norm > 0)
	if (y_norm > 0.0) {
		VERTEX.x += VERTEX.x * (y_norm * horizon_tilt);
	} else {
		// shrink top slightly
		VERTEX.x -= VERTEX.x * (abs(y_norm) * horizon_tilt * 0.3);
	}
}
