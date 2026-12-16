class_name EmpWave
extends Node2D
## Expanding cyan ring that visualises an EMP Burst. Gameplay effect is applied
## by the caster; this node is only feedback.

const DURATION := 0.35

var radius: float = 72.0
var _t: float = 0.0


func _ready() -> void:
	z_index = 40


func _process(delta: float) -> void:
	_t += delta
	if _t >= DURATION:
		queue_free()
		return
	queue_redraw()


func _draw() -> void:
	var f := _t / DURATION
	var r := radius * (1.0 - pow(1.0 - f, 3.0))
	var a := 1.0 - f
	draw_arc(Vector2.ZERO, r, 0.0, TAU, 48, Color(0.16, 0.96, 1.0, a), 2.0)
	draw_arc(Vector2.ZERO, maxf(r - 3.0, 0.0), 0.0, TAU, 48, Color(0.88, 1.0, 1.0, a * 0.6), 1.0)
	for i in range(10):
		var ang := TAU * float(i) / 10.0 + f * 2.0
		var p := Vector2.from_angle(ang) * r
		draw_line(p, p + Vector2.from_angle(ang + 1.3) * 5.0, Color(0.88, 1.0, 1.0, a), 1.0)
