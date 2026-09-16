shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear;

// Vignette
uniform float vignette_intensity : hint_range(0.0, 1.0) = 0.28;
uniform float vignette_opacity : hint_range(0.0, 1.0) = 0.75;

// Scanlines
uniform float scanline_intensity : hint_range(0.0, 1.0) = 0.06;

// Damage / Glitch Kick
uniform float hit_flash_intensity : hint_range(0.0, 1.0) = 0.0;

// Critical Hull Alarm (Pulsing Red Vignette)
uniform float critical_pulse : hint_range(0.0, 1.0) = 0.0;

// EMP Shockwave Distortion
uniform vec2 shockwave_center = vec2(0.5, 0.5);
uniform float shockwave_progress : hint_range(0.0, 1.0) = 0.0;
uniform float shockwave_size : hint_range(0.0, 0.2) = 0.08;
uniform float shockwave_strength : hint_range(0.0, 0.1) = 0.035;

void fragment() {
    vec2 uv = SCREEN_UV;
    
    // 1. EMP Shockwave Refraction Ripple
    if (shockwave_progress > 0.001 && shockwave_progress < 0.999) {
        vec2 diff = uv - shockwave_center;
        diff.x *= 1.7777; // 16:9 aspect compensation
        float d = length(diff);
        float wave_radius = shockwave_progress * 1.6;
        
        if (d >= wave_radius - shockwave_size && d <= wave_radius + shockwave_size) {
            float dist_from_crest = d - wave_radius;
            float falloff = 1.0 - pow(abs(dist_from_crest / shockwave_size), 0.75);
            float offset_amount = falloff * shockwave_strength * (1.0 - shockwave_progress);
            vec2 dir = normalize(diff);
            dir.x /= 1.7777;
            uv += dir * offset_amount;
        }
    }
    
    // 2. Chromatic Aberration (Hit Flash kick)
    float split = hit_flash_intensity * 0.012;
    float r = texture(screen_texture, vec2(uv.x + split, uv.y)).r;
    float g = texture(screen_texture, uv).g;
    float b = texture(screen_texture, vec2(uv.x - split, uv.y)).b;
    vec3 color = vec3(r, g, b);
    
    // Brief white flash on intense hit
    if (hit_flash_intensity > 0.3) {
        color = mix(color, vec3(1.0, 1.0, 1.0), (hit_flash_intensity - 0.3) * 0.4);
    }
    
    // 3. Scanlines
    if (scanline_intensity > 0.001) {
        float scanline = sin(uv.y * 720.0 * 3.14159) * 0.5 + 0.5;
        color *= 1.0 - (scanline * scanline_intensity);
    }
    
    // 4. Corner Vignette
    float dist = distance(uv, vec2(0.5, 0.5));
    float vig = smoothstep(0.85, 0.85 - vignette_intensity, dist);
    color = mix(color * vig, color, 1.0 - vignette_opacity);
    
    // 5. Critical Hull Warning (Red pulsating perimeter vignette)
    if (critical_pulse > 0.01) {
        float edge_danger = smoothstep(0.35, 0.72, dist);
        vec3 red_glow = vec3(1.0, 0.06, 0.08);
        color = mix(color, red_glow, edge_danger * critical_pulse * 0.7);
    }
    
    COLOR = vec4(color, 1.0);
}
