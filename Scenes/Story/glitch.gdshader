shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_nearest;
uniform float glitch_intensity : hint_range(0.0, 1.0) = 0.0;
uniform float scanline_intensity : hint_range(0.0, 1.0) = 0.15;
uniform bool matrix_mode = false;

// Pseudo random generator
float random(vec2 uv) {
    return fract(sin(dot(uv, vec2(12.9898, 78.233))) * 43758.5453123);
}

void fragment() {
    vec2 uv = SCREEN_UV;
    
    // Horizontal slice displacement during glitch
    if (glitch_intensity > 0.01) {
        float slice_y = floor(uv.y * 30.0);
        float slice_noise = random(vec2(slice_y, floor(TIME * 18.0)));
        if (slice_noise < glitch_intensity * 0.45) {
            float shift = (random(vec2(slice_y, TIME)) - 0.5) * 0.08 * glitch_intensity;
            uv.x += shift;
        }
    }
    
    // Chromatic aberration (RGB split)
    float split = glitch_intensity * 0.012;
    float r = texture(screen_texture, vec2(uv.x + split, uv.y)).r;
    float g = texture(screen_texture, uv).g;
    float b = texture(screen_texture, vec2(uv.x - split, uv.y)).b;
    vec3 color = vec3(r, g, b);
    
    // Scanlines
    float scanline = sin(uv.y * 720.0 * 3.14159) * 0.5 + 0.5;
    color *= 1.0 - (scanline * scanline_intensity);
    
    // Matrix Green Phosphor tint during matrix_mode
    if (matrix_mode) {
        float gray = dot(color, vec3(0.299, 0.587, 0.114));
        color = vec3(gray * 0.15, gray * 1.3, gray * 0.35);
        // Code flicker
        float flicker = random(vec2(floor(uv.x * 60.0), floor(uv.y * 40.0) + floor(TIME * 15.0)));
        if (flicker > 0.92) {
            color += vec3(0.1, 0.4, 0.2);
        }
    }
    
    COLOR = vec4(color, 1.0);
}
