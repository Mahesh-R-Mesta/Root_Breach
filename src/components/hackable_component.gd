class_name HackableComponent
extends Node2D
## One interface for everything Splicer-04 can breach: doors, turrets,
## terminals. The player never checks what kind of object it is hacking.

signal hacked(hacker: Node)

const COLOR := Color("2AF5FF")

## 1 = basic doors/turrets/terminals, 2 = needs Network Override.
@export var hack_level: int = 1
## Seconds the tether must hold.
@export var breach_time: float = 0.8
@export var enabled: bool = true
@export var marker_size: Vector2 = Vector2(22, 22)

var highlighted: bool = false:
	set(v):
		if v != highlighted:
			highlighted = v
			queue_redraw()


func _ready() -> void:
	add_to_group(&"hackable")
	z_index = 50


func can_be_hacked(splicer_level: int) -> bool:
	return enabled and splicer_level >= hack_level


func complete(hacker: Node) -> void:
	highlighted = false
	hacked.emit(hacker)


func _draw() -> void:
	if not (highlighted and enabled):
		return
	var h := marker_size * 0.5
	var l := 5.0
	for sx in [-1.0, 1.0]:
		for sy in [-1.0, 1.0]:
			var c := Vector2(h.x * sx, h.y * sy)
			draw_line(c, c + Vector2(-l * sx, 0), COLOR, 1.0)
			draw_line(c, c + Vector2(0, -l * sy), COLOR, 1.0)
