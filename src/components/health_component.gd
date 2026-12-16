class_name HealthComponent
extends Node
## Hit points with optional post-damage invulnerability.

signal changed(current: int, maximum: int)
signal damaged(amount: int)
signal died

@export var max_health: int = 10
## Seconds of invulnerability granted after taking damage (0 = none).
@export var invuln_time: float = 0.0

var current: int = 0
var _invuln: float = 0.0


func _ready() -> void:
	current = max_health


func _process(delta: float) -> void:
	if _invuln > 0.0:
		_invuln -= delta


func is_invulnerable() -> bool:
	return _invuln > 0.0


func is_dead() -> bool:
	return current <= 0


## Returns true if the damage was applied.
func damage(amount: int) -> bool:
	if current <= 0 or _invuln > 0.0 or amount <= 0:
		return false
	current = maxi(0, current - amount)
	_invuln = invuln_time
	damaged.emit(amount)
	changed.emit(current, max_health)
	if current == 0:
		died.emit()
	return true


func heal(amount: int) -> void:
	if current <= 0:
		return
	current = mini(max_health, current + amount)
	changed.emit(current, max_health)


func reset(full: bool = true) -> void:
	current = max_health if full else current
	_invuln = 0.0
	changed.emit(current, max_health)
