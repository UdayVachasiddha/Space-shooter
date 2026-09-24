shader_type canvas_item;

uniform vec4 bg_color : source_color = vec4(0.015, 0.01, 0.035, 1.0);
uniform vec4 nebula_color_a : source_color = vec4(0.52, 0.15, 0.78, 1.0); // Violet / Magenta or Deep Cyan
uniform vec4 nebula_color_b : source_color = vec4(0.82, 0.32, 0.68, 1.0); // Warm Pink / Teal
uniform vec4 dust_color : source_color = vec4(0.03, 0.015, 0.06, 1.0);     // Dark obscuring dust lanes
uniform vec4 core_color : source_color = vec4(0.95, 0.92, 1.0, 1.0);      // High-energy stellar core
uniform float band_angle : hint_range(-3.14, 3.14) = 0.42;                // ~24 degree diagonal
uniform float band_width : hint_range(0.05, 0.8) = 0.32;
uniform float band_offset_y : hint_range(-1.0, 1.0) = -0.06;              // Positioned in upper half for horizon depth
uniform float drift_speed : hint_range(0.0, 0.1) = 0.012;
uniform float star_density : hint_range(0.0, 2.0) = 1.0;
uniform float horizon_perspective : hint_range(0.0, 1.5) = 0.35;          // Compresses Y upward for 3D tilt

// Pseudo-random hash
float hash(vec2 p) {
    p = fract(p * vec2(123.34, 456.21));
    p += dot(p, p + 45.32);
    return fract(p.x * p.y);
}

// 2D Value Noise
float noise(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    vec2 u = f * f * (3.0 - 2.0 * f);
    float a = hash(i + vec2(0.0, 0.0));
    float b = hash(i + vec2(1.0, 0.0));
    float c = hash(i + vec2(0.0, 1.0));
    float d = hash(i + vec2(1.0, 1.0));
    return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

// 5-octave Fractal Brownian Motion
float fbm(vec2 p) {
    float v = 0.0;
    float a = 0.52;
    vec2 shift = vec2(100.0);
    mat2 rot = mat2(vec2(cos(0.55), sin(0.55)), vec2(-sin(0.55), cos(0.55)));
    for (int i = 0; i < 5; ++i) {
        v += a * noise(p);
        p = rot * p * 2.04 + shift;
        a *= 0.48;
    }
    return v;
}

void fragment() {
    vec2 uv = UV;
    
    // Virtual 3D horizon perspective compression
    if (horizon_perspective > 0.01) {
        float p_factor = mix(1.0 - horizon_perspective * 0.4, 1.0 + horizon_perspective * 0.3, uv.y);
        uv.x = (uv.x - 0.5) * p_factor + 0.5;
    }
    
    // Rotate coordinates to diagonal galaxy band axis
    float c = cos(band_angle);
    float s = sin(band_angle);
    vec2 centered = uv - vec2(0.5, 0.48);
    vec2 rot_uv = vec2(c * centered.x - s * centered.y, s * centered.x + c * centered.y);
    
    // Subtle animated cosmic drift
    vec2 drift = vec2(TIME * drift_speed, TIME * drift_speed * 0.35);
    
    // Multi-scale cloud noise
    float n_base = fbm((rot_uv * 3.4) + drift);
    float n_fine = fbm((rot_uv * 7.2) - drift * 0.8);
    float n_dust = fbm((rot_uv * 4.8) + drift * 0.5 + vec2(15.2, 42.1));
    
    // Galactic band Gaussian profile
    float dist_from_band = abs(rot_uv.y - band_offset_y);
    float band_profile = exp(-pow(dist_from_band / band_width, 2.0));
    
    // Blend nebula gas with dark dust lanes
    float gas_density = clamp((n_base * 0.7 + n_fine * 0.3) * band_profile * 1.85, 0.0, 1.0);
    float dust_density = smoothstep(0.48, 0.72, n_dust * band_profile);
    
    // Stellar core brilliance
    float core_intensity = smoothstep(0.48, 0.95, n_base * band_profile * 2.2);
    
    // Composition
    vec3 col = bg_color.rgb;
    vec3 nebula_rgb = mix(nebula_color_a.rgb, nebula_color_b.rgb, clamp(n_fine * 1.3, 0.0, 1.0));
    col = mix(col, nebula_rgb, gas_density);
    col = mix(col, dust_color.rgb, dust_density * 0.75); // Dark cosmic dust absorption
    col += core_color.rgb * core_intensity * 0.65;
    
    // Multi-layer procedural stars
    if (star_density > 0.01) {
        // Layer 1: Dense micro-star background
        vec2 suv1 = uv * 140.0;
        vec2 sid1 = floor(suv1);
        float r1 = hash(sid1);
        if (r1 > (1.0 - 0.045 * star_density)) {
            vec2 spos1 = fract(suv1) - vec2(0.5);
            float d1 = length(spos1);
            float b1 = smoothstep(0.28, 0.01, d1) * (0.35 + 0.65 * r1);
            col += vec3(b1 * 0.85);
        }
        
        // Layer 2: Medium twinkling stars with slight color tints
        vec2 suv2 = uv * 65.0;
        vec2 sid2 = floor(suv2);
        float r2 = hash(sid2);
        if (r2 > (1.0 - 0.018 * star_density)) {
            vec2 spos2 = fract(suv2) - vec2(0.5);
            float d2 = length(spos2);
            float twinkle = sin(TIME * (2.5 + r2 * 6.0) + r2 * 6.28) * 0.35 + 0.65;
            float b2 = smoothstep(0.32, 0.02, d2) * twinkle;
            vec3 star_col = mix(vec3(1.0), mix(nebula_color_a.rgb, nebula_color_b.rgb, 0.5), 0.4);
            col += star_col * b2 * 1.1;
        }
        
        // Layer 3: Rare bright stars with anamorphic horizontal lens flare
        vec2 suv3 = uv * 24.0;
        vec2 sid3 = floor(suv3);
        float r3 = hash(sid3);
        if (r3 > 0.982) {
            vec2 spos3 = fract(suv3) - vec2(0.5);
            float d3 = length(spos3);
            float flare_h = max(0.0, 1.0 - abs(spos3.y) * 8.0) * max(0.0, 1.0 - abs(spos3.x) * 1.5);
            float flare_v = max(0.0, 1.0 - abs(spos3.x) * 8.0) * max(0.0, 1.0 - abs(spos3.y) * 1.5);
            float b3 = smoothstep(0.35, 0.02, d3) + (flare_h + flare_v) * 0.55;
            col += core_color.rgb * b3 * 1.25;
        }
    }
    
    COLOR = vec4(col, 1.0);
}
