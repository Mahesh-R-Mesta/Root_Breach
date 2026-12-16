class_name EmpBarrier
extends StaticBody2D
## Blue energy barrier. An EMP Burst within range drops it for 6 seconds.

const SIZE := Vector2(16, 80)
const DOWN_TIME := 6.0
const FLICKER_TIME := 1.0

var _down_left: float = 0.0
var _shape: CollisionShape2D
var _emp: EmpReceiverComponent
var _t: float = 0.0


func _ready() -> void:
	collision_layer = 1
	collision_mask = 0
	_shape = CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = SIZE
	_shape.shape = r
	_shape.position = Vector2(0, -SIZE.y * 0.5)
	add_child(_shape)

	_emp = EmpReceiverComponent.new()
	_emp.position = Vector2(0, -SIZE.y * 0.5)
	add_child(_emp)
	_emp.emp_hit.connect(_on_emp)


func is_down() -> bool:
	return _down_left > 0.0


func _on_emp() -> void:
	_down_left = DOWN_TIME
	_shape.set_deferred("disabled", true)


func _process(delta: float) -> void:
	_t += delta
	if _down_left > 0.0:
		_down_left -= delta
		if _down_left <= 0.0:
			_down_left = 0.0
			_shape.set_deferred("disabled", false)
	queue_redraw()


func _draw() -> void:
	var dark := Color("141923")
	draw_rect(Rect2(-8, -SIZE.y - 3, 16, 3), dark)
	draw_rect(Rect2(-8, 0, 16, 2), dark)
	draw_rect(Rect2(-6, -SIZE.y - 3, 12, 1), Color("38BDF8"))
	if _down_left > FLICKER_TIME or (_down_left > 0.0 and int(_t * 14.0) % 2 == 0):
		# barrier down: dim emitter dots only
		draw_circle(Vector2(0, -SIZE.y), 1.5, Color("0E3A4D"))
		draw_circle(Vector2(0, 0), 1.5, Color("0E3A4D"))
		return
	var base := Color(0.22, 0.74, 0.97, 0.28)
	draw_rect(Rect2(-5, -SIZE.y, 10, SIZE.y), base)
	for i in range(8):
		var y := -SIZE.y + fposmod(float(i) * 10.0 + _t * 24.0, SIZE.y)
		draw_line(Vector2(-5, y), Vector2(5, y), Color(0.5, 0.9, 1.0, 0.7), 1.0)
	draw_line(Vector2(-5, -SIZE.y), Vector2(-5, 0), Color("38BDF8"), 1.0)
	draw_line(Vector2(5, -SIZE.y), Vector2(5, 0), Color("38BDF8"), 1.0)
