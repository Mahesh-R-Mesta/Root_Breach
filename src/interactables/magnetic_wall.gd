class_name MagneticWall
extends StaticBody2D
## Magnetized metallic wall segment on world_solid (1) + magnetic_wall (256).
## Kael latches onto this surface when Magnetic Grip is unlocked.

@export var size: Vector2 = Vector2(16, 96)


func _ready() -> void:
	collision_layer = 1 | 256   # world_solid + magnetic_wall
	collision_mask = 0
	var s := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = size
	s.shape = r
	s.position = Vector2(0, -size.y * 0.5)
	add_child(s)


func _draw() -> void:
	var rect := Rect2(-size.x * 0.5, -size.y, size.x, size.y)
	draw_rect(rect, Color("222A38"))
	draw_rect(rect, Color("64748B"), false, 1.0)
	# Magnetic chevron strips along both vertical edges
	for y in range(6, int(size.y) - 4, 12):
		draw_line(Vector2(-size.x * 0.5 + 1, -y), Vector2(-size.x * 0.5 + 4, -y), Color("2AF5FF"), 1.0)
		draw_line(Vector2(size.x * 0.5 - 4, -y), Vector2(size.x * 0.5 - 1, -y), Color("2AF5FF"), 1.0)
