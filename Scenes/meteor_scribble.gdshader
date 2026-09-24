shader_type canvas_item;

uniform float time_speed = 10.0;
uniform float scribble_amount = 0.05;

// Simple random function
float random(vec2 uv) {
    return fract(sin(dot(uv.xy, vec2(12.9898,78.233))) * 43758.5453123);
}

void fragment() {
    // Jitter the UV coordinates based on time to create a "scribbled" rapidly redrawn look
    float time_val = floor(TIME * time_speed);
    vec2 jitter = vec2(random(UV + time_val) - 0.5, random(UV - time_val) - 0.5) * scribble_amount;
    
    vec4 col = texture(TEXTURE, UV + jitter);
    
    // Convert to pure white silhouette with transparent background
    if (col.a > 0.1) {
        COLOR = vec4(1.0, 1.0, 1.0, 1.0);
    } else {
        COLOR = vec4(0.0, 0.0, 0.0, 0.0);
    }
}
