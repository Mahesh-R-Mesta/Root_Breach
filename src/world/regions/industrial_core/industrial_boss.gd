extends Room
## Industrial Core Boss Arena — Factory Overseer (MK-IV).
## Locks exit until defeated, saves flag permanently, and drops Double Jump.

var _exit_blocker: StaticBody2D
var _left_blocker: StaticBody2D


func _init() -> void:
	room_id = &"industrial_boss"
	region_name = "INDUSTRIAL CORE // OVERSEER BAY"
	region_tint = Color(1.0, 0.65, 0.48)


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
		"#..................................#",
		"<..................=====...........G",
		"<..........=====...................G",
		"<..................................G",
		"<.l.S............................r.G",
		"####################################",
		"####################################",
	])


func get_links() -> Dictionary:
	return {
		"<": {"room": "res://src/world/regions/industrial_core/industrial_03.tscn", "spawn": &"right"},
		"G": {"room": "res://src/world/regions/research_facility/research_01.tscn", "spawn": &"left"},
	}


func _ready() -> void:
	super._ready()
	if GameState.has_flag("boss_factory_overseer"):
		if not GameState.has_ability(&"double_jump"):
			_spawn_reward()
		return
	# Lock right exit during the fight
	_exit_blocker = StaticBody2D.new()
	_exit_blocker.collision_layer = 1
	var s := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(16, 80)
	s.shape = r
	s.position = Vector2(35 * 16 + 8, 14 * 16 - 32)
	_exit_blocker.add_child(s)
	add_child(_exit_blocker)

	_left_blocker = StaticBody2D.new()
	_left_blocker.collision_layer = 1
	var ls := CollisionShape2D.new()
	ls.shape = r.duplicate()
	ls.position = Vector2(8, 14 * 16 - 32)
	_left_blocker.add_child(ls)
	add_child(_left_blocker)

	var boss := FactoryOverseer.new()
	boss.position = Vector2(29 * 16, 15 * 16)
	boss.defeated.connect(_on_boss_defeated)
	add_child(boss)


func _on_boss_defeated() -> void:
	GameState.set_flag("boss_factory_overseer")
	if _exit_blocker != null and is_instance_valid(_exit_blocker):
		_exit_blocker.queue_free()
	if _left_blocker != null and is_instance_valid(_left_blocker):
		_left_blocker.queue_free()
	EventBus.toast.emit("FACTORY OVERSEER DESTROYED!")
	_spawn_reward()


func _spawn_reward() -> void:
	var p := AbilityPickup.new()
	p.ability_id = &"double_jump"
	p.persist_id = "reward_double_jump"
	p.position = Vector2(24 * 16, 15 * 16)
	add_child(p)
