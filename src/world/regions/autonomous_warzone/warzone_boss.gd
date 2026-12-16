extends Room
## Autonomous Warzone Boss Arena — War Machine (Bastion-07).
## Flanking Magnetic Walls + high catwalk let Kael climb above mortar blasts
## and override Bastion-07's shoulder turrets. Grants Nexus Security Clearance.

var _exit_blocker: StaticBody2D
var _left_blocker: StaticBody2D


func _init() -> void:
	room_id = &"warzone_boss"
	region_name = "AUTONOMOUS WARZONE // BASTION COURTYARD"
	region_tint = Color(1.0, 0.62, 0.56)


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
		"#............==========............#",
		"<..................................G",
		"<..................................G",
		"<..................................G",
		"<.l.S.V.......................V..r.G",
		"####################################",
		"####################################",
	])


func get_links() -> Dictionary:
	return {
		"<": {"room": "res://src/world/regions/autonomous_warzone/warzone_03.tscn", "spawn": &"right"},
		"G": {"room": "res://src/world/regions/neural_nexus/nexus_01.tscn", "spawn": &"left"},
	}


func _ready() -> void:
	super._ready()
	if GameState.has_flag("boss_war_machine"):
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

	var boss := WarMachine.new()
	boss.position = Vector2(22 * 16, 15 * 16)
	boss.defeated.connect(_on_boss_defeated)
	add_child(boss)


func _on_boss_defeated() -> void:
	GameState.set_flag("boss_war_machine")
	GameState.set_flag("nexus_clearance")
	if _exit_blocker != null and is_instance_valid(_exit_blocker):
		_exit_blocker.queue_free()
	if _left_blocker != null and is_instance_valid(_left_blocker):
		_left_blocker.queue_free()
	EventBus.toast.emit("WAR MACHINE DESTROYED - NEXUS CLEARANCE GRANTED!")
