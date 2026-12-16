class_name RoomExit
extends Area2D
## Moves the player to another room. An empty target marks the end of the
## current prototype content.

var target_room: String = ""
var target_spawn: StringName = &"left"
var size: Vector2 = Vector2(16, 64)

var _fired: bool = false


func _ready() -> void:
	collision_layer = 0
	collision_mask = 4
	var s := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = size
	s.shape = r
	add_child(s)
	body_entered.connect(_on_body)


func _on_body(body: Node) -> void:
	if not body is Player or _fired:
		return
	if target_room == "":
		_fired = true
		EventBus.toast.emit("PROTOTYPE END - MORE REGIONS COMING")
		return
	SceneManager.change_room(target_room, target_spawn)
