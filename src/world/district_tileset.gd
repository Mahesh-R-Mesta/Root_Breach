class_name DistrictTileSet
extends RefCounted
## Builds the Forgotten District TileSet in code from the placeholder atlas.
## Atlas (16 px): x0 = solid fill, x1 = solid with top edge, x2 = one-way catwalk.

const TEXTURE := "res://assets/art/tilesets/district_placeholder.png"
const FILL := Vector2i(0, 0)
const TOP := Vector2i(1, 0)
const ONEWAY := Vector2i(2, 0)

static var _cached: TileSet = null


static func build() -> TileSet:
	if _cached != null:
		return _cached
	var ts := TileSet.new()
	ts.tile_size = Vector2i(16, 16)
	ts.add_physics_layer()
	ts.set_physics_layer_collision_layer(0, 1)   # world_solid
	ts.set_physics_layer_collision_mask(0, 0)

	var src := TileSetAtlasSource.new()
	src.texture = load(TEXTURE)
	src.texture_region_size = Vector2i(16, 16)
	ts.add_source(src, 0)

	var full := PackedVector2Array([Vector2(-8, -8), Vector2(8, -8), Vector2(8, 8), Vector2(-8, 8)])
	var thin := PackedVector2Array([Vector2(-8, -8), Vector2(8, -8), Vector2(8, -5), Vector2(-8, -5)])
	for coords in [FILL, TOP, ONEWAY]:
		src.create_tile(coords)
		var data := src.get_tile_data(coords, 0)
		data.add_collision_polygon(0)
		if coords == ONEWAY:
			data.set_collision_polygon_points(0, 0, thin)
			data.set_collision_polygon_one_way(0, 0, true)
		else:
			data.set_collision_polygon_points(0, 0, full)
	_cached = ts
	return ts
