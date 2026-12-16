class_name VfxBurst
extends CPUParticles2D
## Lightweight one-shot pixel particle burst (Android / gl_compatibility safe).
## Spawns crisp 2x2 pixel sparks or dust puffs and frees itself automatically.


static func spawn(
	parent: Node,
	world_pos: Vector2,
	col: Color,
	count: int = 8,
	speed: float = 90.0,
	grav_y: float = 240.0,
	life: float = 0.28
) -> VfxBurst:
	if parent == null:
		return null
	var p := VfxBurst.new()
	p.global_position = world_pos
	p.emitting = false
	p.one_shot = true
	p.explosiveness = 0.92
	p.amount = maxi(1, count)
	p.lifetime = life
	p.direction = Vector2(0.0, -1.0)
	p.spread = 180.0
	p.initial_velocity_min = speed * 0.45
	p.initial_velocity_max = speed
	p.gravity = Vector2(0.0, grav_y)
	p.scale_amount_min = 1.5
	p.scale_amount_max = 2.5
	p.color = col
	p.z_index = 15
	parent.add_child(p)
	p.emitting = true
	p.get_tree().create_timer(life + 0.15).timeout.connect(func() -> void:
		if is_instance_valid(p):
			p.queue_free()
	)
	return p
