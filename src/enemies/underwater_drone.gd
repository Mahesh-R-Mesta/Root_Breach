class_name UnderwaterDrone
extends CharacterBody2D
## Manta-Bot aquatic drone. Glides smoothly through flooded corridors, charges
## an expanding electric shock ring (0.6s telegraph); EMP stuns it.

enum S { GLIDE, CHARGE, SHOCK, STUNNED, DEAD }

const SHOCK_RADIUS := 36.0
const STUN_TIME := 2.5
const TEX_DRONE := preload("res://assets/art/enemies/underwater_drone.png")

var _state: S = S.GLIDE
var _t: float = 0.0
var _home: Vector2
var _flash_t: float = 0.0
var _sprite: Sprite2D

var _health: HealthComponent
var _hurtbox: HurtboxComponent
var _emp: EmpReceiverComponent


func _ready() -> void:
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	collision_layer = 0
	collision_mask = 1
	add_to_group(&"enemy")
	_home = global_position

	_sprite = Sprite2D.new()
	_sprite.texture = TEX_DRONE
	_sprite.scale = Vector2(0.65, 0.65)
	add_child(_sprite)

	var body := CollisionShape2D.new()
	var c := CircleShape2D.new()
	c.radius = 9.0
	body.shape = c
	add_child(body)

	_health = HealthComponent.new()
	_health.max_health = 26
	add_child(_health)
	_health.died.connect(_die)

	_hurtbox = HurtboxComponent.new()
	_hurtbox.collision_layer = 8
	_hurtbox.collision_mask = 0
	var hs := CollisionShape2D.new()
	hs.shape = c.duplicate()
	_hurtbox.add_child(hs)
	add_child(_hurtbox)
	_hurtbox.health = _health
	_hurtbox.hit.connect(func(_hb: HitboxComponent) -> void: _flash_t = 0.08)

	_emp = EmpReceiverComponent.new()
	add_child(_emp)
	_emp.emp_hit.connect(_on_emp)


func _physics_process(delta: float) -> void:
	if _state == S.DEAD:
		return
	_t += delta
	_flash_t = maxf(0.0, _flash_t - delta)
	var p := get_tree().get_first_node_in_group(&"player") as Player
	var target := _home
	match _state:
		S.GLIDE:
			target = _home + Vector2(sin(_t * 1.1) * 44.0, cos(_t * 1.6) * 14.0)
			if p != null and p.global_position.distance_to(global_position) < 62.0:
				_state = S.CHARGE
				_t = 0.0
		S.CHARGE:
			target = global_position
			if _t >= 0.6:
				_state = S.SHOCK
				_t = 0.0
				_pulse_shock(p)
		S.SHOCK:
			target = global_position
			if _t >= 0.35:
				_state = S.GLIDE
				_t = 0.0
		S.STUNNED:
			target = global_position + Vector2(0, 6)
			if _t >= STUN_TIME:
				_state = S.GLIDE
				_hurtbox.damage_multiplier = 1.0
	velocity = (target - global_position) * 5.0
	move_and_slide()
	if absf(velocity.x) > 4.0:
		_sprite.flip_h = velocity.x < 0.0
	var dir_s := -1.0 if _sprite.flip_h else 1.0
	var target_sc := Vector2(0.65, 0.65)
	var target_rot := clampf(velocity.y * 0.004 * dir_s, -0.25, 0.25)
	if _state == S.CHARGE:
		var pulse := sin(_t * 24.0) * 0.05
		target_sc = Vector2(0.58 + pulse, 0.72 - pulse)
	elif _state == S.SHOCK:
		target_sc = Vector2(0.84, 0.84)
	elif _state == S.STUNNED:
		target_rot = 0.24 * dir_s
	_sprite.scale = _sprite.scale.lerp(target_sc, 16.0 * delta)
	_sprite.rotation = lerpf(_sprite.rotation, target_rot, 14.0 * delta)
	if _flash_t > 0.0:
		_sprite.modulate = Color(2.5, 2.5, 2.5)
	elif _state == S.STUNNED:
		_sprite.modulate = Color(0.55, 1.0, 1.0)
	elif _state == S.CHARGE:
		_sprite.modulate = Color("FFB347")
	else:
		_sprite.modulate = Color.WHITE
	queue_redraw()


func _pulse_shock(p: Player) -> void:
	if p == null or p.is_phase_dashing():
		return
	if p.global_position.distance_to(global_position) <= SHOCK_RADIUS:
		var hb := HitboxComponent.new()
		hb.damage = 1
		hb.knockback = 120.0
		hb.global_position = global_position
		p.hurtbox.receive_hit(hb)
		hb.free()


func _on_emp() -> void:
	if _state == S.DEAD:
		return
	_state = S.STUNNED
	_t = 0.0
	_hurtbox.damage_multiplier = 1.5
	var bonus := 5 if GameState.has_firmware(&"emp_echo") else 0
	_health.damage(10 + bonus)


func _die() -> void:
	_state = S.DEAD
	_hurtbox.enabled = false
	remove_from_group(&"enemy")
	GameState.add_charge(15.0)
	ExplosionBlast.spawn(get_parent(), global_position, 26.0, &"medium")
	queue_free()


func _draw() -> void:
	if _state == S.CHARGE:
		draw_arc(Vector2.ZERO, SHOCK_RADIUS * (_t / 0.6), 0.0, TAU, 24, Color("FFB347"), 1.2)
	elif _state == S.SHOCK:
		draw_arc(Vector2.ZERO, SHOCK_RADIUS, 0.0, TAU, 24, Color("22D3EE"), 2.0)
