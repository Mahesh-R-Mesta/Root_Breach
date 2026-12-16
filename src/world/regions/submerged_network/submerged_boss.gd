extends Room
## Submerged Network Boss Arena — Abyssal Core (Leviathan Drone-Sub).
## Flooded chamber with 2 hackable Sonar Pylons that disorient the boss.
## Grants Ethical Governor Key (unlocks True Ending B) + Capacitor Overdrive.

var _exit_blocker: StaticBody2D
var _left_blocker: StaticBody2D
var _boss: AbyssalCore


func _init() -> void:
	room_id = &"submerged_boss"
	region_name = "SUBMERGED NETWORK // ABYSSAL CHAMBER"
	region_tint = Color(0.45, 0.78, 0.95)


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
		"<..................................G",
		"<..................................G",
		"<..................................G",
		"<.l.S............................r.G",
		"####################################",
		"####################################",
	])


func get_links() -> Dictionary:
	return {
		"<": {"room": "res://src/world/regions/submerged_network/submerged_03.tscn", "spawn": &"right"},
		"G": {"room": "res://src/world/regions/autonomous_warzone/warzone_01.tscn", "spawn": &"left"},
	}


func _ready() -> void:
	super._ready()
	var w := WaterVolume.new()
	w.position = Vector2(16, 48)
	w.size = Vector2(34 * 16, 12 * 16)
	add_child(w)

	if GameState.has_flag("boss_abyssal_core"):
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

	_boss = AbyssalCore.new()
	_boss.position = Vector2(22 * 16, 8 * 16)
	_boss.defeated.connect(_on_boss_defeated)
	add_child(_boss)

	# Twin visible Sonar Pylons on the chamber floor (hack either to disorient Abyssal Core!)
	for px in [8 * 16, 28 * 16]:
		var pylon := SonarPylon.new()
		pylon.position = Vector2(px, 15 * 16)
		pylon.activated.connect(_on_pylon_activated)
		add_child(pylon)


func _on_pylon_activated() -> void:
	if _boss != null and is_instance_valid(_boss):
		_boss.disorient()


func _on_boss_defeated() -> void:
	GameState.set_flag("boss_abyssal_core")
	GameState.set_flag("ethical_governor_key")
	GameState.max_charge = minf(160.0, GameState.max_charge + 20.0)
	GameState.set_charge(GameState.max_charge)
	if _exit_blocker != null and is_instance_valid(_exit_blocker):
		_exit_blocker.queue_free()
	if _left_blocker != null and is_instance_valid(_left_blocker):
		_left_blocker.queue_free()
	EventBus.toast.emit("ETHICAL GOVERNOR KEY + CAPACITOR OVERDRIVE!")
