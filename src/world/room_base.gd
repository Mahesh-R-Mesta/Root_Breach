class_name Room
extends Node2D
## Data-driven greybox room. Subclasses provide an ASCII layout and exit links.
##
## Legend (1 char = 16 px tile):
##   #  solid          =  one-way catwalk      .  empty
##   S  spawn "start"  l  spawn "left"         r  spawn "right"
##   <  exit left      >  exit right           G  end-of-prototype goal
##   T  security turret (bottom of cell)       D  surveillance drone (cell centre)
##   E  electronic door (bottom of cell)       B  EMP barrier (bottom of cell)
##   R  relay terminal                         C  EMP core pickup

const TILE := 16
const BG_TEXTURE := "res://assets/art/backgrounds/district_far_480x270.png"
const BG_MID_TEXTURE := "res://assets/art/backgrounds/parallax_mid_480x270.png"
const BG_NEAR_TEXTURE := "res://assets/art/backgrounds/parallax_near_480x270.png"

@export var room_id: StringName = &""
@export var region_name: String = ""
@export var region_tint: Color = Color.WHITE
@export var room_firmware_id: StringName = &""
@export var room_ability_id: StringName = &""
@export var room_lore_id: String = ""
@export var room_lore_text: String = ""

var _spawns: Dictionary = {}
var _bounds: Rect2 = Rect2()
var _solid: TileMapLayer


func get_layout() -> PackedStringArray:
	return PackedStringArray()


## {"<" | ">" | "G": {"room": res path, "spawn": StringName}}
func get_links() -> Dictionary:
	return {}


func get_spawn(id: StringName) -> Vector2:
	if _spawns.has(id):
		return _spawns[id]
	if _spawns.has(&"start"):
		return _spawns[&"start"]
	return Vector2(32, 240)


func get_bounds_px() -> Rect2:
	return _bounds


func _ready() -> void:
	_build()


func _cell_bottom(c: int, r: int) -> Vector2:
	return Vector2(c * TILE + TILE / 2.0, (r + 1) * TILE)


func _is_solid(rows: PackedStringArray, c: int, r: int) -> bool:
	return r >= 0 and r < rows.size() and c >= 0 and c < rows[r].length() and rows[r][c] == "#"


