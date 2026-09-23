shader_type canvas_item;

uniform vec4 ray_color : source_color = vec4(0.2, 0.75, 1.0, 0.12);
uniform float ray_speed : hint_range(0.1, 5.0) = 0.45;
uniform float ray_density : hint_range(1.0, 30.0) = 8.0;
uniform float ray_angle_rad = -0.55; // Diagonal stream from top-right

float random(vec2 uv) {
    return fract(sin(dot(uv, vec2(12.9898, 78.233))) * 43758.5453123);
}

void fragment() {
    vec2 uv = UV;
    
    // Rotate UV coordinates along the ray angle
    float cos_a = cos(ray_angle_rad);
    float sin_a = sin(ray_angle_rad);
    vec2 rot_uv = vec2(
        uv.x * cos_a - uv.y * sin_a,
        uv.x * sin_a + uv.y * cos_a
    );
    
    // Multi-frequency sine waves creating soft volumetric shafts
    float rays1 = sin(rot_uv.x * ray_density + TIME * ray_speed) * 0.5 + 0.5;
    float rays2 = sin(rot_uv.x * (ray_density * 1.7) - TIME * ray_speed * 0.7) * 0.5 + 0.5;
    float ray_intensity = pow(rays1 * rays2, 1.8);
    
    // Vertical soft fade (stronger in upper-center, soft dissipation downward)
    float fade = smoothstep(1.1, 0.1, uv.y) * smoothstep(0.0, 0.3, uv.x);
    
    vec3 col = ray_color.rgb;
    float alpha = ray_intensity * ray_color.a * fade;
    
    COLOR = vec4(col, alpha);
}
