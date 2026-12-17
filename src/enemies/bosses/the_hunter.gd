class_name TheHunter
extends CharacterBody2D
## Boss 2: The Hunter (Unit-00 "Valkyrie") — Neural Research Facility.
## Agile humanoid assassin prototype.
## Core hook: cloaks before its crimson execution dash; hitting it with EMP Burst
## rips it out of cloak for a 2.5s STAGGERED punish window (1.75x damage).

signal defeated

enum S { STALK, KUNAI_BURST, CLOAK_CHARGE, EXEC_DASH, STAGGERED, DEAD }

const BOSS_NAME := "THE HUNTER // UNIT-00 VALKYRIE"
const MAX_HP := 160
const GRAVITY := 880.0
const TEX_SPRINT := preload("res://assets/art/enemies/hunter_valkyrie_sprint.png")

var phase: int = 1
var cloaked: bool = false

var _state: S = S.STALK
var _t: float = 0.0
var _face: int = -1
var _cycle: int = 0
var _dashes_left: int = 1
var _flash_t: float = 0.0
var _sprite: Sprite2D

var _health: HealthComponent
var _hurtbox: HurtboxComponent
var _dash_hit: HitboxComponent
var _emp: EmpReceiverComponent


func _ready() -> void:
	collision_layer = 0
	collision_mask = 1
	add_to_group(&"enemy")

	_sprite = Sprite2D.new()
	_sprite.texture = TEX_SPRINT
	_sprite.hframes = 6
	_sprite.position = Vector2(0, -20)
	_sprite.scale = Vector2(0.85, 0.85)
	add_child(_sprite)

	var body := CollisionShape2D.new()
	var cap := CapsuleShape2D.new()
	cap.radius = 7.0
	cap.height = 28.0
	body.shape = cap
	body.position = Vector2(0, -14)
	add_child(body)

	_health = HealthComponent.new()
	_health.max_health = MAX_HP
	add_child(_health)
	_health.changed.connect(_on_hp_changed)
	_health.died.connect(_die)

	_hurtbox = HurtboxComponent.new()
	_hurtbox.collision_layer = 8
	_hurtbox.collision_mask = 0
	var hs := CollisionShape2D.new()
	var hr := RectangleShape2D.new()
	hr.size = Vector2(18, 28)
	hs.shape = hr
	hs.position = Vector2(0, -14)
	_hurtbox.add_child(hs)
	add_child(_hurtbox)
	_hurtbox.health = _health
	_hurtbox.hit.connect(func(_hb: HitboxComponent) -> void: _flash_t = 0.08)

	_dash_hit = HitboxComponent.new()
	_dash_hit.collision_layer = 32
	_dash_hit.collision_mask = 4
	_dash_hit.damage = 1
	_dash_hit.knockback = 160.0
	_dash_hit.monitoring = false
	var ds := CollisionShape2D.new()
	var dr := RectangleShape2D.new()
	dr.size = Vector2(26, 22)
	ds.shape = dr
	ds.position = Vector2(0, -14)
	_dash_hit.add_child(ds)
	add_child(_dash_hit)

	_emp = EmpReceiverComponent.new()
	_emp.position = Vector2(0, -14)
	add_child(_emp)
	_emp.emp_hit.connect(_on_emp)

	EventBus.boss_hp_changed.emit(BOSS_NAME, MAX_HP, MAX_HP)


func _exit_tree() -> void:
	EventBus.boss_hp_changed.emit("", 0, 0)


func _on_hp_changed(cur: int, mx: int) -> void:
	EventBus.boss_hp_changed.emit(BOSS_NAME, cur, mx)
	if phase == 1 and cur > 0 and cur <= int(mx * 0.55):
		phase = 2
		EventBus.toast.emit("VALKYRIE PHASE 2 - LASER BLITZ")


