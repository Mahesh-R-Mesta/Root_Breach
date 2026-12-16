class_name SecurityTurret
extends Node2D
## Stationary gun. Telegraphs (amber), fires a 3-round burst, cools down.
## Counter: hack it (Lv.1) to flip it to your side for 12 s, or EMP to stun it.
## Uses a fixed pedestal sprite + 360-degree rotating gun head sprite.

enum S { IDLE, TELEGRAPH, FIRING, COOLDOWN, DISABLED }

const RANGE := 170.0
const TELEGRAPH_TIME := 0.45
const BURST := 3
const BURST_GAP := 0.14
const COOLDOWN_TIME := 1.4
const BOLT_SPEED := 170.0
const ALLY_TIME := 12.0
const STUN_TIME := 2.5
const EMP_DAMAGE := 10

const HOSTILE := Color("FF3B5C")
const ALLY := Color("2AF5FF")
const DISABLED_COL := Color("64748B")
const TEX_BASE := preload("res://assets/art/enemies/turret_base.png")
const TEX_HEAD := preload("res://assets/art/enemies/turret_head.png")

var allied: bool = false

var _state: S = S.IDLE
var _t: float = 0.0
var _shots_left: int = 0
var _aim: Vector2 = Vector2.LEFT
var _aim_angle: float = PI
var _ally_left: float = 0.0
var _player: Player
var _threat_target: Node2D = null
var _threat_timer: float = 0.0
var _base_sprite: Sprite2D
var _gun_pivot: Node2D
var _head_sprite: Sprite2D
var _recoil_t: float = 0.0

var _health: HealthComponent
var _hurtbox: HurtboxComponent
var _hackable: HackableComponent
var _emp: EmpReceiverComponent
var _flash_t: float = 0.0


func _ready() -> void:
	add_to_group(&"enemy")

	_base_sprite = Sprite2D.new()
	_base_sprite.texture = TEX_BASE
	_base_sprite.position = Vector2(0, -8)
	add_child(_base_sprite)

	_gun_pivot = Node2D.new()
	_gun_pivot.position = Vector2(0, -11)
	add_child(_gun_pivot)

	_head_sprite = Sprite2D.new()
	_head_sprite.texture = TEX_HEAD
	_head_sprite.offset = Vector2(4, 0)
	_gun_pivot.add_child(_head_sprite)

	_health = HealthComponent.new()
	_health.max_health = 30
	add_child(_health)
	_health.died.connect(_die)

	_hurtbox = HurtboxComponent.new()
	_hurtbox.collision_layer = 8
	_hurtbox.collision_mask = 0
	var hs := CollisionShape2D.new()
	var hr := RectangleShape2D.new()
	hr.size = Vector2(16, 14)
	hs.shape = hr
	hs.position = Vector2(0, -8)
	_hurtbox.add_child(hs)
	add_child(_hurtbox)
	_hurtbox.health = _health
	_hurtbox.hit.connect(_on_hit)

	_hackable = HackableComponent.new()
	_hackable.position = Vector2(0, -9)
	_hackable.hack_level = 1
	_hackable.breach_time = 0.9
	add_child(_hackable)
	_hackable.hacked.connect(_on_hacked)

	_emp = EmpReceiverComponent.new()
	_emp.position = Vector2(0, -9)
	add_child(_emp)
	_emp.emp_hit.connect(_on_emp)


func _physics_process(delta: float) -> void:
	_t += delta
	_flash_t = maxf(0.0, _flash_t - delta)
	if _threat_timer > 0.0:
		_threat_timer -= delta
		if _threat_timer <= 0.0:
			_threat_target = null
	if allied:
		_ally_left -= delta
		if _ally_left <= 0.0:
			_set_allied(false)
	match _state:
		S.IDLE:
			var tgt := _find_target()
			if tgt != null:
				_aim = (tgt.global_position + _target_offset(tgt) - _muzzle_origin()).normalized()
				_state = S.TELEGRAPH
				_t = 0.0
		S.TELEGRAPH:
			var tgt := _find_target()
			if tgt != null:
				_aim = (tgt.global_position + _target_offset(tgt) - _muzzle_origin()).normalized()
			if _t >= TELEGRAPH_TIME:
				_state = S.FIRING
				_shots_left = BURST
				_t = BURST_GAP   # fire first shot immediately
		S.FIRING:
			if _t >= BURST_GAP:
				_t = 0.0
				_shoot()
				_shots_left -= 1
				if _shots_left <= 0:
					_state = S.COOLDOWN
					_t = 0.0
		S.COOLDOWN:
			if _t >= COOLDOWN_TIME:
				_state = S.IDLE
				_t = 0.0
		S.DISABLED:
			if _t >= STUN_TIME:
				_state = S.IDLE
				_t = 0.0
				_hurtbox.damage_multiplier = 1.0
	_recoil_t = maxf(0.0, _recoil_t - delta)
	var desired_ang := _aim.angle()
	if _state == S.DISABLED:
		desired_ang = 0.55 if _aim.x >= 0.0 else PI - 0.55
	_aim_angle = lerp_angle(_aim_angle, desired_ang, minf(1.0, 16.0 * delta))
	_gun_pivot.rotation = _aim_angle
	_head_sprite.flip_v = cos(_aim_angle) < 0.0
	var recoil_px := -3.5 * clampf(_recoil_t / 0.14, 0.0, 1.0)
	_head_sprite.position = Vector2(recoil_px, 0.0)

	var tint := Color.WHITE
	if _flash_t > 0.0:
		tint = Color(2.5, 2.5, 2.5)
	elif allied:
		tint = ALLY
	elif _state == S.DISABLED:
		tint = Color(0.55, 0.65, 0.75)
	_base_sprite.modulate = tint
	_head_sprite.modulate = tint
	queue_redraw()


