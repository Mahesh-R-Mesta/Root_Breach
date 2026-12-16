extends Room
## INDUSTRIAL CORE - industrial_03.


func _init() -> void:
	room_id = &"industrial_03"
	region_name = "INDUSTRIAL CORE"
	region_tint = Color(1.0, 0.72, 0.55)
	room_firmware_id = &""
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
		"#............................#",
		"<............................>",
		"<............................>",
		"<............................>",
		"<.l.S.........R............r.>",
		"##############################",
		"##############################",
	])


func get_links() -> Dictionary:
	return {
		"<": {"room": "res://src/world/regions/industrial_core/industrial_02.tscn", "spawn": &"right"},
		">": {"room": "res://src/world/regions/industrial_core/industrial_boss.tscn", "spawn": &"left"},
	}
