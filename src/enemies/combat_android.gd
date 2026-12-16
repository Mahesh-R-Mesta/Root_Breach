class_name CombatAndroid
extends CharacterBody2D
## Lean humanoid melee bot. Patrols, advances on Kael, telegraphs a 2-hit lunge
## slash. EMP stuns it; Network Override (Lv.2) hijacks it as a cyan ally for
## 10s (+5s with Overclocked Hijack), attacking hostile bots before short-circuiting.

enum S { PATROL, CHASE, TELEGRAPH, LUNGE, RECOVER, STUNNED, ALLY, DEAD }

const GRAVITY := 880.0
const SPEED := 68.0
const LUNGE_SPEED := 195.0
const SIGHT_X := 130.0
const ATTACK_RANGE := 38.0
const TELEGRAPH_TIME := 0.42
const LUNGE_TIME := 0.22
const RECOVER_TIME := 0.55
const STUN_TIME := 2.5
const ALLY_TIME := 10.0
const TEX_WALK := preload("res://assets/art/enemies/combat_android_walk.png")

var _state: S = S.PATROL
var _t: float = 0.0
var _face: int = -1
var _home_x: float = 0.0
var _ally_left: float = 0.0
var _flash_t: float = 0.0
var _threat_target: Node2D = null
var _threat_timer: float = 0.0
var _sprite: Sprite2D

var _health: HealthComponent
var _hurtbox: HurtboxComponent
var _slash: HitboxComponent
var _emp: EmpReceiverComponent
var _hackable: HackableComponent


func _ready() -> void:
	collision_layer = 0
	collision_mask = 1
	add_to_group(&"enemy")
	_home_x = global_position.x

	_sprite = Sprite2D.new()
	_sprite.texture = TEX_WALK
	_sprite.hframes = 6
	_sprite.position = Vector2(0, -18)
	_sprite.scale = Vector2(0.75, 0.75)
	add_child(_sprite)

	var body := CollisionShape2D.new()
	var cap := CapsuleShape2D.new()
	cap.radius = 6.0
	cap.height = 26.0
	body.shape = cap
	body.position = Vector2(0, -13)
	add_child(body)

	_health = HealthComponent.new()
	_health.max_health = 32
	add_child(_health)
	_health.died.connect(_die)

	_hurtbox = HurtboxComponent.new()
	_hurtbox.collision_layer = 8
	_hurtbox.collision_mask = 0
	var hs := CollisionShape2D.new()
	var hr := RectangleShape2D.new()
	hr.size = Vector2(14, 26)
	hs.shape = hr
	hs.position = Vector2(0, -13)
	_hurtbox.add_child(hs)
	add_child(_hurtbox)
	_hurtbox.health = _health
	_hurtbox.hit.connect(_on_hit)

	_slash = HitboxComponent.new()
	_slash.collision_layer = 32
	_slash.collision_mask = 4
	_slash.damage = 1
	_slash.knockback = 130.0
	_slash.monitoring = false
	var ss := CollisionShape2D.new()
	var sr := RectangleShape2D.new()
	sr.size = Vector2(20, 18)
	ss.shape = sr
	ss.position = Vector2(12, -14)
	_slash.add_child(ss)
	add_child(_slash)

	_emp = EmpReceiverComponent.new()
	_emp.position = Vector2(0, -14)
	add_child(_emp)
	_emp.emp_hit.connect(_on_emp)

	_hackable = HackableComponent.new()
	_hackable.position = Vector2(0, -16)
	_hackable.hack_level = 2
	_hackable.breach_time = 0.7
	_hackable.enabled = false
	add_child(_hackable)
	_hackable.hacked.connect(_on_override)


