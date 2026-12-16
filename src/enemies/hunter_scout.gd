class_name HunterScout
extends CharacterBody2D
## Fast predatory stalker with optical cloak shimmer. Telegraphs a diagonal
## dash-strike; EMP Burst breaks cloak instantly and stuns it.

enum S { CLOAK_PATROL, TELEGRAPH, DASH_STRIKE, STUNNED, DEAD }

const GRAVITY := 880.0
const STUN_TIME := 2.5
const TEX_SPRINT := preload("res://assets/art/enemies/hunter_valkyrie_sprint.png")

var cloaked: bool = true

var _state: S = S.CLOAK_PATROL
var _t: float = 0.0
var _face: int = -1
var _home_x: float = 0.0
var _flash_t: float = 0.0
var _sprite: Sprite2D

var _health: HealthComponent
var _hurtbox: HurtboxComponent
var _hitbox: HitboxComponent
var _emp: EmpReceiverComponent


func _ready() -> void:
	collision_layer = 0
	collision_mask = 1
	add_to_group(&"enemy")
	_home_x = global_position.x

	_sprite = Sprite2D.new()
	_sprite.texture = TEX_SPRINT
	_sprite.hframes = 6
	_sprite.position = Vector2(0, -14)
	_sprite.scale = Vector2(0.62, 0.62)
	add_child(_sprite)

	var body := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(16, 18)
	body.shape = r
	body.position = Vector2(0, -9)
	add_child(body)

	_health = HealthComponent.new()
	_health.max_health = 28
	add_child(_health)
	_health.died.connect(_die)

	_hurtbox = HurtboxComponent.new()
	_hurtbox.collision_layer = 8
	_hurtbox.collision_mask = 0
	var hs := CollisionShape2D.new()
	hs.shape = r.duplicate()
	hs.position = Vector2(0, -9)
	_hurtbox.add_child(hs)
	add_child(_hurtbox)
	_hurtbox.health = _health
	_hurtbox.hit.connect(func(_hb: HitboxComponent) -> void:
		cloaked = false
		_flash_t = 0.08)

	_hitbox = HitboxComponent.new()
	_hitbox.collision_layer = 32
	_hitbox.collision_mask = 4
	_hitbox.damage = 1
	_hitbox.knockback = 140.0
	_hitbox.monitoring = false
	var cs := CollisionShape2D.new()
	cs.shape = r.duplicate()
	cs.position = Vector2(0, -9)
	_hitbox.add_child(cs)
	add_child(_hitbox)

	_emp = EmpReceiverComponent.new()
	_emp.position = Vector2(0, -10)
	add_child(_emp)
	_emp.emp_hit.connect(_on_emp)


func _physics_process(delta: float) -> void:
	if _state == S.DEAD:
		return
	_t += delta
	_flash_t = maxf(0.0, _flash_t - delta)
	velocity.y = minf(velocity.y + GRAVITY * delta, 320.0)

	var p := get_tree().get_first_node_in_group(&"player") as Player
	match _state:
		S.CLOAK_PATROL:
			cloaked = true
			var offset_x := global_position.x - _home_x
			if offset_x > 56.0 and _face > 0:
				_face = -1
			elif offset_x < -56.0 and _face < 0:
				_face = 1
			elif is_on_wall():
				var wn := get_wall_normal().x
				if wn != 0.0:
					_face = 1 if wn > 0.0 else -1
			velocity.x = _face * 58.0
			if p != null and absf(p.global_position.x - global_position.x) < 110.0 and absf(p.global_position.y - global_position.y) < 48.0:
				var dx := p.global_position.x - global_position.x
				if absf(dx) > 4.0:
					_face = 1 if dx > 0.0 else -1
				_state = S.TELEGRAPH
				_t = 0.0
				cloaked = false
				velocity.x = 0.0
		S.TELEGRAPH:
			velocity.x = 0.0
			if _t >= 0.38:
				_state = S.DASH_STRIKE
				_t = 0.0
				velocity = Vector2(_face * 230.0, -110.0)
				_hitbox.set_active(true)
		S.DASH_STRIKE:
			if _t >= 0.35 or is_on_wall():
				_hitbox.set_active(false)
				_state = S.CLOAK_PATROL
				_t = 0.0
		S.STUNNED:
			velocity.x = move_toward(velocity.x, 0.0, 400.0 * delta)
			if _t >= STUN_TIME:
				_state = S.CLOAK_PATROL
				_hurtbox.damage_multiplier = 1.0

	move_and_slide()
	_sprite.flip_h = _face < 0
	var target_sc := Vector2(0.62, 0.62)
	var target_rot := 0.0
	var target_pos := Vector2(0.0, -14.0)
	match _state:
		S.CLOAK_PATROL:
			if absf(velocity.x) > 8.0:
				target_rot = 0.06 * _face
				target_pos.y = -14.0 - absf(sin(Time.get_ticks_msec() * 0.015)) * 1.4
		S.TELEGRAPH:
			target_sc = Vector2(0.74, 0.48)
			target_pos = Vector2(-3.0 * _face + randf_range(-0.8, 0.8), -11.0)
			target_rot = -0.10 * _face
		S.DASH_STRIKE:
			target_sc = Vector2(0.78, 0.50)
			target_rot = -0.18 * _face
		S.STUNNED:
			target_rot = -0.12 * _face
	_sprite.scale = _sprite.scale.lerp(target_sc, 18.0 * delta)
	_sprite.rotation = lerpf(_sprite.rotation, target_rot, 18.0 * delta)
	_sprite.position = _sprite.position.lerp(target_pos, 20.0 * delta)
	var a := 0.25 if cloaked else 1.0
	if _flash_t > 0.0:
		_sprite.modulate = Color(2.5, 2.5, 2.5, a)
	elif _state == S.STUNNED:
		_sprite.modulate = Color(0.55, 1.0, 1.0, 1.0)
	else:
		_sprite.modulate = Color(1.0, 1.0, 1.0, a)
	if absf(velocity.x) > 8.0:
		_sprite.frame = int((Time.get_ticks_msec() / 1000.0) * 10.0) % 6
	else:
		_sprite.frame = 0
	queue_redraw()


func _on_emp() -> void:
	if _state == S.DEAD:
		return
	cloaked = false
	_state = S.STUNNED
	_t = 0.0
	_hitbox.set_active(false)
	_hurtbox.damage_multiplier = 1.5
	var bonus := 5 if GameState.has_firmware(&"emp_echo") else 0
	_health.damage(10 + bonus)


func _die() -> void:
	_state = S.DEAD
	_hitbox.set_active(false)
	_hurtbox.enabled = false
	remove_from_group(&"enemy")
	GameState.add_charge(18.0)
	ExplosionBlast.spawn(get_parent(), global_position + Vector2(0, -10), 22.0, &"small")
	queue_free()


func _draw() -> void:
	if _state == S.TELEGRAPH:
		draw_line(Vector2(0, -10), Vector2(_face * 50.0, -16), Color("FF3B5C"), 1.0)
