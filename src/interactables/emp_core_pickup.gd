class_name EmpCorePickup
extends Area2D
## Grants the EMP Burst ability the first time it is touched.

@export var persist_id: String = "emp_core"

var _t: float = 0.0


func _ready() -> void:
	collision_layer = 0
	collision_mask = 4
	var s := CollisionShape2D.new()
	var c := CircleShape2D.new()
	c.radius = 10.0
	s.shape = c
	s.position = Vector2(0, -10)
	add_child(s)
	body_entered.connect(_on_body)
	if GameState.has_flag(persist_id):
		queue_free()


func _on_body(body: Node) -> void:
	if not body is Player:
		return
	GameState.set_flag(persist_id)
	GameState.unlock_ability(&"emp_burst")
	EventBus.toast.emit("EMP BURST ACQUIRED - HOLD TECH")
	queue_free()


func _process(delta: float) -> void:
	_t += delta
	queue_redraw()


func _draw() -> void:
	var y := -10.0 + sin(_t * 3.0) * 2.0
	var c := Color("2AF5FF")
	var pts := PackedVector2Array([Vector2(0, y - 7), Vector2(6, y), Vector2(0, y + 7), Vector2(-6, y)])
	draw_colored_polygon(pts, Color(c, 0.35))
	draw_polyline(PackedVector2Array([pts[0], pts[1], pts[2], pts[3], pts[0]]), c, 1.0)
	draw_circle(Vector2(0, y), 2.0, Color.WHITE)
