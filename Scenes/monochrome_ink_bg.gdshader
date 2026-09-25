shader_type canvas_item;
render_mode unshaded, blend_mix;

uniform float time : hint_range(0.0, 100.0) = 0.0;
uniform vec2 scroll_offset = vec2(0.0, 0.0);
uniform float parallax_strength = 1.0;

// Noise functions for organic effects
float hash(vec2 p) {
    return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    
    float a = hash(i);
    float b = hash(i + vec2(1.0, 0.0));
    float c = hash(i + vec2(0.0, 1.0));
    float d = hash(i + vec2(1.0, 1.0));
    
    return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

float fbm(vec2 p) {
    float value = 0.0;
    float amplitude = 0.5;
    for (int i = 0; i < 3; i++) {
        value += amplitude * noise(p);
        p *= 2.0;
        amplitude *= 0.5;
    }
    return value;
}

// Function to draw thin hand-drawn lines
float sketch_line(vec2 p, vec2 a, vec2 b, float width) {
    vec2 pa = p - a;
    vec2 ba = b - a;
    float h = clamp(dot(pa, ba) / dot(ba, ba), 0.0, 1.0);
    float dist = length(pa - ba * h);
    
    // Hand-drawn variation
    float ink_variation = noise(p * 40.0) * 0.3;
    float effective_width = width + ink_variation * width;
    
    return smoothstep(effective_width, effective_width * 0.5, dist);
}

// Function to draw hand-drawn circles
float sketch_circle(vec2 p, vec2 center, float radius, float width) {
    float dist = length(p - center);
    
    // Hand-drawn radius variation
    float angle = atan(p.y - center.y, p.x - center.x);
    float radius_variation = sin(angle * 8.0 + time * 0.1) * 0.02;
    float effective_radius = radius + radius_variation;
    
    float ink_variation = noise(p * 35.0) * 0.25;
    float effective_width = width + ink_variation * width;
    
    return smoothstep(effective_width, effective_width * 0.5, abs(dist - effective_radius));
}

// Function to draw orbital paths with artistic breaks
float artistic_orbit(vec2 uv, vec2 center, float radius, float arc_start, float arc_end, float width) {
    vec2 to_center = uv - center;
    float dist = length(to_center);
    float angle = atan(to_center.y, to_center.x);
    
    if (angle < 0.0) angle += 6.28318;
    
    float radius_match = smoothstep(width, width * 0.5, abs(dist - radius));
    
    // Artistic breaks in orbital path
    float arc_length = arc_end - arc_start;
    float normalized_angle = (angle - arc_start) / arc_length;
    float break_pattern = smoothstep(0.12, 0.18, fract(normalized_angle * 3.0));
    
    float arc_match = smoothstep(0.1, 0.0, min(abs(angle - arc_start), abs(angle - arc_end)));
    
    return radius_match * arc_match * break_pattern;
}

// Function to draw rectangular structures
float sketch_rect(vec2 uv, vec2 center, vec2 size, float width, float rotation) {
    vec2 local_uv = uv - center;
    float cos_r = cos(-rotation);
    float sin_r = sin(-rotation);
    vec2 rotated_uv = vec2(
        local_uv.x * cos_r - local_uv.y * sin_r,
        local_uv.x * sin_r + local_uv.y * cos_r
    );
    
    vec2 half_size = size * 0.5;
    
    // Distance to rectangle edges
    float dx = max(abs(rotated_uv.x) - half_size.x, 0.0);
    float dy = max(abs(rotated_uv.y) - half_size.y, 0.0);
    float dist = sqrt(dx * dx + dy * dy);
    
    // Check if inside rectangle
    bool inside = abs(rotated_uv.x) < half_size.x && abs(rotated_uv.y) < half_size.y;
    
    if (inside) {
        // Inside - draw inner details
        float inner_dist = min(
            half_size.x - abs(rotated_uv.x),
            half_size.y - abs(rotated_uv.y)
        );
        return smoothstep(width, width * 0.5, inner_dist);
    } else {
        // Outside - draw outline
        return smoothstep(width, width * 0.5, dist);
    }
}

void fragment() {
    vec2 uv = UV;
    
    // Parallax scrolling
    vec2 parallax_uv = uv + scroll_offset * parallax_strength * 0.008;
    
    // Clean white background with subtle paper texture
    float paper_noise = fbm(uv * 20.0 + time * 0.004) * 0.015;
    vec3 bg_color = vec3(0.98, 0.98, 0.97) - paper_noise;
    
    vec3 final_color = bg_color;
    float alpha = 1.0;
    
    // Large ring structure on left (like reference)
    vec2 ring_center = vec2(0.25, 0.35);
    float ring_radius = 0.15;
    float ring = sketch_circle(parallax_uv, ring_center, ring_radius, 0.003);
    float inner_ring = sketch_circle(parallax_uv, ring_center, ring_radius * 0.6, 0.002);
    // Black hole center
    float black_hole = smoothstep(ring_radius * 0.2, ring_radius * 0.15, length(parallax_uv - ring_center));
    final_color = mix(final_color, vec3(0.0), black_hole);
    final_color = mix(final_color, vec3(0.15), (ring + inner_ring) * 0.6);
    
    // Rectangular tunnel structure on right (like reference)
    vec2 tunnel_center = vec2(0.75, 0.4);
    vec2 tunnel_size = vec2(0.25, 0.3);
    float tunnel_rotation = time * 0.01 + 0.2;
    float tunnel = sketch_rect(parallax_uv, tunnel_center, tunnel_size, 0.003, tunnel_rotation);
    // Inner tunnel layers
    for (int i = 0; i < 3; i++) {
        float layer_scale = 0.8 - float(i) * 0.2;
        float layer_tunnel = sketch_rect(parallax_uv, tunnel_center, tunnel_size * layer_scale, 0.002, tunnel_rotation);
        final_color = mix(final_color, vec3(0.12), layer_tunnel * 0.4);
    }
    // Tunnel black hole
    float tunnel_hole = smoothstep(0.05, 0.03, length(parallax_uv - tunnel_center));
    final_color = mix(final_color, vec3(0.0), tunnel_hole * 0.8);
    final_color = mix(final_color, vec3(0.18), tunnel * 0.5);
    
    // Ringed planet upper left (like reference)
    vec2 planet_center = vec2(0.2, 0.2);
    float planet_radius = 0.06;
    float planet = smoothstep(planet_radius, planet_radius * 0.9, length(parallax_uv - planet_center));
    float planet_ring = artistic_orbit(parallax_uv, planet_center, planet_radius * 1.4, 0.0, 6.28, 0.002);
    final_color = mix(final_color, vec3(0.12), planet * 0.5);
    final_color = mix(final_color, vec3(0.15), planet_ring * 0.4);
    
    // Central spaceship area (empty for gameplay, but reference for composition)
    // This area remains clean for the actual player ship
    
    // Scattered asteroids/debris (like reference)
    for (int i = 0; i < 15; i++) {
        float debris_hash = hash(vec2(float(i), 5.0));
        vec2 debris_pos = vec2(
            debris_hash * 0.9 + 0.05,
            hash(vec2(float(i), 6.0)) * 0.8 + 0.1
        );
        // Avoid center area
        float center_dist = length(debris_pos - vec2(0.5, 0.5));
        if (center_dist < 0.25) {
            debris_pos = debris_pos + normalize(debris_pos - vec2(0.5, 0.5)) * 0.15;
        }
        
        debris_pos += vec2(sin(time * 0.02 + float(i) * 1.5), cos(time * 0.018 + float(i) * 1.5)) * 0.008;
        
        float debris_size = 0.01 + debris_hash * 0.02;
        float debris = smoothstep(debris_size, debris_size * 0.5, length(parallax_uv - debris_pos));
        
        // Add geometric detail to debris
        vec2 debris_uv = (parallax_uv - debris_pos) / debris_size;
        float detail = smoothstep(0.3, 0.4, abs(fract(debris_uv.x * 3.0) - 0.5)) + 
                       smoothstep(0.3, 0.4, abs(fract(debris_uv.y * 3.0) - 0.5));
        
        final_color = mix(final_color, vec3(0.18), debris * (0.5 + detail * 0.3));
    }
    
    // Orbital paths and curves (like reference)
    for (int i = 0; i < 5; i++) {
        float orbit_radius = 0.3 + float(i) * 0.08;
        float orbit_rotation = time * 0.008 + float(i) * 0.4;
        vec2 orbit_center = vec2(0.5 + sin(orbit_rotation) * 0.1, 0.5 + cos(orbit_rotation) * 0.1);
        
        float orbit = artistic_orbit(parallax_uv, orbit_center, orbit_radius, 0.0, 6.28, 0.002);
        final_color = mix(final_color, vec3(0.1), orbit * 0.25);
    }
    
    // Small distant stars
    for (int i = 0; i < 20; i++) {
        float star_hash = hash(vec2(float(i), 7.0));
        vec2 star_pos = vec2(hash(vec2(float(i), 8.0)), hash(vec2(float(i), 9.0)));
        star_pos += vec2(sin(time * 0.01 + float(i)), cos(time * 0.012 + float(i))) * 0.005;
        
        float star = smoothstep(0.003, 0.001, length(parallax_uv - star_pos));
        float brightness = 0.1 + star_hash * 0.15;
        final_color = mix(final_color, vec3(0.05), star * brightness);
    }
    
    // Geometric structures and fragments (like reference)
    for (int i = 0; i < 8; i++) {
        float struct_hash = hash(vec2(float(i), 10.0));
        vec2 struct_pos = vec2(
            0.1 + struct_hash * 0.8,
            0.1 + hash(vec2(float(i), 11.0)) * 0.8
        );
        // Keep away from center
        float center_dist = length(struct_pos - vec2(0.5, 0.5));
        if (center_dist < 0.3) {
            struct_pos = struct_pos + normalize(struct_pos - vec2(0.5, 0.5)) * 0.2;
        }
        
        float struct_size = 0.02 + struct_hash * 0.03;
        float struct_rotation = time * 0.015 + float(i) * 0.5;
        float structure = sketch_rect(parallax_uv, struct_pos, vec2(struct_size, struct_size), 0.002, struct_rotation);
        
        final_color = mix(final_color, vec3(0.14), structure * 0.35);
    }
    
    // Faint curved lines and cosmic paths
    for (int i = 0; i < 6; i++) {
        vec2 line_start = vec2(
            hash(vec2(float(i), 12.0)),
            hash(vec2(float(i), 13.0))
        );
        vec2 line_end = vec2(
            hash(vec2(float(i), 14.0)),
            hash(vec2(float(i), 15.0))
        );
        
        // Animate line positions
        line_start += vec2(sin(time * 0.005 + float(i)), cos(time * 0.007 + float(i))) * 0.01;
        line_end += vec2(sin(time * 0.006 + float(i)), cos(time * 0.008 + float(i))) * 0.01;
        
        float cosmic_line = sketch_line(parallax_uv, line_start, line_end, 0.0015);
        final_color = mix(final_color, vec3(0.08), cosmic_line * 0.2);
    }
    
    // Center mask for gameplay area (keep center relatively clean)
    float center_distance = length(uv - vec2(0.5, 0.6)); // Offset down slightly for player position
    float center_mask = smoothstep(0.0, 0.2, center_distance);
    center_mask = pow(center_mask, 2.0);
    final_color = mix(bg_color, final_color, center_mask);
    
    // Subtle vignette
    float vignette = 1.0 - length(uv - 0.5) * 0.7;
    vignette = smoothstep(0.0, 1.0, vignette);
    final_color *= 0.85 + vignette * 0.15;
    
    // Monochrome conversion
    float luminance = dot(final_color, vec3(0.299, 0.587, 0.114));
    vec3 monochrome = vec3(luminance);
    
    // Subtle warmth
    monochrome = mix(monochrome, monochrome * vec3(0.98, 0.98, 1.0), 0.2);
    
    COLOR = vec4(monochrome, alpha);
}