func _physics_process(delta: float) -> void:
	if _state == S.DEAD:
		return
	_t += delta
	_flash_t = maxf(0.0, _flash_t - delta)
	if _threat_timer > 0.0:
		_threat_timer -= delta
		if _threat_timer <= 0.0:
			_threat_target = null
	velocity.y = minf(velocity.y + GRAVITY * delta, 320.0)

	match _state:
		S.PATROL:
			var offset_x := global_position.x - _home_x
			if offset_x > 44.0 and _face > 0:
				_face = -1
			elif offset_x < -44.0 and _face < 0:
				_face = 1
			elif is_on_wall():
				var wn := get_wall_normal().x
				if wn != 0.0:
					_face = 1 if wn > 0.0 else -1
			velocity.x = _face * SPEED * 0.55
			if _find_hostile_player() != null:
				_state = S.CHASE
				_t = 0.0
		S.CHASE:
			var p := _find_hostile_player()
			if p == null:
				_state = S.PATROL
			else:
				var dx := p.global_position.x - global_position.x
				if absf(dx) > 6.0:
					_face = 1 if dx > 0.0 else -1
					velocity.x = _face * SPEED
				else:
					velocity.x = 0.0
				if absf(dx) <= ATTACK_RANGE and absf(p.global_position.y - global_position.y) < 28.0:
					_state = S.TELEGRAPH
					_t = 0.0
					velocity.x = 0.0
		S.TELEGRAPH:
			velocity.x = 0.0
			if _t >= TELEGRAPH_TIME:
				_state = S.LUNGE
				_t = 0.0
				_slash.get_child(0).position = Vector2(12.0 * _face, -14.0)
				_slash.set_active(true)
		S.LUNGE:
			velocity.x = _face * LUNGE_SPEED
			if _t >= LUNGE_TIME:
				_slash.set_active(false)
				_state = S.RECOVER
				_t = 0.0
		S.RECOVER:
			velocity.x = move_toward(velocity.x, 0.0, 500.0 * delta)
			if _t >= RECOVER_TIME:
				_state = S.PATROL
				_t = 0.0
		S.STUNNED:
			velocity.x = move_toward(velocity.x, 0.0, 400.0 * delta)
			if _t >= STUN_TIME:
				_end_stun()
		S.ALLY:
			_tick_ally(delta)

	move_and_slide()
	_sprite.flip_h = _face < 0
	var base_sc := Vector2(0.75, 0.75)
	var target_sc := base_sc
	var target_rot := 0.0
	var target_pos := Vector2(0.0, -18.0)
	match _state:
		S.PATROL, S.CHASE, S.ALLY:
			if absf(velocity.x) > 6.0:
				var spd_m := 1.0 if _state == S.CHASE else 0.55
				target_rot = 0.07 * _face * spd_m
				target_pos.y = -18.0 - absf(sin(Time.get_ticks_msec() * 0.012)) * 1.6
		S.TELEGRAPH:
			target_sc = Vector2(0.84, 0.65)
			target_pos = Vector2(-3.5 * _face + randf_range(-0.8, 0.8), -16.0)
			target_rot = -0.10 * _face
		S.LUNGE:
			target_sc = Vector2(0.92, 0.64)
			target_pos = Vector2(3.0 * _face, -17.0)
			target_rot = 0.16 * _face
		S.STUNNED:
			target_rot = -0.12 * _face
			target_pos.x = randf_range(-1.0, 1.0)
	_sprite.scale = _sprite.scale.lerp(target_sc, 18.0 * delta)
	_sprite.rotation = lerpf(_sprite.rotation, target_rot, 18.0 * delta)
	_sprite.position = _sprite.position.lerp(target_pos, 20.0 * delta)
	if _flash_t > 0.0:
		_sprite.modulate = Color(2.5, 2.5, 2.5)
	elif _state == S.ALLY:
		_sprite.modulate = Color("2AF5FF")
	elif _state == S.STUNNED:
		_sprite.modulate = Color(0.55, 1.0, 1.0)
	elif _state == S.TELEGRAPH:
		_sprite.modulate = Color("FFB347")
	else:
		_sprite.modulate = Color.WHITE
	if absf(velocity.x) > 6.0:
		_sprite.frame = int((Time.get_ticks_msec() / 1000.0) * 8.0) % 6
	else:
		_sprite.frame = 0
	queue_redraw()


