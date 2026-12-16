extends Room
## SUBMERGED NETWORK - submerged_03.


func _init() -> void:
	room_id = &"submerged_03"
	region_name = "SUBMERGED NETWORK"
	region_tint = Color(0.55, 0.85, 0.98)
	room_firmware_id = &"hull_nanites"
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
		"<": {"room": "res://src/world/regions/submerged_network/submerged_02.tscn", "spawn": &"right"},
		">": {"room": "res://src/world/regions/submerged_network/submerged_boss.tscn", "spawn": &"left"},
	}
