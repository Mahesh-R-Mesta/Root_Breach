extends Room
## THE NEURAL NEXUS - nexus_boss (AEGIS-9 Sanctum).
## Final Boss: The Architect. Flanking Magnetic Walls and elevated catwalks let
## Kael evade floor Static Corruption and breach all 3 Phase-3 Root Access Nodes.

var _exit_blocker: StaticBody2D
var _left_blocker: StaticBody2D


func _init() -> void:
	room_id = &"nexus_boss"
	region_name = "THE NEURAL NEXUS // AEGIS-9 SANCTUM"
	region_tint = Color(0.85, 0.90, 1.0)


func get_layout() -> PackedStringArray:
	return PackedStringArray([
		"####################################",
		"#..................................#",
		"#..................................#",
		"#..................................#",
		"#..................................#",
		"#..................................#",
		"#..................................#",
		"#..................................#",
		"#..................................#",
		"#..................................#",
		"#........======......======........#",
		"<..................................#",
		"<..................................#",
		"<..................................#",
		"<.l.S..V....................V....r.#",
		"####################################",
		"####################################",
	])


func get_links() -> Dictionary:
	return {
		"<": {"room": "res://src/world/regions/neural_nexus/nexus_02.tscn", "spawn": &"right"},
	}


func _ready() -> void:
	super._ready()
	if GameState.has_flag("boss_the_architect"):
		return
	var r := RectangleShape2D.new()
	r.size = Vector2(16, 80)

	_exit_blocker = StaticBody2D.new()
	_exit_blocker.collision_layer = 1
	var rs := CollisionShape2D.new()
	rs.shape = r
	rs.position = Vector2(35 * 16 + 8, 14 * 16 - 32)
	_exit_blocker.add_child(rs)
	add_child(_exit_blocker)

	_left_blocker = StaticBody2D.new()
	_left_blocker.collision_layer = 1
	var ls := CollisionShape2D.new()
	ls.shape = r.duplicate()
	ls.position = Vector2(8, 14 * 16 - 32)
	_left_blocker.add_child(ls)
	add_child(_left_blocker)

	var boss := TheArchitect.new()
	boss.position = Vector2(18 * 16, 6 * 16)
	boss.defeated.connect(_on_boss_defeated)
	add_child(boss)


func _on_boss_defeated() -> void:
	GameState.set_flag("boss_the_architect")
	if _exit_blocker != null and is_instance_valid(_exit_blocker):
		_exit_blocker.queue_free()
	if _left_blocker != null and is_instance_valid(_left_blocker):
		_left_blocker.queue_free()
	EventBus.toast.emit("THE ARCHITECT DEFEATED - CORE ACCESS GRANTED")
	await get_tree().create_timer(1.0).timeout
	EventBus.ending_triggered.emit()
