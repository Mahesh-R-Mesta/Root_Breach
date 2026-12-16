class_name AtmosphereLayer
extends Node2D
## Lightweight per-region ambient particle layer (rain, embers, stasis motes,
## underwater bubbles, warzone ash, neural data-lattice sparks).
## Uses a single _draw() pass over pooled particles — zero textures, Android safe.

enum AtmoKind { RAIN, EMBERS, LAB_DUST, BUBBLES, ASH, NEXUS }

var bounds: Rect2 = Rect2(0, 0, 480, 270)
var kind: AtmoKind = AtmoKind.RAIN

var _particles: Array[Dictionary] = []


static func kind_for_room(room_id: StringName) -> AtmoKind:
	var rid := String(room_id)
	if rid.begins_with("industrial"):
		return AtmoKind.EMBERS
	if rid.begins_with("research"):
		return AtmoKind.LAB_DUST
	if rid.begins_with("submerged"):
		return AtmoKind.BUBBLES
	if rid.begins_with("warzone"):
		return AtmoKind.ASH
	if rid.begins_with("nexus"):
		return AtmoKind.NEXUS
	return AtmoKind.RAIN


func _ready() -> void:
	z_index = 25
	var count := clampi(int(bounds.size.x / 14.0), 28, 72)
	for i in range(count):
		_particles.append(_make_particle(true))


func _make_particle(random_y: bool) -> Dictionary:
	var x := randf_range(bounds.position.x, bounds.end.x)
	var y := randf_range(bounds.position.y, bounds.end.y) if random_y else (
		bounds.end.y if kind in [AtmoKind.EMBERS, AtmoKind.BUBBLES, AtmoKind.NEXUS] else bounds.position.y
	)
	var vx := 0.0
	var vy := 0.0
	var size := 1.0
	match kind:
		AtmoKind.RAIN:
			vx = -38.0
			vy = randf_range(175.0, 235.0)
			size = randf_range(6.0, 10.0)
		AtmoKind.EMBERS:
			vx = randf_range(-14.0, 18.0)
			vy = randf_range(-42.0, -18.0)
			size = randf_range(1.0, 2.0)
		AtmoKind.LAB_DUST:
			vx = randf_range(-8.0, 8.0)
			vy = randf_range(-10.0, 10.0)
			size = randf_range(1.0, 2.0)
		AtmoKind.BUBBLES:
			vx = randf_range(-6.0, 6.0)
			vy = randf_range(-34.0, -16.0)
			size = randf_range(1.5, 3.0)
		AtmoKind.ASH:
			vx = randf_range(-28.0, -10.0)
			vy = randf_range(24.0, 52.0)
			size = randf_range(1.0, 2.0)
		AtmoKind.NEXUS:
			vx = randf_range(-6.0, 6.0)
			vy = randf_range(-48.0, -22.0)
			size = randf_range(2.0, 4.0)
	return {
		"x": x,
		"y": y,
		"vx": vx,
		"vy": vy,
		"size": size,
		"phase": randf_range(0.0, TAU),
		"alt": randf() > 0.5,
	}


func _process(delta: float) -> void:
	for i in range(_particles.size()):
		var p: Dictionary = _particles[i]
		p["phase"] = float(p["phase"]) + delta * 2.4
		var sway := sin(float(p["phase"])) * (8.0 if kind in [AtmoKind.BUBBLES, AtmoKind.EMBERS, AtmoKind.LAB_DUST] else 0.0)
		p["x"] = float(p["x"]) + (float(p["vx"]) + sway) * delta
		p["y"] = float(p["y"]) + float(p["vy"]) * delta
		if float(p["x"]) < bounds.position.x - 8.0:
			p["x"] = bounds.end.x + 4.0
		elif float(p["x"]) > bounds.end.x + 8.0:
			p["x"] = bounds.position.x - 4.0
		if float(p["y"]) > bounds.end.y + 8.0:
			p["y"] = bounds.position.y - 4.0
			p["x"] = randf_range(bounds.position.x, bounds.end.x)
		elif float(p["y"]) < bounds.position.y - 8.0:
			p["y"] = bounds.end.y + 4.0
			p["x"] = randf_range(bounds.position.x, bounds.end.x)
	queue_redraw()


func _draw() -> void:
	for p: Dictionary in _particles:
		var pos := Vector2(float(p["x"]), float(p["y"]))
		var sz := float(p["size"])
		var alt: bool = bool(p["alt"])
		match kind:
			AtmoKind.RAIN:
				draw_line(pos, pos + Vector2(-2.0, sz), Color(0.55, 0.85, 0.98, 0.28), 1.0)
			AtmoKind.EMBERS:
				var col := Color(1.0, 0.55, 0.16, 0.65) if alt else Color(1.0, 0.82, 0.30, 0.55)
				draw_rect(Rect2(pos, Vector2(sz, sz)), col)
			AtmoKind.LAB_DUST:
				draw_rect(Rect2(pos, Vector2(sz, sz)), Color(0.56, 0.90, 1.0, 0.32))
			AtmoKind.BUBBLES:
				draw_arc(pos, sz, 0.0, TAU, 8, Color(0.32, 0.92, 0.98, 0.42), 1.0)
			AtmoKind.ASH:
				var col := Color(1.0, 0.30, 0.38, 0.50) if alt else Color(0.75, 0.72, 0.74, 0.35)
				draw_rect(Rect2(pos, Vector2(sz, sz)), col)
			AtmoKind.NEXUS:
				var col := Color(0.98, 0.80, 0.08, 0.55) if alt else Color(0.22, 0.74, 0.97, 0.55)
				draw_line(pos, pos + Vector2(0.0, sz * 1.6), col, 1.0)
