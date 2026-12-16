class_name SurveillanceDrone
extends CharacterBody2D
## Flying recon bot. Patrols a lane, locks on with a 0.5 s amber telegraph,
## then fires one bolt. EMP stuns it (cyan, takes 1.5x damage).
## Counter: EMP to interrupt, 2 Pulse Shots, or an aerial slash.

enum S { PATROL, LOCK, COOLDOWN, STUNNED, ALLY, FALLING, DEAD }

const TEX := preload("res://assets/art/enemies/drone_hover_32.png")
const SIGHT_X := 140.0
const SIGHT_Y := 80.0
const LOCK_TIME := 0.5
const COOLDOWN_TIME := 1.8
const STUN_TIME := 2.5
const BOLT_SPEED := 150.0
const EMP_DAMAGE := 10
const PATROL_HALF_WIDTH := 48.0

var _state: S = S.PATROL
var _t: float = 0.0
var _home: Vector2
var _face: int = -1
var _knock: Vector2 = Vector2.ZERO
var _player: Player
var _threat_target: Node2D = null
var _threat_timer: float = 0.0

var _sprite: Sprite2D
var _health: HealthComponent
var _hurtbox: HurtboxComponent
var _contact: HitboxComponent
var _flash: HitFlashComponent
var _emp: EmpReceiverComponent
var _hackable: HackableComponent
var _ally_left: float = 0.0
var _fall_spin: float = 1.0
var _smoke_t: float = 0.0


func _ready() -> void:
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	collision_layer = 0
	collision_mask = 1
	add_to_group(&"enemy")
	_home = global_position

	_sprite = Sprite2D.new()
	_sprite.texture = TEX
	_sprite.hframes = 5
	add_child(_sprite)

	var body := CollisionShape2D.new()
	var bs := CircleShape2D.new()
	bs.radius = 8.0
	body.shape = bs
	add_child(body)

	_health = HealthComponent.new()
	_health.max_health = 20
	add_child(_health)
	_health.died.connect(_die)

	_hurtbox = HurtboxComponent.new()
	_hurtbox.collision_layer = 8
	_hurtbox.collision_mask = 0
	var hs := CollisionShape2D.new()
	var hc := CircleShape2D.new()
	hc.radius = 10.0
	hs.shape = hc
	_hurtbox.add_child(hs)
	add_child(_hurtbox)
	_hurtbox.health = _health
	_hurtbox.hit.connect(_on_hit)

	_contact = HitboxComponent.new()
	_contact.collision_layer = 32
	_contact.collision_mask = 4
	_contact.damage = 1
	_contact.knockback = 120.0
	var cs := CollisionShape2D.new()
	var cc := CircleShape2D.new()
	cc.radius = 9.0
	cs.shape = cc
	_contact.add_child(cs)
	add_child(_contact)

	_flash = HitFlashComponent.new()
	add_child(_flash)
	_flash.setup(_sprite)

	_emp = EmpReceiverComponent.new()
	add_child(_emp)
	_emp.emp_hit.connect(_on_emp)

	_hackable = HackableComponent.new()
	_hackable.hack_level = 2
	_hackable.breach_time = 0.7
	_hackable.enabled = false
	add_child(_hackable)
	_hackable.hacked.connect(_on_override)


func _physics_process(delta: float) -> void:
	if _state == S.DEAD:
		return
	_t += delta
	if _state == S.FALLING:
		velocity.y = minf(velocity.y + 680.0 * delta, 340.0)
		velocity.x = move_toward(velocity.x, 0.0, 45.0 * delta)
		move_and_slide()
		_sprite.rotation += _fall_spin * 11.5 * delta
		_sprite.modulate = Color(1.0, 0.55, 0.25) if int(_t * 24.0) % 2 == 0 else Color(0.45, 0.45, 0.50)
		_smoke_t += delta
		if _smoke_t >= 0.065:
			_smoke_t = 0.0
			VfxBurst.spawn(get_parent(), global_position, Color("FACC15") if randf() > 0.5 else Color("64748B"), 3, 45.0, -30.0, 0.24)
		if get_slide_collision_count() > 0 or is_on_floor() or is_on_wall() or _t >= 1.35:
			_state = S.DEAD
			ExplosionBlast.spawn(get_parent(), global_position, 28.0, &"medium")
			queue_free()
		return
	if _threat_timer > 0.0:
		_threat_timer -= delta
		if _threat_timer <= 0.0:
			_threat_target = null
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group(&"player") as Player

	var active_tgt := _get_hostile_target()
	var target := _home
	match _state:
		S.PATROL:
			var prev_x := global_position.x
			target = _home + Vector2(sin(_t * 0.9) * PATROL_HALF_WIDTH, sin(_t * 2.0) * 3.0)
			_face = 1 if target.x - prev_x > 0.05 else (-1 if target.x - prev_x < -0.05 else _face)
			if active_tgt != null:
				_state = S.LOCK
				_t = 0.0
		S.LOCK:
			target = global_position
			if active_tgt != null:
				_face = 1 if active_tgt.global_position.x > global_position.x else -1
			if _t >= LOCK_TIME:
				_fire(active_tgt)
				_state = S.COOLDOWN
				_t = 0.0
		S.COOLDOWN:
			target = global_position + Vector2(0.0, sin(_t * 4.0) * 0.5)
			if _t >= COOLDOWN_TIME:
				_state = S.PATROL
				_t = 0.0
		S.STUNNED:
			target = Vector2(global_position.x, _home.y + 14.0)
			if _t >= STUN_TIME:
				_end_stun()
		S.ALLY:
			_ally_left -= delta
			target = _home + Vector2(sin(_t * 1.4) * 24.0, cos(_t * 2.0) * 6.0)
			if _ally_left <= 0.0:
				_state = S.PATROL
				add_to_group(&"enemy")
				_sprite.modulate = Color.WHITE
				_health.damage(int(round(_health.max_health * 0.4)))
			elif _t >= 0.8:
				_t = 0.0
				_fire_at_enemy()

	velocity = (target - global_position) * 8.0 + _knock
	_knock = _knock.move_toward(Vector2.ZERO, 600.0 * delta)
	move_and_slide()
	_sprite.flip_h = _face > 0   # concept art faces left
	_sprite.frame = int((Time.get_ticks_msec() / 1000.0) * 7.0) % 5
	queue_redraw()


