class_name AbyssalCore
extends CharacterBody2D
## Boss 3: Abyssal Core (Leviathan Drone-Sub) — Submerged Network.
## Autonomous underwater submarine-guardian.
## Core hook: hacking either Sonar Pylon in the chamber reverses its frequency,
## disorienting the Abyssal Core for 4.0s and opening its dorsal Reactor Hatch (2x dmg).

signal defeated

enum S { PATROL, TORPEDO_VOLLEY, CHARGE_WARN, SUB_CHARGE, DISORIENTED, DEAD }

const BOSS_NAME := "ABYSSAL CORE // LEVIATHAN SUB"
const MAX_HP := 200
const TEX_SWIM := preload("res://assets/art/enemies/boss_abyssal_core_swim.png")
const TEX_ATTACK := preload("res://assets/art/enemies/boss_abyssal_core_attack.png")
const BASE_SCALE := Vector2(1.05, 1.05)

var phase: int = 1
var hatch_open: bool = false

var _state: S = S.PATROL
var _t: float = 0.0
var _anim_t: float = 0.0
var _home: Vector2
var _face: int = -1
var _cycle: int = 0
var _flash_t: float = 0.0
var _floor_shock: bool = false
var _sprite: Sprite2D

var _health: HealthComponent
var _hurtbox: HurtboxComponent
var _charge_hit: HitboxComponent
var _emp: EmpReceiverComponent


func _ready() -> void:
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	collision_layer = 0
	collision_mask = 1
	add_to_group(&"enemy")
	_home = global_position

	_sprite = Sprite2D.new()
	_sprite.texture = TEX_SWIM
	_sprite.hframes = 8
	_sprite.frame = 0
	_sprite.scale = BASE_SCALE
	add_child(_sprite)

	var body := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(72, 34)
	body.shape = r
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
	hr.size = Vector2(76, 38)
	hs.shape = hr
	_hurtbox.add_child(hs)
	add_child(_hurtbox)
	_hurtbox.health = _health
	_hurtbox.damage_multiplier = 0.6   # Armored hull unless Sonar Pylon opens Reactor Hatch
	_hurtbox.hit.connect(func(_hb: HitboxComponent) -> void: _flash_t = 0.08)

	_charge_hit = HitboxComponent.new()
	_charge_hit.collision_layer = 32
	_charge_hit.collision_mask = 4
	_charge_hit.damage = 2
	_charge_hit.knockback = 180.0
	_charge_hit.monitoring = false
	var cs := CollisionShape2D.new()
	cs.shape = r.duplicate()
	_charge_hit.add_child(cs)
	add_child(_charge_hit)

	_emp = EmpReceiverComponent.new()
	add_child(_emp)
	_emp.emp_hit.connect(_on_emp)

	EventBus.boss_hp_changed.emit(BOSS_NAME, MAX_HP, MAX_HP)


func _exit_tree() -> void:
	EventBus.boss_hp_changed.emit("", 0, 0)


func _on_hp_changed(cur: int, mx: int) -> void:
	EventBus.boss_hp_changed.emit(BOSS_NAME, cur, mx)
	if phase == 1 and cur > 0 and cur <= int(mx * 0.5):
		phase = 2
		EventBus.toast.emit("ABYSSAL CORE PHASE 2 - SURGE CURRENT")


## Triggered by hacking either Sonar Pylon in the arena.
func disorient() -> void:
	if _state == S.DEAD:
		return
	hatch_open = true
	_state = S.DISORIENTED
	_t = 0.0
	_charge_hit.set_active(false)
	_floor_shock = false
	_hurtbox.damage_multiplier = 2.0
	EventBus.toast.emit("SONAR REVERSED - REACTOR HATCH OPEN!")


func _on_emp() -> void:
	if _state == S.DEAD:
		return
	var bonus := 5 if GameState.has_firmware(&"emp_echo") else 0
	_health.damage(10 + bonus)


