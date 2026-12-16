class_name LoreTerminal
extends Node2D
## Hackable Lv.1 terminal displaying concise encrypted world lore logs.

@export var log_id: String = ""
@export var log_text: String = "LOG // SIGNAL FRAGMENT"

var _read: bool = false
var _hackable: HackableComponent


func _ready() -> void:
	_hackable = HackableComponent.new()
	_hackable.position = Vector2(0, -14)
	_hackable.hack_level = 1
	_hackable.breach_time = 0.45
	add_child(_hackable)
	_hackable.hacked.connect(_on_hacked)
	if log_id != "" and GameState.has_flag("lore_" + log_id):
		_read = true


func _on_hacked(_hacker: Node) -> void:
	_read = true
	if log_id != "":
		GameState.set_flag("lore_" + log_id)
	EventBus.toast.emit(log_text)
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(-5, -20, 10, 20), Color("141923"))
	draw_rect(Rect2(-4, -18, 8, 7), Color("2AF5FF") if not _read else Color("3B475C"))
	draw_rect(Rect2(-3, -9, 6, 2), Color("FFB347"))
