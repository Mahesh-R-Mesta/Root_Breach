@tool
extends McpTestSuite
## Structural checks on the greybox rooms plus a coarse reachability model
## (walk / jump up to 3 tiles / gap up to 4 tiles) that proves each gate
## actually gates and that the critical path is not soft-locked.

const ROOM_SPECS := {
	"shelter_hub": "res://src/world/regions/forgotten_district/shelter_hub.gd",
	"district_01": "res://src/world/regions/forgotten_district/district_01.gd",
	"district_02": "res://src/world/regions/forgotten_district/district_02.gd",
	"district_03": "res://src/world/regions/forgotten_district/district_03.gd",
	"industrial_01": "res://src/world/regions/industrial_core/industrial_01.gd",
	"industrial_02": "res://src/world/regions/industrial_core/industrial_02.gd",
	"industrial_03": "res://src/world/regions/industrial_core/industrial_03.gd",
	"industrial_boss": "res://src/world/regions/industrial_core/industrial_boss.gd",
	"research_01": "res://src/world/regions/research_facility/research_01.gd",
	"research_02": "res://src/world/regions/research_facility/research_02.gd",
	"research_03": "res://src/world/regions/research_facility/research_03.gd",
	"research_boss": "res://src/world/regions/research_facility/research_boss.gd",
	"submerged_01": "res://src/world/regions/submerged_network/submerged_01.gd",
	"submerged_02": "res://src/world/regions/submerged_network/submerged_02.gd",
	"submerged_03": "res://src/world/regions/submerged_network/submerged_03.gd",
	"submerged_boss": "res://src/world/regions/submerged_network/submerged_boss.gd",
	"warzone_01": "res://src/world/regions/autonomous_warzone/warzone_01.gd",
	"warzone_02": "res://src/world/regions/autonomous_warzone/warzone_02.gd",
	"warzone_03": "res://src/world/regions/autonomous_warzone/warzone_03.gd",
	"warzone_boss": "res://src/world/regions/autonomous_warzone/warzone_boss.gd",
	"nexus_01": "res://src/world/regions/neural_nexus/nexus_01.gd",
	"nexus_02": "res://src/world/regions/neural_nexus/nexus_02.gd",
	"nexus_boss": "res://src/world/regions/neural_nexus/nexus_boss.gd",
}
const MAX_UP := 3
const MAX_GAP := 4

var _rooms: Dictionary = {}


func suite_name() -> String:
	return "world_graph"


## Room scripts are not @tool, so read their layout/links from source text.
func suite_setup(_ctx: Dictionary) -> void:
	for id: String in ROOM_SPECS:
		var path: String = ROOM_SPECS[id]
		if not FileAccess.file_exists(path):
			fail_setup("cannot find %s" % path)
			return
		var src := FileAccess.get_file_as_string(path)
		var layout := PackedStringArray()
		var links := {}
		var in_links := false
		for line in src.split("\n"):
			var t := line.strip_edges()
			if t.begins_with("func get_links"):
				in_links = true
			if not in_links and t.begins_with("\"") and t.ends_with("\","):
				layout.append(t.trim_prefix("\"").trim_suffix("\","))
			elif in_links and t.begins_with("\""):
				# "<": {"room": "res://...", "spawn": &"right"},
				var key := t.substr(1, 1)
				var room_part := t.get_slice("\"room\": \"", 1).get_slice("\"", 0)
				var spawn_part := t.get_slice("&\"", 1).get_slice("\"", 0)
				links[key] = {"room": room_part, "spawn": StringName(spawn_part)}
		_rooms[id] = {"layout": layout, "links": links}


# ---------------------------------------------------------------- helpers
func _cell(rows: PackedStringArray, c: int, r: int) -> String:
	if r < 0 or r >= rows.size() or c < 0 or c >= rows[r].length():
		return "#"
	return rows[r][c]


func _blocks(rows: PackedStringArray, c: int, r: int, gates_open: bool) -> bool:
	var ch := _cell(rows, c, r)
	if ch == "#":
		return true
	if not gates_open:
		# E (ElectronicDoor) and B (EmpBarrier) are 80 px (5 tiles) tall anchored at their bottom cell.
		for dr in range(5):
			if _cell(rows, c, r + dr) in "EB":
				return true
	return false


func _standable(rows: PackedStringArray, c: int, r: int, gates_open: bool) -> bool:
	if _blocks(rows, c, r, gates_open):
		return false
	var below := _cell(rows, c, r + 1)
	return _blocks(rows, c, r + 1, gates_open) or below == "="


func _find(rows: PackedStringArray, ch: String) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for r in range(rows.size()):
		for c in range(rows[r].length()):
			if rows[r][c] == ch:
				out.append(Vector2i(c, r))
	return out


func _clear_rect(rows: PackedStringArray, c0: int, c1: int, r_top: int, r_bottom: int, gates_open: bool) -> bool:
	for c in range(mini(c0, c1), maxi(c0, c1) + 1):
		for r in range(r_top, r_bottom + 1):
			if _blocks(rows, c, r, gates_open):
				return false
	return true


