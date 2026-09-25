shader_type canvas_item;

uniform float tear_amount : hint_range(0.0, 1.0) = 0.4;
uniform float tear_scale = 15.0;

// Simple random function
float random(vec2 uv) {
    return fract(sin(dot(uv.xy, vec2(12.9898,78.233))) * 43758.5453123);
}

// Simple noise function
float noise(vec2 uv) {
    vec2 i = floor(uv);
    vec2 f = fract(uv);
    
    float a = random(i);
    float b = random(i + vec2(1.0, 0.0));
    float c = random(i + vec2(0.0, 1.0));
    float d = random(i + vec2(1.0, 1.0));
    
    vec2 u = f * f * (3.0 - 2.0 * f);
    return mix(a, b, u.x) + (c - a) * u.y * (1.0 - u.x) + (d - b) * u.x * u.y;
}

void fragment() {
    vec4 tex_color = texture(TEXTURE, UV);
    if (tex_color.a > 0.0) {
        // Calculate distance from center to make edges more torn
        vec2 center = vec2(0.5, 0.5);
        float dist = distance(UV, center);
        
        // Use noise to create rough tearing on the edges
        float n = noise(UV * tear_scale);
        
        // If the noise value + distance is too high, discard the pixel
        if ((dist * 1.5 + n * tear_amount) > 0.8) {
            discard;
        }
        
        COLOR = tex_color;
    } else {
        COLOR = tex_color;
    }
}
