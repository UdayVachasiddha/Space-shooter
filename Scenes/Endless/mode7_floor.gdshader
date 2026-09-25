shader_type canvas_item;

uniform vec4 grid_color : source_color = vec4(0.12, 0.95, 1.0, 0.90);
uniform vec4 grid_sub_color : source_color = vec4(0.04, 0.55, 0.85, 0.55);
uniform vec4 floor_color : source_color = vec4(0.0, 0.0, 0.0, 0.0);
uniform vec4 horizon_glow : source_color = vec4(0.2, 0.95, 1.0, 0.70);
uniform float horizon_y = 0.0;
uniform float fov = 0.85;
uniform float camera_height = 0.38;
uniform float scroll_speed = 3.5;
uniform float bank_skew = 0.0;
uniform float grid_density = 14.0;

void fragment() {
	if (horizon_y > 0.001 && UV.y < horizon_y) {
		COLOR = vec4(0.0);
	} else {
		float norm_y = UV.y;
		if (horizon_y > 0.001) {
			norm_y = (UV.y - horizon_y) / max(1.0 - horizon_y, 0.001);
		}
		float depth = max(norm_y, 0.001);

		// Mode 7 True 3D Perspective Projection:
		// Longitudinal lines fan outward from the center of the horizon (UV.x = 0.5) to the bottom of the screen
		// by dividing relative X coordinate by Z-depth (uv.x / depth).
		float rel_x = (UV.x - 0.5) + bank_skew * (1.0 - depth) * 0.25;
		float u_proj = (rel_x / depth) * grid_density;

		// Transverse lines receding into the distance at 1.0 / depth
		float v_proj = ((camera_height / depth) * 2.5 + TIME * scroll_speed) * grid_density * 0.12;

		// Anti-aliased sub-pixel procedural grid
		// 1. Longitudinal (vertical fanning) lines
		float line_u = abs(fract(u_proj - 0.5) - 0.5) / max(fwidth(u_proj), 0.001);
		float alpha_u = 1.0 - clamp(line_u, 0.0, 1.0);
		float major_line_u = abs(fract(u_proj * 0.25 - 0.5) - 0.5) / max(fwidth(u_proj * 0.25), 0.001);
		float major_alpha_u = 1.0 - clamp(major_line_u, 0.0, 1.0);

		// 2. Transverse (horizontal receding) lines
		float line_v = abs(fract(v_proj - 0.5) - 0.5) / max(fwidth(v_proj), 0.001);
		float alpha_v = 1.0 - clamp(line_v, 0.0, 1.0);
		float major_line_v = abs(fract(v_proj * 0.25 - 0.5) - 0.5) / max(fwidth(v_proj * 0.25), 0.001);
		float major_alpha_v = 1.0 - clamp(major_line_v, 0.0, 1.0);

		float sub_line = max(alpha_u, alpha_v);
		float major_line = max(major_alpha_u, major_alpha_v);

		// Trench boundary side-gutters (Star Fox flight corridor feel)
		float trench_border = abs(rel_x / depth) * grid_density * 0.1 - 1.8;
		float trench_glow = smoothstep(0.0, 0.15, -abs(trench_border));

		// Depth fog & atmospheric fade towards vanishing horizon
		float depth_fog = smoothstep(0.015, 0.45, depth);
		
		// Blend floor base + subtle trench sheen + neon grid
		vec4 col = floor_color;
		col = mix(col, grid_sub_color, sub_line * 0.75);
		col = mix(col, grid_color, major_line);
		col = mix(col, grid_color, trench_glow * 0.6);

		// Atmospheric horizon glow
		float horizon_haze = pow(1.0 - norm_y, 4.0);
		col = mix(col, horizon_glow, horizon_haze * 0.70);

		// Grid line mask so floor is transparent between lines
		float grid_presence = max(max(sub_line * 0.75, major_line), trench_glow * 0.6);
		float final_alpha = mix(floor_color.a, grid_color.a, grid_presence);
		final_alpha = max(final_alpha, horizon_haze * horizon_glow.a);

		// Bring back line opacity to 90% (0.90)
		col.a = clamp(final_alpha * depth_fog, 0.0, 0.90);

		COLOR = col;
	}
}
