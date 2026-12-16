class_name FeelCamera
extends Camera2D
## Trauma-based screen shake (smooth summed sines, real-time decay so hit-stop
## never freezes shake off-center) plus frame-rate independent horizontal look-ahead.

@export var decay: float = 1.6
@export var max_offset: Vector2 = Vector2(9.0, 6.0)
@export var strength: float = 1.0
@export var look_ahead_px: float = 20.0
@export var look_ahead_speed: float = 6.0

var trauma: float = 0.0
var _t: float = 0.0
var _facing: int = 1
var _look_x: float = 0.0


func _ready() -> void:
	EventBus.feedback_requested.connect(_on_feedback_requested)


func set_facing(dir: int) -> void:
	if dir != 0:
		_facing = 1 if dir > 0 else -1


func add_trauma(amount: float) -> void:
	trauma = clampf(trauma + amount, 0.0, 1.0)


func _on_feedback_requested(tier: StringName, _world_pos: Vector2) -> void:
	match tier:
		&"small":
			add_trauma(0.16)
		&"medium":
			add_trauma(0.38)
		&"large":
			add_trauma(0.78)


func _process(delta: float) -> void:
	var real_dt := delta / maxf(Engine.time_scale, 0.0001)
	var target_x := float(_facing) * look_ahead_px
	_look_x = lerpf(_look_x, target_x, 1.0 - exp(-look_ahead_speed * delta))

	var shake_vec := Vector2.ZERO
	if trauma > 0.0:
		trauma = maxf(trauma - decay * real_dt, 0.0)
		var eff_strength := strength * SettingsManager.screen_shake_strength
		var shake := trauma * trauma * eff_strength
		_t += real_dt * 32.0
		shake_vec = Vector2(
			max_offset.x * shake * sin(_t * 1.7),
			max_offset.y * shake * sin(_t * 2.3)
		).round()

	offset = Vector2(roundf(_look_x), 0.0) + shake_vec
