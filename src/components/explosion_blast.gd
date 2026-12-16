class_name ExplosionBlast
extends Node2D
## Dramatic multi-layered cyberpunk explosion blast (shockwave ring + flash core
## + fiery debris/smoke VfxBurst + SFX + camera trauma). Auto-frees on finish.

const DURATION := 0.34

var radius: float = 28.0
var _t: float = 0.0


static func spawn(parent: Node, world_pos: Vector2, blast_radius: float = 28.0, shake_tier: StringName = &"medium") -> ExplosionBlast:
	if parent == null:
		return null
	var e := ExplosionBlast.new()
	e.global_position = world_pos
	e.radius = blast_radius
	e.z_index = 22
	parent.add_child(e)
	# Fiery core sparks + orange debris + dark smoke puffs
	VfxBurst.spawn(parent, world_pos, Color("FACC15"), 10, 145.0, 220.0, 0.32)
	VfxBurst.spawn(parent, world_pos, Color("FF3B5C"), 10, 120.0, 180.0, 0.36)
	VfxBurst.spawn(parent, world_pos, Color("64748B"), 7, 75.0, -40.0, 0.44)
	AudioManager.play_sfx(&"emp_blast", 0.14)
	EventBus.feedback_requested.emit(shake_tier, world_pos)
	return e


static func spawn_chain(parent: Node, center: Vector2, spread: float = 28.0, blasts: int = 4) -> void:
	if parent == null or not is_instance_valid(parent):
		return
	var tree := parent.get_tree()
	if tree == null:
		return
	for i in range(blasts):
		var delay := float(i) * 0.16
		var is_final := (i == blasts - 1)
		var off := Vector2.ZERO if is_final else Vector2(randf_range(-spread, spread), randf_range(-spread, spread))
		var r := 52.0 if is_final else randf_range(22.0, 32.0)
		var tier := &"large" if is_final else &"small"
		if delay <= 0.0:
			ExplosionBlast.spawn(parent, center + off, r, tier)
		else:
			tree.create_timer(delay).timeout.connect(func() -> void:
				if is_instance_valid(parent):
					ExplosionBlast.spawn(parent, center + off, r, tier)
			)


func _process(delta: float) -> void:
	_t += delta
	if _t >= DURATION:
		queue_free()
		return
	queue_redraw()


func _draw() -> void:
	var u := clampf(_t / DURATION, 0.0, 1.0)
	var ease_out := 1.0 - pow(1.0 - u, 3.0)
	var cur_r := radius * ease_out
	# Expanding fiery outer shockwave ring
	var ring_a := (1.0 - u) * 0.9
	draw_arc(Vector2.ZERO, cur_r, 0.0, TAU, 28, Color(1.0, 0.45, 0.12, ring_a), maxf(1.0, 3.5 * (1.0 - u)), true)
	# Inner blast fireball fading from white-gold -> crimson -> smoke
	if u < 0.72:
		var fu := u / 0.72
		var col := Color(1.0, 0.96, 0.80, 1.0 - fu) if fu < 0.25 else Color(1.0, 0.35, 0.12, (1.0 - fu) * 0.85)
		draw_circle(Vector2.ZERO, radius * 0.58 * (1.0 - fu * 0.35), col)
	# Crisp white impact flash on initial frames
	if u < 0.22:
		draw_circle(Vector2.ZERO, radius * 0.36 * (1.0 - u / 0.22), Color(1.0, 1.0, 1.0, 0.95))