func _physics_process(delta: float) -> void:
	if _state == S.DEAD:
		return
	_t += delta
	_flash_t = maxf(0.0, _flash_t - delta)
	velocity.y = minf(velocity.y + GRAVITY * delta, 320.0)
	var p := get_tree().get_first_node_in_group(&"player") as Player
	var spd := 0.80 if phase == 2 else 1.0

	match _state:
		S.STALK:
			cloaked = false
			var chase_spd := 115.0 if phase == 2 else 88.0
			if p != null:
				var dx := p.global_position.x - global_position.x
				if absf(dx) > 12.0:
					_face = 1 if dx > 0.0 else -1
					velocity.x = _face * chase_spd
				else:
					velocity.x = move_toward(velocity.x, 0.0, 520.0 * delta)
			else:
				velocity.x = _face * chase_spd
			if _t >= 1.0 * spd:
				_t = 0.0
				_cycle = (_cycle + 1) % 2
				if _cycle == 1:
					_state = S.KUNAI_BURST
					velocity.x = 0.0
					_fire_kunai(p)
				else:
					_state = S.CLOAK_CHARGE
					cloaked = true
					velocity.x = 0.0
					_dashes_left = 2 if phase == 2 else 1
		S.KUNAI_BURST:
			velocity.x = 0.0
			if _t >= 0.55 * spd:
				_state = S.STALK
				_t = 0.0
		S.CLOAK_CHARGE:
			velocity.x = 0.0
			if p != null:
				var dx := p.global_position.x - global_position.x
				if absf(dx) > 10.0:
					_face = 1 if dx > 0.0 else -1
			if _t >= 0.72 * spd:
				_state = S.EXEC_DASH
				cloaked = false
				_t = 0.0
				_dash_hit.set_active(true)
				velocity = Vector2(_face * 310.0, 0.0)
		S.EXEC_DASH:
			velocity.y = 0.0
			if _t >= 0.30 or is_on_wall():
				_dash_hit.set_active(false)
				_dashes_left -= 1
				if _dashes_left > 0:
					_state = S.CLOAK_CHARGE
					cloaked = true
					_t = 0.30
				else:
					_state = S.STALK
					_t = 0.0
		S.STAGGERED:
			velocity.x = move_toward(velocity.x, 0.0, 480.0 * delta)
			if _t >= 2.5:
				_state = S.STALK
				_t = 0.0
				_hurtbox.damage_multiplier = 1.0

	move_and_slide()
	_sprite.flip_h = _face < 0
	var target_sc := Vector2(0.85, 0.85)
	var target_rot := 0.0
	var target_pos := Vector2(0.0, -22.0)
	match _state:
		S.CLOAK_CHARGE:
			target_sc = Vector2(0.98, 0.70)
			target_pos = Vector2(-4.0 * _face + randf_range(-1.0, 1.0), -18.0)
			target_rot = -0.10 * _face
		S.EXEC_DASH:
			target_sc = Vector2(1.06, 0.68)
			target_rot = 0.16 * _face
		S.STAGGERED:
			target_rot = sin(_t * 10.0) * 0.12
			target_pos = Vector2(randf_range(-1.0, 1.0), -20.0)
	_sprite.scale = _sprite.scale.lerp(target_sc, 18.0 * delta)
	_sprite.rotation = lerpf(_sprite.rotation, target_rot, 16.0 * delta)
	_sprite.position = _sprite.position.lerp(target_pos, 18.0 * delta)
	var a := 0.25 if cloaked else 1.0
	if _flash_t > 0.0:
		_sprite.modulate = Color(2.5, 2.5, 2.5, a)
	elif _state == S.STAGGERED:
		_sprite.modulate = Color(0.55, 1.0, 1.0, 1.0)
	else:
		_sprite.modulate = Color(1.0, 1.0, 1.0, a)
	if absf(velocity.x) > 10.0:
		_sprite.frame = int((Time.get_ticks_msec() / 1000.0) * 12.0) % 6
	else:
		_sprite.frame = 0
	queue_redraw()


func _fire_kunai(p: Player) -> void:
	var base := Vector2(float(_face), -0.1)
	if p != null:
		base = (p.global_position + Vector2(0, -14) - (global_position + Vector2(0, -16))).normalized()
	for ang in [-0.18, 0.0, 0.18]:
		var dir := base.rotated(ang)
		Projectile.spawn(get_parent(), global_position + Vector2(0, -16), dir * 210.0, 1, false)


func _on_emp() -> void:
	if _state == S.DEAD:
		return
	var was_cloaked := cloaked or _state == S.CLOAK_CHARGE
	cloaked = false
	_dash_hit.set_active(false)
	var bonus := 5 if GameState.has_firmware(&"emp_echo") else 0
	if was_cloaked:
		_state = S.STAGGERED
		_t = 0.0
		_hurtbox.damage_multiplier = 1.75
		_health.damage(14 + bonus)
		EventBus.toast.emit("CLOAK BROKEN - VALKYRIE STAGGERED!")
	else:
		_health.damage(8 + bonus)


func _die() -> void:
	_state = S.DEAD
	cloaked = false
	_dash_hit.set_active(false)
	_hurtbox.enabled = false
	remove_from_group(&"enemy")
	EventBus.boss_hp_changed.emit("", 0, 0)
	defeated.emit()
	ExplosionBlast.spawn_chain(get_parent(), global_position + Vector2(0, -18), 22.0, 3)
	var tw := create_tween()
	tw.tween_property(self, "modulate:a", 0.0, 0.55)
	tw.tween_callback(queue_free)


func _draw() -> void:
	if _state == S.CLOAK_CHARGE:
		draw_line(Vector2(0, -14), Vector2(_face * 110.0, -14), Color(1.0, 0.23, 0.36, 0.55), 1.0)
