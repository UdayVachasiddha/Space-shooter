shader_type canvas_item;

uniform vec4 grid_color : source_color = vec4(0.12, 0.88, 1.0, 0.60);
uniform vec4 grid_sub_color : source_color = vec4(0.04, 0.45, 0.75, 0.35);
uniform vec4 floor_color : source_color = vec4(0.0, 0.0, 0.0, 0.0);
uniform vec4 horizon_glow : source_color = vec4(0.2, 0.95, 1.0, 0.40);
uniform float horizon_y = 0.0;
uniform float fov = 0.85;
uniform float camera_height = 0.38;
uniform float scroll_speed = 3.5;
uniform float bank_skew = 0.0;
uniform float grid_density = 16.0;

void fragment() {
	if (horizon_y > 0.001 && UV.y < horizon_y) {
		COLOR = vec4(0.0);
	} else {
		float norm_y = UV.y;
		if (horizon_y > 0.001) {
			norm_y = (UV.y - horizon_y) / max(1.0 - horizon_y, 0.001);
		}
		float depth = max(norm_y, 0.001);

		// Mode 7 Perspective division
		float z = camera_height / depth;
		float x = (UV.x - 0.5 + bank_skew * (1.0 - depth) * 0.35) * z * fov * 2.0;
		float y = z * 2.5 + TIME * scroll_speed;

		vec2 floor_uv = vec2(x, y) * grid_density * 0.1;

		// Anti-aliased sub-pixel procedural grid
		vec2 grid = abs(fract(floor_uv - 0.5) - 0.5) / max(fwidth(floor_uv), vec2(0.001));
		float line = min(grid.x, grid.y);
		float line_alpha = 1.0 - clamp(line, 0.0, 1.0);

		// Major grid lines (every 4th line)
		vec2 major_grid = abs(fract(floor_uv * 0.25 - 0.5) - 0.5) / max(fwidth(floor_uv * 0.25), vec2(0.001));
		float major_line = min(major_grid.x, major_grid.y);
		float major_alpha = 1.0 - clamp(major_line, 0.0, 1.0);

		// Trench boundary side-gutters (Star Fox flight corridor feel)
		float trench_border = abs(x) - 1.8;
		float trench_glow = smoothstep(0.0, 0.15, -abs(trench_border));

		// Depth fog & atmospheric fade towards horizon
		float depth_fog = smoothstep(0.01, 0.65, depth);
		
		// Blend floor base + subtle trench sheen + neon grid
		vec4 col = floor_color;
		col = mix(col, grid_sub_color, line_alpha * 0.7);
		col = mix(col, grid_color, major_alpha);
		col = mix(col, grid_color, trench_glow * 0.5);

		// Atmospheric horizon glow
		float horizon_haze = pow(1.0 - norm_y, 4.0);
		col = mix(col, horizon_glow, horizon_haze * 0.5);

		// Grid line mask so floor is transparent between lines
		float grid_presence = max(max(line_alpha * 0.7, major_alpha), trench_glow * 0.5);
		float final_alpha = mix(floor_color.a, grid_color.a, grid_presence);
		final_alpha = max(final_alpha, horizon_haze * horizon_glow.a);

		// Cap max opacity of lines at exactly 60% (0.60)
		col.a = clamp(final_alpha * depth_fog, 0.0, 0.60);

		COLOR = col;
	}
}