func _muzzle_origin() -> Vector2:
	return global_position + Vector2(0, -11)


func _target_offset(n: Node2D) -> Vector2:
	if n is SurveillanceDrone or n is UnderwaterDrone or n is NeuralGuardian:
		return Vector2.ZERO
	return Vector2(0, -13)


func _find_target() -> Node2D:
	var best: Node2D = null
	var best_d := 280.0 if allied else RANGE
	if allied:
		for n in get_tree().get_nodes_in_group(&"enemy"):
			var e := n as Node2D
			if e == null or e == self:
				continue
			var d := e.global_position.distance_to(_muzzle_origin())
			if d < best_d:
				best_d = d
				best = e
		return best
	if not allied and _threat_target != null and is_instance_valid(_threat_target) and _threat_target.is_inside_tree():
		if _threat_target is SecurityTurret and not (_threat_target as SecurityTurret).allied:
			_threat_target = null
		elif _threat_target.global_position.distance_to(_muzzle_origin()) <= 280.0:
			return _threat_target
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group(&"player") as Player
	if _player == null or _player.state == Player.State.DEAD:
		return null
	var pd := (_player.global_position + Vector2(0, -13)).distance_to(_muzzle_origin())
	return _player if pd <= RANGE else null


func _shoot() -> void:
	_recoil_t = 0.14
	var dmg := 8 if allied else 1
	var barrel_dir := Vector2.from_angle(_aim_angle)
	Projectile.spawn(get_parent(), _muzzle_origin() + barrel_dir * 17.5, barrel_dir * BOLT_SPEED, dmg, allied, self)
	AudioManager.play_sfx(&"pulse_shot", 0.08)


func _on_hit(hb: HitboxComponent) -> void:
	_flash_t = 0.08
	if not allied and hb is Projectile:
		var src := (hb as Projectile).source
		if src != null and is_instance_valid(src) and src != self:
			_threat_target = src
			_threat_timer = 8.0


func _on_hacked(_hacker: Node) -> void:
	_set_allied(true)
	_ally_left = ALLY_TIME
	EventBus.toast.emit("TURRET OVERRIDDEN")


func _set_allied(value: bool) -> void:
	allied = value
	_hackable.enabled = not value
	_hurtbox.enabled = true
	# Allied turret moves to LAYER_PLAYER (4) so hostile enemies can damage it,
	# while Kael & the turret's own cyan bolts (mask LAYER_ENEMY = 8) never hit it!
	_hurtbox.collision_layer = 4 if value else 8
	_threat_target = null
	_threat_timer = 0.0
	if value:
		remove_from_group(&"enemy")
	else:
		add_to_group(&"enemy")
	_state = S.IDLE
	_t = 0.0


func _on_emp() -> void:
	_state = S.DISABLED
	_t = 0.0
	_hurtbox.damage_multiplier = 1.5
	_health.damage(EMP_DAMAGE)


func _die() -> void:
	remove_from_group(&"enemy")
	_hackable.enabled = false
	_hackable.highlighted = false
	_hurtbox.enabled = false
	GameState.add_charge(15.0)
	ExplosionBlast.spawn(get_parent(), global_position + Vector2(0, -10), 26.0, &"medium")
	queue_free()


func _draw() -> void:
	var dir := Vector2.from_angle(_aim_angle)
	var tip := Vector2(0, -11) + dir * 17.5
	if _recoil_t > 0.08:
		var mf := clampf((_recoil_t - 0.08) / 0.06, 0.0, 1.0)
		draw_circle(tip, 4.5 * mf, ALLY if allied else Color("FFB347"))
		draw_circle(tip, 2.0 * mf, Color.WHITE)
	if _state == S.TELEGRAPH:
		var al := 0.4 + 0.6 * float(int(_t * 18.0) % 2)
		draw_line(tip, Vector2(0, -11) + dir * RANGE, Color(1.0, 0.7, 0.28, al * 0.65), 1.0)
