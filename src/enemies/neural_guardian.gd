class_name NeuralGuardian
extends CharacterBody2D
## Levitating geometric monolith ringed by orbiting shield nodes.
## Shields reduce incoming damage until EMP Burst drops all nodes at once.

enum S { FLOAT, BEAM_CHARGE, COOLDOWN, STUNNED, DEAD }

const STUN_TIME := 3.0
const TEX_GUARDIAN := preload("res://assets/art/enemies/neural_guardian.png")

var shields_active: bool = true

var _state: S = S.FLOAT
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
	_sprite.texture = TEX_GUARDIAN
	_sprite.scale = Vector2(0.72, 0.72)
	add_child(_sprite)

	var body := CollisionShape2D.new()
	var c := CircleShape2D.new()
	c.radius = 12.0
	body.shape = c
	add_child(body)

	_health = HealthComponent.new()
	_health.max_health = 50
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
	_hurtbox.hit.connect(_on_hit)

	_emp = EmpReceiverComponent.new()
	add_child(_emp)
	_emp.emp_hit.connect(_on_emp)


func _physics_process(delta: float) -> void:
	if _state == S.DEAD:
		return
	_t += delta
	_flash_t = maxf(0.0, _flash_t - delta)
	var p := get_tree().get_first_node_in_group(&"player") as Player
	var target := _home + Vector2(0.0, sin(_t * 2.0) * 6.0)
	match _state:
		S.FLOAT:
			if p != null and p.global_position.distance_to(global_position) < 160.0:
				_state = S.BEAM_CHARGE
				_t = 0.0
		S.BEAM_CHARGE:
			if _t >= 0.65:
				_fire_burst(p)
				_state = S.COOLDOWN
				_t = 0.0
		S.COOLDOWN:
			if _t >= 1.6:
				_state = S.FLOAT
				_t = 0.0
		S.STUNNED:
			target = _home + Vector2(0.0, 10.0)
			if _t >= STUN_TIME:
				_state = S.FLOAT
				shields_active = true
				_hurtbox.damage_multiplier = 1.0
	velocity = (target - global_position) * 5.0
	move_and_slide()
	if p != null and absf(p.global_position.x - global_position.x) > 6.0:
		_sprite.flip_h = p.global_position.x < global_position.x
	var target_sc := Vector2(0.72, 0.72)
	var target_rot := sin(_t * 2.2) * 0.06
	var target_pos := Vector2.ZERO
	if _state == S.BEAM_CHARGE:
		var pulse := sin(_t * 26.0) * 0.05
		target_sc = Vector2(0.82 + pulse, 0.82 - pulse)
		target_pos = Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0))
	elif _state == S.STUNNED:
		target_rot = 0.22
	_sprite.scale = _sprite.scale.lerp(target_sc, 16.0 * delta)
	_sprite.rotation = lerpf(_sprite.rotation, target_rot, 14.0 * delta)
	_sprite.position = _sprite.position.lerp(target_pos, 20.0 * delta)
	if _flash_t > 0.0:
		_sprite.modulate = Color(2.5, 2.5, 2.5)
	elif _state == S.STUNNED:
		_sprite.modulate = Color(0.55, 1.0, 1.0)
	elif _state == S.BEAM_CHARGE:
		_sprite.modulate = Color("FFB347")
	else:
		_sprite.modulate = Color.WHITE
	queue_redraw()


func _fire_burst(p: Player) -> void:
	if p == null:
		return
	var dir := (p.global_position + Vector2(0, -13) - global_position).normalized()
	Projectile.spawn(get_parent(), global_position + dir * 12.0, dir * 195.0, 1, false)


func _on_hit(hb: HitboxComponent) -> void:
	if shields_active:
		_health.heal(int(floor(hb.damage * 0.6)))
	_flash_t = 0.08


func _on_emp() -> void:
	if _state == S.DEAD:
		return
	shields_active = false
	_state = S.STUNNED
	_t = 0.0
	_hurtbox.damage_multiplier = 1.5
	var bonus := 5 if GameState.has_firmware(&"emp_echo") else 0
	_health.damage(12 + bonus)


func _die() -> void:
	_state = S.DEAD
	_hurtbox.enabled = false
	remove_from_group(&"enemy")
	GameState.add_charge(22.0)
	ExplosionBlast.spawn(get_parent(), global_position, 30.0, &"medium")
	queue_free()


func _draw() -> void:
	if shields_active:
		for i in range(3):
			var ang := _t * 2.5 + TAU * float(i) / 3.0
			draw_circle(Vector2.from_angle(ang) * 20.0, 3.0, Color("38BDF8"))
