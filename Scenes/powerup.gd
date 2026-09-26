extends Area2D

enum Type { SHIELD, HEALTH, BOMB, RAPID, SPREAD, DECOY }
@export var current_type: Type = Type.SHIELD 

var speed: float = 80.0
var float_time: float = 0.0
@onready var sprite = $Sprite2D

func _ready():
	float_time = randf() * TAU
	if Global.current_sector_id == "ghost" and sprite:
		var tex_path = "res://Graphics/PNG/Powerups/shield_icon.png"
		match current_type:
			Type.SHIELD: tex_path = "res://Graphics/PNG/Powerups/shield_icon.png"
			Type.HEALTH: tex_path = "res://Graphics/PNG/Powerups/repair_icon.png"
			Type.BOMB: tex_path = "res://Graphics/PNG/Powerups/bomb_icon.png"
			Type.RAPID: tex_path = "res://Graphics/PNG/Powerups/rapid_icon.png"
			Type.SPREAD: tex_path = "res://Graphics/PNG/Powerups/spread_icon.png"
		sprite.texture = load(tex_path)
		var mat = ShaderMaterial.new()
		mat.shader = Shader.new()
		mat.shader.code = "shader_type canvas_item; void fragment() { vec4 c = texture(TEXTURE, UV); float g = dot(c.rgb, vec3(0.299, 0.587, 0.114)); COLOR = vec4(vec3(g), c.a); }"
		sprite.material = mat
		
		var cl = CanvasLayer.new()
		cl.layer = 5
		cl.name = "CanvasLayer"
		add_child(cl)
		
		# Move the sprite to CanvasLayer so it ignores the Phantom shader
		var sprite_parent = sprite.get_parent()
		sprite_parent.remove_child(sprite)
		cl.add_child(sprite)
		
		# Create a glowing aura for custom phantom map look
		var aura = sprite.duplicate()
		aura.name = "AuraSprite"
		aura.modulate = Color(2.0, 2.0, 2.0, 0.5)
		aura.scale *= 1.3
		aura.z_index = -1
		cl.add_child(aura)

func _process(delta):
	position.y += speed * delta
	float_time += delta * 4.0
	var scale_val = Vector2(0.24, 0.24) * (1.0 + sin(float_time) * 0.06)
	
	if Global.current_sector_id == "ghost" and has_node("CanvasLayer/Sprite2D"):
		var cl_sprite = $CanvasLayer/Sprite2D
		cl_sprite.scale = scale_val
		cl_sprite.global_position = global_position
		if has_node("CanvasLayer/AuraSprite"):
			var aura = $CanvasLayer/AuraSprite
			aura.scale = scale_val * 1.3
			aura.global_position = global_position
	else:
		if sprite:
			sprite.scale = scale_val
			
	if position.y > 800:
		queue_free()


func _on_body_entered(body):
	if body.name == "Player" or body.name == "GhostShip" or body.has_method("collect_powerup"):
		if body.has_method("collect_powerup"):
			body.collect_powerup(current_type)
		queue_free()
