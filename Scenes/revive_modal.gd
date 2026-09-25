extends CanvasLayer

signal revive_confirmed
signal revive_accepted
signal revive_declined

@onready var panel = $RootControl/CenterContainer/ModalPanel
@onready var timer_bar = $RootControl/CenterContainer/ModalPanel/VBox/TimerBar
@onready var timer_label = $RootControl/CenterContainer/ModalPanel/VBox/TimerRow/TimerLabel
@onready var cost_label = $RootControl/CenterContainer/ModalPanel/VBox/CostLabel
@onready var key_inventory_label = $RootControl/CenterContainer/ModalPanel/VBox/InventoryChip/KeyInventoryLabel
@onready var revive_btn = $RootControl/CenterContainer/ModalPanel/VBox/ReviveBtn
@onready var decline_btn = $RootControl/CenterContainer/ModalPanel/VBox/DeclineBtn
@onready var heartbeat_sound = $HeartbeatSound
@onready var vignette = $RootControl/Vignette

var time_left: float = 5.0
const MAX_TIME: float = 5.0
var is_active: bool = false
var heartbeat_timer: float = 0.0
var required_keys: int = 1

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	$RootControl.hide()
	revive_btn.pressed.connect(_on_revive_pressed)
	decline_btn.pressed.connect(_on_decline_pressed)

func show_revive_prompt():
	if is_active:
		return
	is_active = true
	time_left = MAX_TIME
	heartbeat_timer = 0.0
	required_keys = Global.get_next_revive_cost()
	
	# Update text and state
	var has_enough_keys = Global.keys >= required_keys
	cost_label.text = "REVIVAL WARP COST: %d QUANTUM %s" % [
		required_keys, 
		"KEY" if required_keys == 1 else "KEYS"
	]
	key_inventory_label.text = "QUANTUM KEYS IN INVENTORY: %d" % Global.keys
	
	if has_enough_keys:
		revive_btn.disabled = false
		revive_btn.text = "REVIVE SHIP [ PRESS SPACE ]"
		revive_btn.modulate = Color.WHITE
	else:
		revive_btn.disabled = true
		revive_btn.text = "INSUFFICIENT QUANTUM KEYS"
		revive_btn.modulate = Color(0.8, 0.4, 0.4, 0.7)
		
	# Slow motion bullet-time for high-stakes tension
	Engine.time_scale = 0.15
	
	$RootControl.show()
	$RootControl.modulate.a = 0.0
	panel.scale = Vector2(0.88, 0.88)
	
	var tween = create_tween().set_parallel(true).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property($RootControl, "modulate:a", 1.0, 0.2)
	tween.tween_property(panel, "scale", Vector2.ONE, 0.25)
	
	_play_heartbeat()

func _process(delta: float):
	if not is_active:
		return
		
	# Use unscaled real delta for reliable real-world countdown
	# Since Engine.time_scale is 0.15, we calculate real elapsed time
	var real_delta = delta / maxf(Engine.time_scale, 0.01)
	time_left -= real_delta
	
	timer_bar.value = clampf(time_left / MAX_TIME, 0.0, 1.0)
	timer_label.text = "%.1fs" % maxf(time_left, 0.0)
	
	# Periodic heartbeat audio beat
	heartbeat_timer += real_delta
	var beat_interval = lerpf(0.5, 0.9, clampf(time_left / MAX_TIME, 0.0, 1.0))
	if heartbeat_timer >= beat_interval:
		heartbeat_timer = 0.0
		_play_heartbeat()
		
	# Vignette red pulse
	var pulse = 0.4 + sin(Time.get_ticks_msec() * 0.008) * 0.25
	vignette.modulate = Color(1.0, 0.1, 0.2, pulse)
	
	if time_left <= 0.0:
		_on_decline_pressed()

func _play_heartbeat():
	if heartbeat_sound:
		heartbeat_sound.pitch_scale = randf_range(0.68, 0.74)
		heartbeat_sound.play()

func _unhandled_input(event: InputEvent):
	if not is_active:
		return
	if event.is_action_pressed("shoot") or event.is_action_pressed("ui_accept"):
		if not revive_btn.disabled:
			get_viewport().set_input_as_handled()
			_on_revive_pressed()
	elif event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_on_decline_pressed()

func _on_revive_pressed():
	if not is_active or revive_btn.disabled:
		return
	is_active = false
	Engine.time_scale = 1.0
	
	# Deduct keys and track revive count
	Global.spend_keys(required_keys)
	Global.run_revives_used += 1
	
	_close_and_emit(true)

func _on_decline_pressed():
	if not is_active:
		return
	is_active = false
	Engine.time_scale = 1.0
	_close_and_emit(false)

func _close_and_emit(revived: bool):
	var tween = create_tween().set_parallel(true)
	tween.tween_property($RootControl, "modulate:a", 0.0, 0.15)
	tween.tween_property(panel, "scale", Vector2(0.9, 0.9), 0.15)
	await tween.finished
	$RootControl.hide()
	
	if revived:
		revive_confirmed.emit()
		revive_accepted.emit()
	else:
		revive_declined.emit()
