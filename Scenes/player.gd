extends CharacterBody2D
@export var speed := 500
var can_shoot: bool = true

signal laser(pos)

# Called when the node enters the scene tree for the first time.
func _ready():
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta):
	var direction = Input.get_vector("Left", "Right", "Up", "Down")
	velocity = speed * direction
	move_and_slide()
	
	#shoot input 
	if Input.is_action_just_pressed("shoot") and can_shoot: 
		laser.emit($LaserStartPos.global_position)
		can_shoot = false
		$LaserTimer.start()
		$LaserSound.play()

func play_collision_sound():
	$DamagedSound.play()

func _on_laser_timer_timeout():
	can_shoot = true
