extends Node

signal phantom_mode_changed(is_active: bool)

var is_phantom_active: bool = false
var canvas_layer: CanvasLayer = null
var overlay_rect: ColorRect = null
var phantom_shader: Shader = null
var current_intensity: float = 0.0

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	# Create the shader dynamically
	phantom_shader = Shader.new()
	phantom_shader.code = """
shader_type canvas_item;
uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_nearest;
uniform float intensity : hint_range(0.0, 1.0) = 0.0;
uniform float fade_to_black : hint_range(0.0, 1.0) = 0.0;
uniform bool invert_colors = false;
uniform bool apply_saturation_mask = true;

void fragment() {
	vec4 col = texture(screen_texture, SCREEN_UV);
	
	// Sobel Edge Detection
	vec2 e = vec2(1.0 / 1280.0, 1.0 / 720.0);
	float v00 = dot(texture(screen_texture, SCREEN_UV + vec2(-e.x, -e.y)).rgb, vec3(0.333));
	float v02 = dot(texture(screen_texture, SCREEN_UV + vec2(e.x, -e.y)).rgb, vec3(0.333));
	float v20 = dot(texture(screen_texture, SCREEN_UV + vec2(-e.x, e.y)).rgb, vec3(0.333));
	float v22 = dot(texture(screen_texture, SCREEN_UV + vec2(e.x, e.y)).rgb, vec3(0.333));
	
	float v01 = dot(texture(screen_texture, SCREEN_UV + vec2(0.0, -e.y)).rgb, vec3(0.333));
	float v21 = dot(texture(screen_texture, SCREEN_UV + vec2(0.0, e.y)).rgb, vec3(0.333));
	float v10 = dot(texture(screen_texture, SCREEN_UV + vec2(-e.x, 0.0)).rgb, vec3(0.333));
	float v12 = dot(texture(screen_texture, SCREEN_UV + vec2(e.x, 0.0)).rgb, vec3(0.333));
	
	float gx = -v00 + v02 - 2.0*v10 + 2.0*v12 - v20 + v22;
	float gy = -v00 - 2.0*v01 - v02 + v20 + 2.0*v21 + v22;
	float edge = sqrt(gx*gx + gy*gy);
	
	// Thresholds for sketchy manga look
	vec3 sketch_col = vec3(1.0); // Clean paper white
	float lum = dot(col.rgb, vec3(0.299, 0.587, 0.114));
	
	if (edge > 0.14 || lum < 0.20) {
		sketch_col = vec3(0.35); // Lighter ink lines
	} else if (lum < 0.65) {
		sketch_col = vec3(0.92); // Lighter manga screentone mid-tones
	} else {
		sketch_col = vec3(1.0); // Clean paper white
	}
	
	if (invert_colors) {
		sketch_col = 1.0 - sketch_col;
	}
	
	// Calculate saturation to isolate gameplay elements (which have color) from the background (which is grayscale)
	float max_c = max(max(col.r, col.g), col.b);
	float min_c = min(min(col.r, col.g), col.b);
	float sat = max_c - min_c;
	
	vec3 final_col;
	if (!apply_saturation_mask || sat > 0.035) {
		final_col = mix(col.rgb, sketch_col, intensity);
	} else {
		final_col = col.rgb;
		if (invert_colors) {
			final_col = 1.0 - final_col;
		}
	}
	
	// Blackhole fade out transition
	final_col = mix(final_col, vec3(0.0), fade_to_black);
	
	COLOR = vec4(final_col, 1.0);
}
"""
	
	# Setup full screen overlay
	canvas_layer = CanvasLayer.new()
	canvas_layer.layer = 4 # Put it below the UI (which is on layer 5)
	add_child(canvas_layer)
	
	overlay_rect = ColorRect.new()
	overlay_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	
	var mat = ShaderMaterial.new()
	mat.shader = phantom_shader
	overlay_rect.material = mat
	canvas_layer.add_child(overlay_rect)
	
	# Hide initially
	overlay_rect.visible = false
	
	# Connect to sector changes
	Global.connect("sector_changed", _on_global_sector_changed)

func _on_global_sector_changed(sector_id: String, _data: Dictionary):
	if sector_id == "ghost":
		if not is_phantom_active:
			transition_blackhole(true, 2.0)
	else:
		if is_phantom_active:
			transition_blackhole(false, 2.0)

func activate_phantom_mode():
	if is_phantom_active: return
	is_phantom_active = true
	overlay_rect.visible = true
	phantom_mode_changed.emit(true)
	
	var tween = create_tween()
	tween.tween_property(overlay_rect.material, "shader_parameter/intensity", 1.0, 1.5).from(0.0)

func deactivate_phantom_mode(instant: bool = false):
	if not is_phantom_active: return
	is_phantom_active = false
	phantom_mode_changed.emit(false)
	
	if instant:
		overlay_rect.material.set_shader_parameter("intensity", 0.0)
		overlay_rect.material.set_shader_parameter("fade_to_black", 0.0)
		overlay_rect.visible = false
	else:
		var tween = create_tween()
		tween.tween_property(overlay_rect.material, "shader_parameter/intensity", 0.0, 1.5)
		tween.tween_callback(func(): overlay_rect.visible = false)

func transition_blackhole(is_entering: bool, duration: float = 0.8):
	overlay_rect.visible = true
	var tween = create_tween()
	if is_entering:
		# Fade from black into phantom mode
		overlay_rect.material.set_shader_parameter("fade_to_black", 1.0)
		overlay_rect.material.set_shader_parameter("intensity", 1.0)
		tween.tween_property(overlay_rect.material, "shader_parameter/fade_to_black", 0.0, duration)
		is_phantom_active = true
		phantom_mode_changed.emit(true)
	else:
		# Sink into blackhole (fade to black)
		tween.tween_property(overlay_rect.material, "shader_parameter/fade_to_black", 1.0, duration)
		tween.tween_callback(func(): deactivate_phantom_mode())

# Helper to get inverted material for enemy spacecraft
func get_inverted_material() -> ShaderMaterial:
	var mat = ShaderMaterial.new()
	mat.shader = phantom_shader
	mat.set_shader_parameter("intensity", 1.0)
	mat.set_shader_parameter("invert_colors", true)
	mat.set_shader_parameter("apply_saturation_mask", false)
	return mat