func _physics_process(delta: float) -> void:
	if _state == S.DEAD:
		return
	_t += delta
	_anim_t += delta
	_flash_t = maxf(0.0, _flash_t - delta)
	var p := get_tree().get_first_node_in_group(&"player") as Player
	var spd := 0.78 if phase == 2 else 1.0

	match _state:
		S.PATROL:
			_floor_shock = false
			var target := _home + Vector2(sin(_t * 1.1) * 90.0, cos(_t * 1.7) * 24.0)
			_face = 1 if target.x > global_position.x else -1
			velocity = (target - global_position) * 3.0
			if _t >= 2.2 * spd:
				_t = 0.0
				_cycle = (_cycle + 1) % 2
				if _cycle == 1:
					_state = S.TORPEDO_VOLLEY
					_fire_torpedoes(p)
				else:
					_state = S.CHARGE_WARN
					if p != null:
						_face = 1 if p.global_position.x >= global_position.x else -1
		S.TORPEDO_VOLLEY:
			velocity = velocity.move_toward(Vector2.ZERO, 200.0 * delta)
			if _t >= 0.85 * spd:
				_state = S.PATROL
				_t = 0.0
		S.CHARGE_WARN:
			velocity = Vector2.ZERO
			if _t >= 0.7 * spd:
				_state = S.SUB_CHARGE
				_t = 0.0
				_charge_hit.set_active(true)
				velocity = Vector2(_face * 240.0, 0.0)
				_floor_shock = (phase == 2)
		S.SUB_CHARGE:
			if _floor_shock and p != null and p.global_position.y > 218.0 and not p.is_phase_dashing():
				var hb := HitboxComponent.new()
				hb.damage = 1
				hb.knockback = 100.0
				hb.global_position = p.global_position + Vector2(0, 10)
				p.hurtbox.receive_hit(hb)
				hb.free()
			if _t >= 0.95 or is_on_wall():
				_charge_hit.set_active(false)
				_floor_shock = false
				_state = S.PATROL
				_t = 0.0
		S.DISORIENTED:
			velocity = Vector2(0.0, sin(_t * 5.0) * 14.0)
			if _t >= 4.0:
				hatch_open = false
				_hurtbox.damage_multiplier = 0.6
				_state = S.PATROL
				_t = 0.0

	move_and_slide()
	_sprite.flip_h = _face > 0
	var target_sc := BASE_SCALE
	var target_rot := clampf(velocity.y * 0.0025 * float(_face), -0.18, 0.18)
	var target_pos := Vector2.ZERO
	match _state:
		S.TORPEDO_VOLLEY:
			if _sprite.texture != TEX_ATTACK:
				_sprite.texture = TEX_ATTACK
				_sprite.hframes = 9
			var dur := 0.85 * spd
			_sprite.frame = clampi(int((_t / maxf(0.01, dur)) * 9.0), 0, 8)
			if _sprite.frame >= 1 and _sprite.frame <= 3:
				target_pos = Vector2(-3.5 * _face, 0.0)
		S.CHARGE_WARN:
			if _sprite.texture != TEX_ATTACK:
				_sprite.texture = TEX_ATTACK
				_sprite.hframes = 9
			_sprite.frame = 1 + (int(_anim_t * 14.0) % 2)
			target_sc = BASE_SCALE * Vector2(0.94, 1.05)
			target_pos = Vector2(-3.0 * _face + randf_range(-0.8, 0.8), randf_range(-0.8, 0.8))
		S.SUB_CHARGE:
			if _sprite.texture != TEX_ATTACK:
				_sprite.texture = TEX_ATTACK
				_sprite.hframes = 9
			_sprite.frame = 2 + (int(_anim_t * 16.0) % 3)
			target_sc = BASE_SCALE * Vector2(1.08, 0.92)
		S.DISORIENTED:
			if _sprite.texture != TEX_SWIM:
				_sprite.texture = TEX_SWIM
				_sprite.hframes = 8
			_sprite.frame = int(_anim_t * 5.0) % 8
			target_rot = sin(_t * 6.5) * 0.14
			target_pos = Vector2(sin(_anim_t * 24.0) * 1.2, 0.0)
		_:
			if _sprite.texture != TEX_SWIM:
				_sprite.texture = TEX_SWIM
				_sprite.hframes = 8
			var fps := 12.0 if phase == 2 else 9.0
			_sprite.frame = int(_anim_t * fps) % 8
	_sprite.scale = _sprite.scale.lerp(target_sc, 14.0 * delta)
	_sprite.rotation = lerpf(_sprite.rotation, target_rot, 12.0 * delta)
	_sprite.position = _sprite.position.lerp(target_pos, 16.0 * delta)
	if _flash_t > 0.0:
		_sprite.modulate = Color(2.5, 2.5, 2.5)
	elif hatch_open:
		var pulse := 0.5 + 0.5 * sin(_anim_t * 14.0)
		_sprite.modulate = Color(0.75 + 0.25 * pulse, 1.15, 1.25)
	elif _state == S.CHARGE_WARN:
		_sprite.modulate = Color(1.18, 0.92, 0.72)
	else:
		_sprite.modulate = Color.WHITE
	queue_redraw()


