shader_type canvas_item;

uniform float blur_amount : hint_range(0.0, 5.0) = 2.4;
uniform vec4 tint_color : source_color = vec4(0.85, 0.75, 0.7, 1.0);

void fragment() {
	vec2 ps = TEXTURE_PIXEL_SIZE * blur_amount;
	vec4 col = texture(TEXTURE, UV) * 0.22;
	col += texture(TEXTURE, UV + vec2(ps.x, 0.0)) * 0.15;
	col += texture(TEXTURE, UV - vec2(ps.x, 0.0)) * 0.15;
	col += texture(TEXTURE, UV + vec2(0.0, ps.y)) * 0.15;
	col += texture(TEXTURE, UV - vec2(0.0, ps.y)) * 0.15;
	col += texture(TEXTURE, UV + vec2(ps.x, ps.y)) * 0.09;
	col += texture(TEXTURE, UV - vec2(ps.x, ps.y)) * 0.09;
	
	COLOR = col * tint_color;
}
