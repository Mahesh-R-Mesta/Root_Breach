extends Room
## THE NEURAL NEXUS - nexus_01 (Spire Ascent).
## Final approach gauntlet: Magnetic Walls, Laser Gate, Neural Guardian & Combat Android.


func _init() -> void:
	room_id = &"nexus_01"
	region_name = "THE NEURAL NEXUS // SPIRE ASCENT"
	region_tint = Color(0.85, 0.90, 1.0)
	room_firmware_id = &""
	room_ability_id = &""
	room_lore_id = ""
	room_lore_text = ""


func get_layout() -> PackedStringArray:
	return PackedStringArray([
		"########################################",
		"#......................................#",
		"#......................................#",
		"#......................................#",
		"#......................................#",
		"#......................................#",
		"#......................................#",
		"#......................................#",
		"#......................................#",
		"#......................................#",
		"#.............======...................#",
		"<......................................>",
		"<......................................>",
		"<......................................>",
		"<.l.S..R...V.....N.....L.....A.......r.>",
		"########################################",
		"########################################",
	])


func get_links() -> Dictionary:
	return {
		"<": {"room": "res://src/world/regions/autonomous_warzone/warzone_boss.tscn", "spawn": &"right"},
		">": {"room": "res://src/world/regions/neural_nexus/nexus_02.tscn", "spawn": &"left"},
	}
