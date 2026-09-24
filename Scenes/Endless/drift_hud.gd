extends Control

@onready var container: PanelContainer = $DriftContainer
@onready var multiplier_label: Label = $DriftContainer/VBox/MultiplierLabel
@onready var status_label: Label = $DriftContainer/VBox/StatusLabel
@onready var streak_bar: ProgressBar = $DriftContainer/VBox/StreakBar
@onready var brake_prompt: Label = $BrakePrompt
@onready var near_miss_label: Label = $NearMissLabel

var target_alpha: float = 0.0
var current_mult: float = 1.0
var near_miss_timer: float = 0.0

func _ready():
	modulate.a = 0.0
	if near_miss_label:
		near_miss_label.modulate.a = 0.0
	if brake_prompt:
		brake_prompt.modulate.a = 0.75

func update_drift_status(is_drifting: bool, multiplier: float, streak_progress: float, speed_val: float):
	if is_drifting:
		target_alpha = 1.0
		current_mult = multiplier
		if multiplier_label:
			multiplier_label.text = "DRIFT x%.1f" % multiplier
			if multiplier >= 4.0:
				multiplier_label.modulate = Color(1.0, 0.25, 0.9, 1.0) # Hot cyber magenta
			elif multiplier >= 2.5:
				multiplier_label.modulate = Color(1.0, 0.85, 0.2, 1.0) # Golden yellow
			else:
				multiplier_label.modulate = Color(0.3, 0.95, 1.0, 1.0) # Cyan electric
		if streak_bar:
			streak_bar.value = clampf(streak_progress * 100.0, 0.0, 100.0)
	else:
		target_alpha = 0.0
		if streak_bar:
			streak_bar.value = lerpf(streak_bar.value, 0.0, 0.2)
			
	# Brake prompt visibility based on high speed
	if brake_prompt:
		var show_brake = (speed_val > 220.0)
		brake_prompt.modulate.a = lerpf(brake_prompt.modulate.a, 0.85 if show_brake else 0.35, 0.1)

func show_near_miss(bonus_points: int):
	if not near_miss_label:
		return
	near_miss_label.text = "CLOSE SHAVE! +%d" % bonus_points
	near_miss_label.modulate = Color(0.2, 1.0, 0.7, 1.0)
	near_miss_timer = 1.2
	
	# Small punch scale animation
	near_miss_label.scale = Vector2(1.3, 1.3)
	var tw = create_tween()
	tw.tween_property(near_miss_label, "scale", Vector2(1.0, 1.0), 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _process(delta: float):
	modulate.a = lerpf(modulate.a, target_alpha, delta * 8.0)
	
	if near_miss_timer > 0.0:
		near_miss_timer -= delta
		if near_miss_label:
			near_miss_label.modulate.a = clampf(near_miss_timer / 0.3, 0.0, 1.0)
	elif near_miss_label and near_miss_label.modulate.a > 0.0:
		near_miss_label.modulate.a = 0.0
