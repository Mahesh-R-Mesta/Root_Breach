extends Room
## Neural Research Facility Boss Arena — The Hunter (Unit-00 "Valkyrie").
## Locks exit until defeated, saves flag, and drops Network Override (Lv.2 Hack).

var _exit_blocker: StaticBody2D
var _left_blocker: StaticBody2D


func _init() -> void:
	room_id = &"research_boss"
	region_name = "NEURAL RESEARCH // VALKYRIE CHAMBER"
	region_tint = Color(0.68, 0.88, 1.0)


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
		"<........======......======........G",
		"<..................................G",
		"<..................................G",
		"<.l.S............................r.G",
		"####################################",
		"####################################",
	])


func get_links() -> Dictionary:
	return {
		"<": {"room": "res://src/world/regions/research_facility/research_03.tscn", "spawn": &"right"},
		"G": {"room": "res://src/world/regions/submerged_network/submerged_01.tscn", "spawn": &"left"},
	}


func _ready() -> void:
	super._ready()
	if GameState.has_flag("boss_the_hunter"):
		if not GameState.has_ability(&"network_override"):
			_spawn_reward()
		return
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

	var boss := TheHunter.new()
	boss.position = Vector2(26 * 16, 15 * 16)
	boss.defeated.connect(_on_boss_defeated)
	add_child(boss)


func _on_boss_defeated() -> void:
	GameState.set_flag("boss_the_hunter")
	if _exit_blocker != null and is_instance_valid(_exit_blocker):
		_exit_blocker.queue_free()
	if _left_blocker != null and is_instance_valid(_left_blocker):
		_left_blocker.queue_free()
	EventBus.toast.emit("THE HUNTER DEFEATED!")
	_spawn_reward()


func _spawn_reward() -> void:
	var p := AbilityPickup.new()
	p.ability_id = &"network_override"
	p.persist_id = "reward_network_override"
	p.position = Vector2(22 * 16, 15 * 16)
	add_child(p)