func _build() -> void:
	var rows := get_layout()
	var width := 0
	for row in rows:
		width = maxi(width, row.length())
	_bounds = Rect2(0, 0, width * TILE, rows.size() * TILE)

	_add_background()

	_solid = TileMapLayer.new()
	_solid.name = "Solid"
	_solid.tile_set = DistrictTileSet.build()
	add_child(_solid)

	var links := get_links()
	var exit_cells: Dictionary = {}   # char -> Array[Vector2i]

	for r in range(rows.size()):
		var row := rows[r]
		for c in range(row.length()):
			var ch := row[c]
			match ch:
				"#":
					var atlas := DistrictTileSet.FILL if _is_solid(rows, c, r - 1) else DistrictTileSet.TOP
					_solid.set_cell(Vector2i(c, r), 0, atlas)
				"=":
					_solid.set_cell(Vector2i(c, r), 0, DistrictTileSet.ONEWAY)
				"S":
					_spawns[&"start"] = _cell_bottom(c, r)
				"l":
					_spawns[&"left"] = _cell_bottom(c, r)
				"r":
					_spawns[&"right"] = _cell_bottom(c, r)
				"<", ">", "G":
					if not exit_cells.has(ch):
						exit_cells[ch] = []
					exit_cells[ch].append(Vector2i(c, r))
				"T":
					_place(SecurityTurret.new(), _cell_bottom(c, r))
				"D":
					_place(SurveillanceDrone.new(), Vector2(c * TILE + 8.0, r * TILE + 8.0))
				"E":
					var door := ElectronicDoor.new()
					door.persist_id = "door_%s_%d_%d" % [room_id, c, r]
					_place(door, _cell_bottom(c, r))
				"B":
					_place(EmpBarrier.new(), _cell_bottom(c, r))
				"R":
					_place(RelayTerminal.new(), _cell_bottom(c, r))
				"C":
					_place(EmpCorePickup.new(), _cell_bottom(c, r))
				"A":
					_place(CombatAndroid.new(), _cell_bottom(c, r))
				"H":
					_place(HeavyEnforcer.new(), _cell_bottom(c, r))
				"W":
					_place(ScrapLoader.new(), _cell_bottom(c, r))
				"U":
					_place(HunterScout.new(), _cell_bottom(c, r))
				"M":
					_place(UnderwaterDrone.new(), Vector2(c * TILE + 8.0, r * TILE + 8.0))
				"N":
					_place(NeuralGuardian.new(), Vector2(c * TILE + 8.0, r * TILE + 8.0))
				"2":
					var d2 := ElectronicDoor.new()
					d2.hack_level = 2
					d2.persist_id = "door2_%s_%d_%d" % [room_id, c, r]
					_place(d2, _cell_bottom(c, r))
				"V":
					var mw := MagneticWall.new()
					mw.size = Vector2(16, 96)
					_place(mw, _cell_bottom(c, r))
				"L":
					_place(LaserGate.new(), _cell_bottom(c, r))
				"P":
					if room_ability_id != &"":
						var ab := AbilityPickup.new()
						ab.ability_id = room_ability_id
						ab.persist_id = "ab_%s_%s" % [room_id, room_ability_id]
						_place(ab, _cell_bottom(c, r))
				"F":
					if room_firmware_id != &"":
						var fw := AbilityPickup.new()
						fw.firmware_id = room_firmware_id
						fw.persist_id = "fw_%s_%s" % [room_id, room_firmware_id]
						_place(fw, _cell_bottom(c, r))
				"K":
					var lt := LoreTerminal.new()
					lt.log_id = room_lore_id if room_lore_id != "" else String(room_id)
					lt.log_text = room_lore_text if room_lore_text != "" else "LOG // ENCRYPTED FRAGMENT"
					_place(lt, _cell_bottom(c, r))

	for ch in exit_cells:
		if not links.has(ch):
			continue
		var cells: Array = exit_cells[ch]
		var min_c := 9999
		var max_c := -1
		var min_r := 9999
		var max_r := -1
		for cell: Vector2i in cells:
			min_c = mini(min_c, cell.x)
			max_c = maxi(max_c, cell.x)
			min_r = mini(min_r, cell.y)
			max_r = maxi(max_r, cell.y)
		var ex := RoomExit.new()
		ex.size = Vector2((max_c - min_c + 1) * TILE, (max_r - min_r + 1) * TILE)
		ex.target_room = links[ch]["room"]
		ex.target_spawn = links[ch]["spawn"]
		ex.position = Vector2((min_c + max_c + 1) * TILE / 2.0, (min_r + max_r + 1) * TILE / 2.0)
		add_child(ex)


func _place(node: Node2D, pos: Vector2) -> void:
	node.position = pos
	add_child(node)


func _add_background() -> void:
	_add_parallax_layer("FarBackground", BG_TEXTURE, Vector2(0.18, 0.96), -30, region_tint)
	_add_parallax_layer("MidParallax", BG_MID_TEXTURE, Vector2(0.45, 0.98), -20, region_tint * Color(0.92, 0.92, 0.95, 0.88))
	_add_parallax_layer("NearParallax", BG_NEAR_TEXTURE, Vector2(0.72, 1.0), -12, region_tint * Color(0.85, 0.85, 0.90, 0.82))

	var atmo := AtmosphereLayer.new()
	atmo.name = "Atmosphere"
	atmo.bounds = _bounds
	atmo.kind = AtmosphereLayer.kind_for_room(room_id)
	add_child(atmo)


func _add_parallax_layer(layer_name: String, tex_path: String, scroll: Vector2, z: int, tint: Color) -> void:
	var tex := load(tex_path) as Texture2D
	if tex == null:
		return
	var p := Parallax2D.new()
	p.name = layer_name
	p.scroll_scale = scroll
	p.repeat_size = Vector2(tex.get_width(), 0)
	p.repeat_times = ceili(_bounds.size.x / tex.get_width()) + 3
	p.z_index = z
	var s := Sprite2D.new()
	s.texture = tex
	s.centered = false
	s.modulate = tint
	p.add_child(s)
	add_child(p)