func _tick_ally(delta: float) -> void:
	_ally_left -= delta
	if _ally_left <= 0.0:
		# Short-circuit for 40% max HP damage on override expiry
		_set_ally(false)
		_health.damage(int(round(_health.max_health * 0.4)))
		return
	var target := _find_nearest_enemy()
	if target == null:
		velocity.x = 0.0
		return
	var dx := target.global_position.x - global_position.x
	if absf(dx) > 6.0:
		_face = 1 if dx > 0.0 else -1
	if absf(dx) > 22.0:
		velocity.x = _face * SPEED * 1.15
	else:
		velocity.x = 0.0
		if _t >= 0.55:
			_t = 0.0
			Projectile.spawn(get_parent(), global_position + Vector2(10.0 * _face, -14.0), Vector2(240.0 * _face, 0.0), 10, true)


func _find_hostile_player() -> Node2D:
	if _threat_target != null and is_instance_valid(_threat_target) and _threat_target.is_inside_tree():
		if _threat_target is SecurityTurret and not (_threat_target as SecurityTurret).allied:
			_threat_target = null
		else:
			return _threat_target
	var p := get_tree().get_first_node_in_group(&"player") as Player
	if p == null or p.state == Player.State.DEAD:
		return null
	if absf(p.global_position.x - global_position.x) <= SIGHT_X and absf(p.global_position.y - global_position.y) <= 48.0:
		return p
	return null


func _find_nearest_enemy() -> Node2D:
	var best: Node2D = null
	var best_d := 220.0
	for n in get_tree().get_nodes_in_group(&"enemy"):
		var e := n as Node2D
		if e == null or e == self:
			continue
		var d := e.global_position.distance_to(global_position)
		if d < best_d:
			best_d = d
			best = e
	return best


func _on_hit(hb: HitboxComponent) -> void:
	_flash_t = 0.08
	var dir := signf(global_position.x - hb.global_position.x)
	velocity.x = dir * hb.knockback * 0.6
	if _state != S.ALLY and hb is Projectile:
		var src := (hb as Projectile).source
		if src != null and is_instance_valid(src) and src != self:
			_threat_target = src
			_threat_timer = 8.0
			if _state == S.PATROL:
				_state = S.CHASE
				_t = 0.0


func _on_emp() -> void:
	if _state in [S.DEAD, S.ALLY]:
		return
	_state = S.STUNNED
	_t = 0.0
	_slash.set_active(false)
	_hurtbox.damage_multiplier = 1.5
	_hackable.enabled = true
	var bonus := 5 if GameState.has_firmware(&"emp_echo") else 0
	_health.damage(10 + bonus)


func _end_stun() -> void:
	_state = S.PATROL
	_t = 0.0
	_hurtbox.damage_multiplier = 1.0
	_hackable.enabled = false
	_hackable.highlighted = false


func _on_override(_hacker: Node) -> void:
	_set_ally(true)
	_ally_left = ALLY_TIME + (5.0 if GameState.has_firmware(&"overclocked_hijack") else 0.0)
	EventBus.toast.emit("ANDROID HIJACKED")


func _set_ally(value: bool) -> void:
	_hackable.enabled = false
	_hackable.highlighted = false
	_hurtbox.damage_multiplier = 1.0
	if value:
		_state = S.ALLY
		_t = 0.0
		remove_from_group(&"enemy")
		_hurtbox.enabled = false
	else:
		_state = S.PATROL
		add_to_group(&"enemy")
		_hurtbox.enabled = true


func _die() -> void:
	_state = S.DEAD
	_slash.set_active(false)
	_hurtbox.enabled = false
	_hackable.enabled = false
	remove_from_group(&"enemy")
	GameState.add_charge(16.0)
	ExplosionBlast.spawn(get_parent(), global_position + Vector2(0, -14), 22.0, &"small")
	queue_free()


func _draw() -> void:
	if _state == S.TELEGRAPH:
		draw_line(Vector2(6.0 * _face, -14.0), Vector2(22.0 * _face, -14.0), Color("FF3B5C"), 2.0)
	elif _state == S.LUNGE:
		draw_arc(Vector2(10.0 * _face, -14.0), 14.0, -0.9 if _face > 0 else PI - 0.9, 0.9 if _face > 0 else PI + 0.9, 12, Color("FF3B5C"), 2.5, true)
	elif _state == S.STUNNED:
		for i in range(3):
			var p := Vector2(randf_range(-8, 8), randf_range(-24, -6))
			draw_line(p, p + Vector2(randf_range(-4, 4), randf_range(-4, 4)), Color("2AF5FF"), 1.0)