func _fire_torpedoes(p: Player) -> void:
	var base := Vector2(float(_face), 0.1)
	if p != null:
		base = (p.global_position + Vector2(0, -14) - global_position).normalized()
		if absf(p.global_position.x - global_position.x) > 8.0:
			_face = 1 if p.global_position.x >= global_position.x else -1
	var count := 4 if phase == 2 else 3
	for i in range(count):
		var spread := lerpf(-0.26, 0.26, float(i) / maxf(1.0, float(count - 1)))
		var proj := Projectile.spawn(get_parent(), global_position + base * 34.0, base.rotated(spread) * 180.0, 1, false, self)
		proj.life = 4.5
	AudioManager.play_sfx(&"pulse_shot", 0.10)


func _die() -> void:
	_state = S.DEAD
	hatch_open = false
	_charge_hit.set_active(false)
	_hurtbox.enabled = false
	remove_from_group(&"enemy")
	EventBus.boss_hp_changed.emit("", 0, 0)
	defeated.emit()
	ExplosionBlast.spawn_chain(get_parent(), global_position, 36.0, 4)
	var tw := create_tween()
	tw.tween_property(self, "modulate:a", 0.0, 0.65)
	tw.tween_callback(queue_free)


func _draw() -> void:
	# Animated underwater propeller bubble trail behind submarine tail
	var tail_x := -42.0 * float(_face)
	var b_count := 6 if _state == S.SUB_CHARGE else 4
	for i in range(b_count):
		var phase_b := fmod(_anim_t * (2.6 if _state == S.SUB_CHARGE else 1.5) + float(i) / float(b_count), 1.0)
		var bx := tail_x - float(_face) * (4.0 + phase_b * (34.0 if _state == S.SUB_CHARGE else 18.0))
		var by := sin(_anim_t * 6.0 + float(i) * 2.1) * 4.0 - phase_b * 10.0
		var br := lerpf(2.8, 1.0, phase_b)
		draw_circle(Vector2(bx, by), br, Color(0.65, 0.94, 1.0, (1.0 - phase_b) * 0.55))
	# Exposed dorsal Reactor Hatch glow + disorientation arcs when Sonar Pylon is hacked
	if hatch_open:
		var p := 0.5 + 0.5 * sin(_anim_t * 14.0)
		draw_circle(Vector2(0, -20), 12.0 + p * 4.0, Color(1.0, 0.85, 0.2, 0.25 + 0.15 * p))
		draw_circle(Vector2(0, -20), 5.0 + p * 2.0, Color(0.2, 0.96, 1.0, 0.75))
	# Forward charge laser warning beam
	if _state == S.CHARGE_WARN:
		var blink := 0.45 + 0.55 * float(int(_t * 20.0) % 2)
		draw_line(Vector2(38.0 * _face, 4.0), Vector2(220.0 * _face, 4.0), Color(1.0, 0.72, 0.24, 0.75 * blink), 2.0)
