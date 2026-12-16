extends Room
## UNDERGROUND SHELTER - shelter_hub.


func _init() -> void:
	room_id = &"shelter_hub"
	region_name = "UNDERGROUND SHELTER"
	region_tint = Color(0.85, 0.92, 1.0)
	room_firmware_id = &""
	room_lore_id = "sato_ping"
	room_lore_text = "SATO LOG: PROTOCOL QUIET WAS NOT AEGIS'S IDEA. BRING THE SPLICER."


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
		"#............................>",
		"#............................>",
		"#............................>",
		"#....S....R.......K........r.>",
		"##############################",
		"##############################",
	])


func get_links() -> Dictionary:
	return {
		">": {"room": "res://src/world/regions/forgotten_district/district_01.tscn", "spawn": &"left"},
	}