## Cells reachable from `start` (a standable cell).
func _reach(rows: PackedStringArray, start: Vector2i, gates_open: bool) -> Dictionary:
	var seen := {start: true}
	var queue: Array[Vector2i] = [start]
	while not queue.is_empty():
		var cur: Vector2i = queue.pop_front()
		for dx in range(-MAX_GAP, MAX_GAP + 1):
			for dy in range(-MAX_UP, 9):
				var nxt := Vector2i(cur.x + dx, cur.y + dy)
				if seen.has(nxt) or not _standable(rows, nxt.x, nxt.y, gates_open):
					continue
				# Body (2 tiles) must clear the span between the two standing cells,
				# rising to the higher of the two.
				var top := mini(cur.y, nxt.y) - 2
				if not _clear_rect(rows, cur.x, nxt.x, top, mini(cur.y, nxt.y), gates_open):
					continue
				# Falling far sideways is not a jump: limit horizontal reach when dropping.
				if dy > 0 and absi(dx) > MAX_GAP:
					continue
				seen[nxt] = true
				queue.append(nxt)
	return seen


func _reaches_char(rows: PackedStringArray, reach: Dictionary, ch: String) -> bool:
	for cell in _find(rows, ch):
		# exits/goals/pickups are reached by standing next to or on them
		for dx in [-1, 0, 1]:
			for dy in [0, 1, 2]:
				if reach.has(Vector2i(cell.x + dx, cell.y + dy)):
					return true
	return false


func _spawn_cell(rows: PackedStringArray, ch: String) -> Vector2i:
	var cells := _find(rows, ch)
	return cells[0] if not cells.is_empty() else Vector2i(-1, -1)


# ----------------------------------------------------------------- tests
func test_layouts_are_rectangular_and_enclosed() -> void:
	for id: String in ROOM_SPECS:
		var rows: PackedStringArray = _rooms[id]["layout"]
		assert_eq(rows.size(), 17, "%s must be 17 rows" % id)
		var w := rows[0].length()
		assert_true(w >= 30 and w <= 60, "%s width %d out of range" % [id, w])
		for r in range(rows.size()):
			assert_eq(rows[r].length(), w, "%s row %d width" % [id, r])
		for c in range(w):
			assert_eq(rows[0][c], "#", "%s ceiling open at col %d" % [id, c])


func test_every_room_has_standable_spawns() -> void:
	for id: String in ROOM_SPECS:
		var rows: PackedStringArray = _rooms[id]["layout"]
		for ch in "Slr":
			for cell in _find(rows, ch):
				assert_true(_standable(rows, cell.x, cell.y, true), "%s spawn '%s' at %s has no floor" % [id, ch, cell])


func test_exit_links_resolve_and_are_reciprocal() -> void:
	for id: String in ROOM_SPECS:
		var rows: PackedStringArray = _rooms[id]["layout"]
		var links: Dictionary = _rooms[id]["links"]
		for ch in links:
			assert_true(not _find(rows, ch).is_empty(), "%s links '%s' but has no such tile" % [id, ch])
			var target: String = links[ch]["room"]
			if target == "":
				continue
			assert_true(FileAccess.file_exists(target), "%s -> missing scene %s" % [id, target])
			var spawn: StringName = links[ch]["spawn"]
			var ch_spawn := "l" if spawn == &"left" else ("r" if spawn == &"right" else "S")
			var target_id := target.get_file().get_basename()
			assert_true(not _find(_rooms[target_id]["layout"], ch_spawn).is_empty(), "%s -> %s lacks spawn '%s'" % [id, target_id, ch_spawn])


func test_room1_exit_reachable_from_start() -> void:
	var rows: PackedStringArray = _rooms["district_01"]["layout"]
	var reach := _reach(rows, _spawn_cell(rows, "S"), false)
	assert_true(_reaches_char(rows, reach, ">"), "room 1 exit unreachable")
	assert_true(_reaches_char(rows, reach, "R"), "room 1 relay unreachable")


func test_room2_door_gates_core_and_exit() -> void:
	var rows: PackedStringArray = _rooms["district_02"]["layout"]
	var start := _spawn_cell(rows, "l")
	var closed := _reach(rows, start, false)
	assert_false(_reaches_char(rows, closed, "C"), "EMP core reachable WITHOUT hacking the door")
	assert_false(_reaches_char(rows, closed, ">"), "room 2 exit reachable WITHOUT hacking the door")
	var open := _reach(rows, start, true)
	assert_true(_reaches_char(rows, open, "C"), "EMP core unreachable even with door open")
	assert_true(_reaches_char(rows, open, ">"), "room 2 exit unreachable with door open")


func test_room3_barrier_requires_emp() -> void:
	var rows: PackedStringArray = _rooms["district_03"]["layout"]
	var start := _spawn_cell(rows, "l")
	var closed := _reach(rows, start, false)
	assert_false(_reaches_char(rows, closed, ">"), "industrial exit reachable WITHOUT dropping the EMP barrier")
	var open := _reach(rows, start, true)
	assert_true(_reaches_char(rows, open, ">"), "industrial exit unreachable with barrier down")


func test_emp_core_is_obtainable_before_the_barrier() -> void:
	# Order check: the only EMP source (room 2, behind a Lv.1 door) must not
	# depend on the EMP barrier (room 3). Room 2 contains no barrier.
	var rows2: PackedStringArray = _rooms["district_02"]["layout"]
	assert_true(_find(rows2, "B").is_empty(), "room 2 must not require EMP")
	assert_false(_find(rows2, "C").is_empty(), "room 2 must contain the EMP core")


func test_gates_cannot_be_jumped() -> void:
	# Doors/barriers are 80 px tall and sealed above up to the ceiling.
	for id in ["district_02", "district_03"]:
		var rows: PackedStringArray = _rooms[id]["layout"]
		for cell in _find(rows, "E") + _find(rows, "B"):
			for r in range(1, 10):
				assert_eq(_cell(rows, cell.x, r), "#", "%s gate at col %d open above row %d" % [id, cell.x, r])
