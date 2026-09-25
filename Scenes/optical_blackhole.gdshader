shader_type canvas_item;

uniform float time_speed = 3.0;
uniform float arms = 16.0;
uniform float wave_amp = 0.15;
uniform float ring_freq = 70.0;
uniform float rotation_speed = 0.3;

void fragment() {
    vec2 uv = UV - 0.5;
    float r = length(uv);
    float a = atan(uv.y, uv.x);
    
    a += TIME * rotation_speed;
    
    float wave = sin(a * arms) * wave_amp * r;
    
    float v = sin((r + wave) * ring_freq - TIME * time_speed);
    
    v = (v + 1.0) / 2.0;
    float quantized = floor(v * 3.99) / 3.0;
    
    float mask = smoothstep(0.5, 0.45, r);
    
    COLOR = vec4(vec3(quantized), mask);
}