func _get_hostile_target() -> Node2D:
	if _threat_target != null and is_instance_valid(_threat_target) and _threat_target.is_inside_tree():
		if _threat_target is SecurityTurret and not (_threat_target as SecurityTurret).allied:
			_threat_target = null
		elif _threat_target.global_position.distance_to(global_position) <= 280.0:
			return _threat_target
	return _player if _sees_player() else null


func _sees_player() -> bool:
	if _player == null or _player.state == Player.State.DEAD:
		return false
	var d := _player.global_position + Vector2(0.0, -13.0) - global_position
	if absf(d.x) > SIGHT_X or absf(d.y) > SIGHT_Y:
		return false
	return signf(d.x) == float(_face) or absf(d.x) < 56.0


func _fire(tgt: Node2D = null) -> void:
	var t := tgt if tgt != null else _player
	if t == null or not is_instance_valid(t):
		return
	var aim := (t.global_position + Vector2(0.0, -10.0) - global_position).normalized()
	Projectile.spawn(get_parent(), global_position + aim * 10.0, aim * BOLT_SPEED, 1, false, self)


func _on_hit(hb: HitboxComponent) -> void:
	_flash.flash()
	var dir := signf(global_position.x - hb.global_position.x)
	_knock = Vector2(dir * hb.knockback * 0.6, -20.0)
	if _state != S.ALLY and hb is Projectile:
		var src := (hb as Projectile).source
		if src != null and is_instance_valid(src) and src != self:
			_threat_target = src
			_threat_timer = 8.0
	if _state == S.LOCK:
		_state = S.COOLDOWN   # hits interrupt the telegraph
		_t = 0.0


func _on_emp() -> void:
	if _state in [S.DEAD, S.ALLY]:
		return
	_state = S.STUNNED
	_t = 0.0
	_hurtbox.damage_multiplier = 1.5
	_contact.set_active(false)
	_hackable.enabled = true
	_sprite.modulate = Color(0.55, 1.0, 1.0)
	var bonus := 5 if GameState.has_firmware(&"emp_echo") else 0
	_health.damage(EMP_DAMAGE + bonus)


func _end_stun() -> void:
	_state = S.PATROL
	_t = 0.0
	_hurtbox.damage_multiplier = 1.0
	_contact.set_active(true)
	_hackable.enabled = false
	_hackable.highlighted = false
	_sprite.modulate = Color.WHITE


func _on_override(_hacker: Node) -> void:
	_state = S.ALLY
	_t = 0.0
	_ally_left = 10.0 + (5.0 if GameState.has_firmware(&"overclocked_hijack") else 0.0)
	_hackable.enabled = false
	_hackable.highlighted = false
	_hurtbox.damage_multiplier = 1.0
	remove_from_group(&"enemy")
	_sprite.modulate = Color("2AF5FF")
	EventBus.toast.emit("DRONE HIJACKED")


func _fire_at_enemy() -> void:
	var best: Node2D = null
	var best_d := 200.0
	for n in get_tree().get_nodes_in_group(&"enemy"):
		var e := n as Node2D
		if e == null or e == self:
			continue
		var d := e.global_position.distance_to(global_position)
		if d < best_d:
			best_d = d
			best = e
	if best != null:
		var aim := (best.global_position - global_position).normalized()
		Projectile.spawn(get_parent(), global_position + aim * 10.0, aim * BOLT_SPEED, 10, true)


func _die() -> void:
	if _state in [S.FALLING, S.DEAD]:
		return
	_state = S.FALLING
	_t = 0.0
	_smoke_t = 0.0
	_contact.set_active(false)
	_hurtbox.enabled = false
	_hackable.enabled = false
	_hackable.highlighted = false
	remove_from_group(&"enemy")
	GameState.add_charge(15.0)
	_fall_spin = 1.0 if _knock.x >= 0.0 else -1.0
	velocity = Vector2(clampf(_knock.x * 0.45, -90.0, 90.0), -85.0)
	VfxBurst.spawn(get_parent(), global_position, Color("FF3B5C"), 6, 95.0, 140.0, 0.24)


func _draw() -> void:
	var lock_tgt := _get_hostile_target()
	if _state == S.LOCK and lock_tgt != null:
		var to := to_local(lock_tgt.global_position + Vector2(0.0, -10.0))
		var a := 0.4 + 0.6 * float(int(_t * 16.0) % 2)
		draw_line(Vector2.ZERO, to, Color(1.0, 0.7, 0.28, a), 1.0)
	elif _state == S.STUNNED:
		for i in range(3):
			var p := Vector2(randf_range(-9, 9), randf_range(-9, 9))
			draw_line(p, p + Vector2(randf_range(-4, 4), randf_range(-4, 4)), Color("2AF5FF"), 1.0)
