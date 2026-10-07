extends Node2D

var _sprite: Sprite2D
static var shared_mat: ShaderMaterial = null

func _ready():
    var cl = CanvasLayer.new()
    cl.layer = 10
    add_child(cl)
    
    _sprite = Sprite2D.new()
    _sprite.texture = load("res://Graphics/PNG/pow_transparent.png")
    _sprite.scale = Vector2(0.02, 0.02)
    
    # Apply grayscale/inverted contrast shader for ghost map theme
    if not shared_mat:
        shared_mat = ShaderMaterial.new()
        var sh = Shader.new()
        sh.code = "shader_type canvas_item;\nvoid fragment() {\n\tvec4 c = texture(TEXTURE, UV);\n\tfloat g = dot(c.rgb, vec3(0.299, 0.587, 0.114));\n\tCOLOR = vec4(vec3(g) * 1.8, c.a);\n}"
        shared_mat.shader = sh
    _sprite.material = shared_mat
    
    cl.add_child(_sprite)
    
    var tween = create_tween()
    # Pop effect
    tween.tween_property(_sprite, "scale", Vector2(0.15, 0.15), 0.2).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
    tween.tween_interval(0.1)
    tween.tween_property(_sprite, "scale", Vector2(0.18, 0.18), 0.2).set_trans(Tween.TRANS_SINE)
    tween.parallel().tween_property(_sprite, "modulate:a", 0.0, 0.2)
    tween.tween_callback(queue_free)
    
    _sprite.rotation = randf_range(-0.4, 0.4)

    var audio = AudioStreamPlayer.new()
    audio.stream = load("res://Audio/sfx_zap.ogg")
    audio.volume_db = -4.0
    audio.pitch_scale = randf_range(0.9, 1.2)
    add_child(audio)
    audio.play()

func _process(delta):
    if is_instance_valid(_sprite):
        _sprite.global_position = get_global_transform_with_canvas().origin
