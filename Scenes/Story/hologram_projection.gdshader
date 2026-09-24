shader_type canvas_item;

uniform vec4 hologram_color : source_color = vec4(0.2, 0.95, 0.65, 0.45);
uniform float scanline_speed : hint_range(1.0, 30.0) = 8.0;
uniform float scanline_count : hint_range(10.0, 100.0) = 40.0;
uniform float desync_amount : hint_range(0.0, 1.0) = 0.0;
uniform float flicker_amount : hint_range(0.0, 1.0) = 0.15;

float random(vec2 uv) {
    return fract(sin(dot(uv, vec2(12.9898, 78.233))) * 43758.5453123);
}

void fragment() {
    vec2 uv = UV;
    
    // Digital slice offset during desync
    if (desync_amount > 0.05) {
        float slice_y = floor(uv.y * 22.0);
        float noise = random(vec2(slice_y, floor(TIME * 24.0)));
        if (noise < desync_amount * 0.6) {
            uv.x += (random(vec2(slice_y, TIME)) - 0.5) * 0.12 * desync_amount;
        }
    }
    
    // RGB chromatic fringe
    float split = 0.012 + (desync_amount * 0.025);
    float r = texture(TEXTURE, vec2(uv.x + split, uv.y)).r;
    float g = texture(TEXTURE, uv).g;
    float b = texture(TEXTURE, vec2(uv.x - split, uv.y)).b;
    float alpha = texture(TEXTURE, uv).a;
    
    if (alpha < 0.05) {
        discard;
    }
    
    // Holographic scanlines
    float scanline = sin(uv.y * scanline_count + TIME * scanline_speed) * 0.5 + 0.5;
    
    // Subtle digital flicker
    float flicker = 1.0 - (random(vec2(floor(TIME * 15.0), 0.0)) * flicker_amount);
    
    vec3 holo_rgb = mix(vec3(r, g, b), hologram_color.rgb * 1.5, 0.65);
    holo_rgb += scanline * hologram_color.rgb * 0.35;
    
    float final_alpha = alpha * hologram_color.a * flicker * (0.7 + scanline * 0.3);
    if (desync_amount > 0.05) {
        final_alpha *= (0.6 + random(vec2(TIME, 0.0)) * 0.4);
    }
    
    COLOR = vec4(holo_rgb, final_alpha);
}
