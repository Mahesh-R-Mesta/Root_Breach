class_name AbilityPickup
extends Area2D
## Generalized pickup for any of the 6 Metroidvania abilities or a Firmware chip.

const LABELS: Dictionary = {
	&"emp_burst": "EMP BURST - HOLD TECH",
	&"double_jump": "DOUBLE JUMP ACQUIRED",
	&"cyber_dash": "CYBER DASH - PRESS SHIFT/K",
	&"network_override": "NETWORK OVERRIDE (LV.2 HACK)",
	&"hydro_thruster": "HYDRO-THRUSTER - SWIM UNLOCKED",
	&"magnetic_grip": "MAGNETIC GRIP - WALL CLIMB",
}

@export var ability_id: StringName = &"double_jump"
@export var firmware_id: StringName = &""
@export var persist_id: String = ""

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
	var key := persist_id if persist_id != "" else ("pickup_%s_%s" % [ability_id, firmware_id])
	if GameState.has_flag(key):
		queue_free()


func _on_body(body: Node) -> void:
	if not body is Player:
		return
	var key := persist_id if persist_id != "" else ("pickup_%s_%s" % [ability_id, firmware_id])
	GameState.set_flag(key)
	if firmware_id != &"":
		GameState.grant_firmware(firmware_id)
		var info: Dictionary = FirmwareCatalog.MODULES.get(firmware_id, {"name": String(firmware_id)})
		EventBus.toast.emit("FIRMWARE: %s" % info["name"])
	else:
		GameState.unlock_ability(ability_id)
		EventBus.toast.emit(String(LABELS.get(ability_id, String(ability_id).to_upper())))
	queue_free()


func _process(delta: float) -> void:
	_t += delta
	queue_redraw()


func _draw() -> void:
	var y := -10.0 + sin(_t * 3.0) * 2.0
	var c := Color("34D399") if firmware_id != &"" else Color("2AF5FF")
	var pts := PackedVector2Array([Vector2(0, y - 7), Vector2(6, y), Vector2(0, y + 7), Vector2(-6, y)])
	draw_colored_polygon(pts, Color(c, 0.35))
	draw_polyline(PackedVector2Array([pts[0], pts[1], pts[2], pts[3], pts[0]]), c, 1.0)
	draw_circle(Vector2(0, y), 2.0, Color.WHITE)
