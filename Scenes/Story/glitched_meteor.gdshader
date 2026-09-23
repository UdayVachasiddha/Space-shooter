shader_type canvas_item;

uniform float glitch_intensity : hint_range(0.0, 1.0) = 0.35;
uniform float scanline_density : hint_range(10.0, 150.0) = 45.0;
uniform vec4 matrix_tint : source_color = vec4(0.25, 1.0, 0.65, 1.0);
uniform float flicker_speed : hint_range(1.0, 40.0) = 14.0;

// Pseudo-random noise
float random(vec2 uv) {
    return fract(sin(dot(uv, vec2(12.9898, 78.233))) * 43758.5453123);
}

void fragment() {
    vec2 uv = UV;
    
    // Digital slice displacement glitch
    if (glitch_intensity > 0.05) {
        float slice_y = floor(uv.y * 18.0);
        float slice_noise = random(vec2(slice_y, floor(TIME * flicker_speed)));
        if (slice_noise < glitch_intensity * 0.4) {
            float shift = (random(vec2(slice_y, TIME)) - 0.5) * 0.06 * glitch_intensity;
            uv.x += shift;
        }
    }
    
    // Chromatic aberration RGB split
    float split = glitch_intensity * 0.015;
    float r = texture(TEXTURE, vec2(uv.x + split, uv.y)).r;
    float g = texture(TEXTURE, uv).g;
    float b = texture(TEXTURE, vec2(uv.x - split, uv.y)).b;
    float a = texture(TEXTURE, uv).a;
    
    vec4 base_col = vec4(r, g, b, a);
    
    // Matrix phosphor scanlines overlay
    float scanline = sin(uv.y * scanline_density * 3.14159) * 0.5 + 0.5;
    vec3 tinted = mix(base_col.rgb, base_col.rgb * matrix_tint.rgb * 1.35, 0.45);
    tinted -= scanline * 0.12 * glitch_intensity;
    
    // Micro data code flicker
    float code_flicker = random(vec2(floor(uv.x * 25.0), floor(uv.y * 20.0) + floor(TIME * flicker_speed)));
    if (code_flicker > 0.94) {
        tinted += matrix_tint.rgb * 0.35 * glitch_intensity;
    }
    
    COLOR = vec4(tinted, a);
}
