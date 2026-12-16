extends Room
## NEURAL RESEARCH FACILITY - research_03.


func _init() -> void:
	room_id = &"research_03"
	region_name = "NEURAL RESEARCH FACILITY"
	region_tint = Color(0.75, 0.92, 1.0)
	room_firmware_id = &"phase_stabilizer"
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
		"#..................F.........#",
		"<................=====.......>",
		"<............................>",
		"<............................>",
		"<.l.S.......R..............r.>",
		"##############################",
		"##############################",
	])


func get_links() -> Dictionary:
	return {
		"<": {"room": "res://src/world/regions/research_facility/research_02.tscn", "spawn": &"right"},
		">": {"room": "res://src/world/regions/research_facility/research_boss.tscn", "spawn": &"left"},
	}
