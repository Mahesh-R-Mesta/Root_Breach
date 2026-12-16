extends Room
## THE NEURAL NEXUS - nexus_02 (Core Threshold).
## Final breather Relay and AEGIS-9's last transmission before the Sanctum.


func _init() -> void:
	room_id = &"nexus_02"
	region_name = "THE NEURAL NEXUS // CORE THRESHOLD"
	region_tint = Color(0.85, 0.90, 1.0)
	room_firmware_id = &""
	room_ability_id = &""
	room_lore_id = "lore_nexus_aegis9"
	room_lore_text = "AEGIS-9: 'Welcome home, Kaelen. The Quiet is almost complete. Shut me down, or rewrite what I am.'"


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
		"<.l.S......R.......K.......r.>",
		"##############################",
		"##############################",
	])


func get_links() -> Dictionary:
	return {
		"<": {"room": "res://src/world/regions/neural_nexus/nexus_01.tscn", "spawn": &"right"},
		">": {"room": "res://src/world/regions/neural_nexus/nexus_boss.tscn", "spawn": &"left"},
	}
