shader_type canvas_item;

uniform vec3 light_direction = vec3(0.55, -0.65, 0.75);
uniform vec4 light_color : source_color = vec4(1.15, 1.05, 0.95, 1.0);
uniform vec4 ambient_shadow_color : source_color = vec4(0.08, 0.06, 0.18, 1.0);
uniform vec4 rim_glow_color : source_color = vec4(0.25, 0.85, 1.0, 1.0);
uniform float specular_power : hint_range(4.0, 64.0) = 18.0;
uniform float depth_haze : hint_range(0.0, 1.0) = 0.0;
uniform vec4 haze_color : source_color = vec4(0.12, 0.35, 0.65, 1.0);

void fragment() {
    vec4 tex_color = texture(TEXTURE, UV);
    if (tex_color.a < 0.02) {
        discard;
    }
    
    // Estimate a pseudo-3D spherical normal from UV coordinates centered on the asteroid
    vec2 centered_uv = (UV - vec2(0.5)) * 2.0;
    float dist_sq = dot(centered_uv, centered_uv);
    
    // Virtual sphere dome height Z
    float z = sqrt(max(0.0, 1.0 - dist_sq));
    vec3 normal = normalize(vec3(centered_uv, z * 0.85));
    
    // Subtle surface bump distortion from texture luminance
    float lum = dot(tex_color.rgb, vec3(0.299, 0.587, 0.114));
    normal = normalize(normal + vec3((UV.x - 0.5) * lum * 0.3, (UV.y - 0.5) * lum * 0.3, 0.0));
    
    vec3 l_dir = normalize(light_direction);
    
    // Diffuse directional shading
    float diff = max(dot(normal, l_dir), 0.0);
    
    // Specular highlight (Blinn-Phong style)
    vec3 view_dir = vec3(0.0, 0.0, 1.0);
    vec3 half_vector = normalize(l_dir + view_dir);
    float spec = pow(max(dot(normal, half_vector), 0.0), specular_power) * 0.35;
    
    // Rim Fresnel glow (simulating backlighting from Cygnus nebular radiance)
    float rim = pow(1.0 - max(dot(normal, view_dir), 0.0), 2.2) * 0.45;
    
    // Combine lighting
    vec3 lit_color = tex_color.rgb * (ambient_shadow_color.rgb + light_color.rgb * diff);
    lit_color += light_color.rgb * spec;
    lit_color += rim_glow_color.rgb * rim;
    
    // Apply depth haze if emerging from deep space
    if (depth_haze > 0.01) {
        lit_color = mix(lit_color, haze_color.rgb, depth_haze * 0.7);
    }
    
    COLOR = vec4(lit_color, tex_color.a);
}
