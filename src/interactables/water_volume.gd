class_name WaterVolume
extends Area2D
## Flooded sector volume on layer 10 (512). Switches Player into Hydro-Thruster
## 360° swim mode if unlocked, or applies heavy drag if not.

@export var size: Vector2 = Vector2(128, 64)

var _t: float = 0.0


func _ready() -> void:
	collision_layer = 512   # water_volume (layer 10)
	collision_mask = 4      # player (layer 3)
	z_index = 15
	var s := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = size
	s.shape = r
	s.position = Vector2(size.x * 0.5, size.y * 0.5)
	add_child(s)
	body_entered.connect(_on_enter)
	body_exited.connect(_on_exit)


func _on_enter(body: Node) -> void:
	if body is Player:
		(body as Player).set_in_water(true)


func _on_exit(body: Node) -> void:
	if body is Player:
		(body as Player).set_in_water(false)


func _process(delta: float) -> void:
	_t += delta
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.05, 0.25, 0.34, 0.42))
	# Animated water surface shimmer
	for x in range(0, int(size.x), 8):
		var wy := sin(_t * 3.0 + float(x) * 0.15) * 1.0
		draw_line(Vector2(x, wy), Vector2(minf(x + 8, size.x), wy), Color("22D3EE"), 1.0)
