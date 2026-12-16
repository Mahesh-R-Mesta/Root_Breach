class_name ElectronicDoor
extends StaticBody2D
## Security door. Open it by hacking (Lv.1). Stays open once opened.

const SIZE := Vector2(16, 80)

@export var persist_id: String = ""
@export var hack_level: int = 1

var _open: bool = false
var _openness: float = 0.0
var _hackable: HackableComponent
var _shape: CollisionShape2D


func _ready() -> void:
	collision_layer = 1
	collision_mask = 0
	_shape = CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = SIZE
	_shape.shape = r
	_shape.position = Vector2(0, -SIZE.y * 0.5)
	add_child(_shape)

	_hackable = HackableComponent.new()
	_hackable.position = Vector2(0, -30)
	_hackable.hack_level = hack_level
	_hackable.breach_time = 0.8 if hack_level == 1 else 1.1
	add_child(_hackable)
	_hackable.hacked.connect(_on_hacked)

	if persist_id != "" and GameState.has_flag(persist_id):
		_set_open(true)
		_openness = 1.0


func _on_hacked(_hacker: Node) -> void:
	if persist_id != "":
		GameState.set_flag(persist_id)
	_set_open(true)
	var tw := create_tween()
	tw.tween_property(self, "_openness", 1.0, 0.45)
	EventBus.toast.emit("DOOR UNLOCKED")


func _set_open(value: bool) -> void:
	_open = value
	_shape.set_deferred("disabled", value)
	_hackable.enabled = not value
	_hackable.highlighted = false


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	var dark := Color("141923")
	var steel := Color("3B475C")
	# frame
	draw_rect(Rect2(-9, -SIZE.y - 2, 3, SIZE.y + 2), dark)
	draw_rect(Rect2(6, -SIZE.y - 2, 3, SIZE.y + 2), dark)
	# sliding panel retracts upward
	var h := SIZE.y * (1.0 - _openness)
	if h > 0.5:
		draw_rect(Rect2(-6, -SIZE.y, 12, h), steel)
		draw_rect(Rect2(-6, -SIZE.y, 12, h), dark, false, 1.0)
		var led := Color("2AF5FF") if _open else Color("FFB347")
		draw_rect(Rect2(-2, -SIZE.y + h * 0.5 - 3, 4, 6), led)
	elif _open:
		draw_rect(Rect2(-6, -SIZE.y, 12, 2), Color("2AF5FF"))
