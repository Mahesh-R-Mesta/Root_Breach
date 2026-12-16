extends Room
## AUTONOMOUS WARZONE - warzone_03.


func _init() -> void:
	room_id = &"warzone_03"
	region_name = "AUTONOMOUS WARZONE"
	region_tint = Color(1.0, 0.70, 0.65)
	room_firmware_id = &"thermal_optic"
	room_ability_id = &""
	room_lore_id = ""
	room_lore_text = ""


func get_layout() -> PackedStringArray:
	return PackedStringArray([
		"##############################",
		"#............................#",
		"#............................#",
		"#............................#",
		"#............................#",
		"#............................#",
		"#............................#",
		"#............................#",
		"#............................#",
		"#............................#",
		"#...................F........#",
		"<.................=====......>",
		"<............................>",
		"<............................>",
		"<.l.S.......R..............r.>",
		"##############################",
		"##############################",
	])


func get_links() -> Dictionary:
	return {
		"<": {"room": "res://src/world/regions/autonomous_warzone/warzone_02.tscn", "spawn": &"right"},
		">": {"room": "res://src/world/regions/autonomous_warzone/warzone_boss.tscn", "spawn": &"left"},
	}
