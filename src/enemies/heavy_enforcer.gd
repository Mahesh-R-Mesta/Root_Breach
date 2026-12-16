class_name HeavyEnforcer
extends CharacterBody2D
## Heavily armored bipedal mech with a frontal energy shield.
## Counters: EMP Burst shatters shield; Cyber Dash behind to strike rear spine
## weak-point (1.5x damage); Lv.2 Override triggers System Crash (armor strip + burst).

enum S { MARCH, WINDUP, SLAM, RECOVER, STUNNED, DEAD }

const GRAVITY := 880.0
const SPEED := 34.0
const WINDUP_TIME := 0.6
const RECOVER_TIME := 0.9
const STUN_TIME := 3.0
const TEX_MARCH := preload("res://assets/art/enemies/heavy_enforcer_march.png")

var shield_up: bool = true
var armor_crashed: bool = false

var _state: S = S.MARCH
var _t: float = 0.0
var _face: int = -1
var _home_x: float = 0.0
var _flash_t: float = 0.0
var _threat_target: Node2D = null
var _threat_timer: float = 0.0
var _sprite: Sprite2D

var _health: HealthComponent
var _hurtbox: HurtboxComponent
var _slam_box: HitboxComponent
var _emp: EmpReceiverComponent
var _hackable: HackableComponent


func _ready() -> void:
	collision_layer = 0
	collision_mask = 1
	add_to_group(&"enemy")
	_home_x = global_position.x

	_sprite = Sprite2D.new()
	_sprite.texture = TEX_MARCH
	_sprite.hframes = 6
	_sprite.position = Vector2(0, -24)
	_sprite.scale = Vector2(0.75, 0.75)
	add_child(_sprite)

	var body := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(24, 38)
	body.shape = rect
	body.position = Vector2(0, -19)
	add_child(body)

	_health = HealthComponent.new()
	_health.max_health = 65
	add_child(_health)
	_health.died.connect(_die)

	_hurtbox = HurtboxComponent.new()
	_hurtbox.collision_layer = 8
	_hurtbox.collision_mask = 0
	var hs := CollisionShape2D.new()
	var hr := RectangleShape2D.new()
	hr.size = Vector2(26, 38)
	hs.shape = hr
	hs.position = Vector2(0, -19)
	_hurtbox.add_child(hs)
	add_child(_hurtbox)
	_hurtbox.health = _health
	_hurtbox.hit.connect(_on_hit)

	_slam_box = HitboxComponent.new()
	_slam_box.collision_layer = 32
	_slam_box.collision_mask = 4
	_slam_box.damage = 2
	_slam_box.knockback = 180.0
	_slam_box.monitoring = false
	var ss := CollisionShape2D.new()
	var sr := RectangleShape2D.new()
	sr.size = Vector2(60, 18)
	ss.shape = sr
	ss.position = Vector2(0, -9)
	_slam_box.add_child(ss)
	add_child(_slam_box)

	_emp = EmpReceiverComponent.new()
	_emp.position = Vector2(0, -20)
	add_child(_emp)
	_emp.emp_hit.connect(_on_emp)

	_hackable = HackableComponent.new()
	_hackable.position = Vector2(0, -24)
	_hackable.hack_level = 2
	_hackable.breach_time = 0.85
	_hackable.enabled = false
	add_child(_hackable)
	_hackable.hacked.connect(_on_system_crash)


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

	var p: Node2D = null
	if _threat_target != null and is_instance_valid(_threat_target) and _threat_target.is_inside_tree():
		if _threat_target is SecurityTurret and not (_threat_target as SecurityTurret).allied:
			_threat_target = null
		else:
			p = _threat_target
	if p == null:
		p = get_tree().get_first_node_in_group(&"player") as Player
	match _state:
		S.MARCH:
			var engage_x := 280.0 if (p != null and p == _threat_target) else 140.0
			if p != null and absf(p.global_position.x - global_position.x) < engage_x:
				var dx := p.global_position.x - global_position.x
				if absf(dx) > 6.0:
					_face = 1 if dx > 0.0 else -1
					velocity.x = _face * SPEED
				else:
					velocity.x = 0.0
				if absf(dx) < 42.0 and absf(p.global_position.y - global_position.y) < 36.0:
					_state = S.WINDUP
					_t = 0.0
					velocity.x = 0.0
			else:
				var offset_x := global_position.x - _home_x
				if offset_x > 36.0 and _face > 0:
					_face = -1
				elif offset_x < -36.0 and _face < 0:
					_face = 1
				elif is_on_wall():
					var wn := get_wall_normal().x
					if wn != 0.0:
						_face = 1 if wn > 0.0 else -1
				velocity.x = _face * SPEED * 0.6
		S.WINDUP:
			velocity.x = 0.0
			if _t >= WINDUP_TIME:
				_state = S.SLAM
				_t = 0.0
				_slam_box.set_active(true)
				EventBus.feedback_requested.emit(&"small", global_position)
		S.SLAM:
			if _t >= 0.14:
				_slam_box.set_active(false)
				_state = S.RECOVER
				_t = 0.0
		S.RECOVER:
			if _t >= RECOVER_TIME:
				_state = S.MARCH
				_t = 0.0
		S.STUNNED:
			velocity.x = 0.0
			if _t >= STUN_TIME:
				_state = S.MARCH
				_t = 0.0
				_hackable.enabled = false
				_hurtbox.damage_multiplier = 1.5 if armor_crashed else 1.0

	move_and_slide()
	_sprite.flip_h = _face < 0
	var target_sc := Vector2(0.75, 0.75)
	var target_rot := 0.0
	var target_pos := Vector2(0.0, -24.0)
	match _state:
		S.MARCH:
			if absf(velocity.x) > 4.0:
				var s := sin(Time.get_ticks_msec() * 0.008)
				target_rot = s * 0.045
				target_pos.y = -24.0 - absf(s) * 1.8
		S.WINDUP:
			target_sc = Vector2(0.68, 0.86)
			target_pos = Vector2(-2.0 * _face + randf_range(-0.9, 0.9), -27.0)
			target_rot = -0.08 * _face
		S.SLAM:
			target_sc = Vector2(0.94, 0.58)
			target_pos = Vector2(2.0 * _face, -18.5)
			target_rot = 0.08 * _face
		S.STUNNED:
			target_rot = -0.10 * _face
			target_pos.x = randf_range(-1.0, 1.0)
	_sprite.scale = _sprite.scale.lerp(target_sc, 16.0 * delta)
	_sprite.rotation = lerpf(_sprite.rotation, target_rot, 16.0 * delta)
	_sprite.position = _sprite.position.lerp(target_pos, 18.0 * delta)
	if _flash_t > 0.0:
		_sprite.modulate = Color(2.5, 2.5, 2.5)
	elif _state == S.STUNNED:
		_sprite.modulate = Color(0.55, 1.0, 1.0)
	elif _state == S.WINDUP:
		_sprite.modulate = Color("FFB347")
	else:
		_sprite.modulate = Color.WHITE
	if absf(velocity.x) > 4.0:
		_sprite.frame = int((Time.get_ticks_msec() / 1000.0) * 6.0) % 6
	else:
		_sprite.frame = 0
	queue_redraw()


func _on_hit(hb: HitboxComponent) -> void:
	var from_front := signf(hb.global_position.x - global_position.x) == float(_face)
	if shield_up and from_front and _state != S.STUNNED:
		# Frontal shield absorbs half damage back (heal 50% of hit immediately)
		_health.heal(int(floor(hb.damage * 0.5)))
	elif not from_front:
		# Rear spine weak point bonus
		_health.damage(int(round(hb.damage * 0.5)))
	_flash_t = 0.08
	if hb is Projectile:
		var src := (hb as Projectile).source
		if src != null and is_instance_valid(src) and src != self:
			_threat_target = src
			_threat_timer = 8.0


func _on_emp() -> void:
	if _state == S.DEAD:
		return
	shield_up = false
	_state = S.STUNNED
	_t = 0.0
	_slam_box.set_active(false)
	_hurtbox.damage_multiplier = 1.5
	_hackable.enabled = true
	var bonus := 5 if GameState.has_firmware(&"emp_echo") else 0
	_health.damage(10 + bonus)


func _on_system_crash(_hacker: Node) -> void:
	armor_crashed = true
	shield_up = false
	_hackable.enabled = false
	_hurtbox.damage_multiplier = 1.75
	_health.damage(20)
	EventBus.toast.emit("ENFORCER SYSTEM CRASH")


func _die() -> void:
	_state = S.DEAD
	_slam_box.set_active(false)
	_hurtbox.enabled = false
	_hackable.enabled = false
	remove_from_group(&"enemy")
	GameState.add_charge(25.0)
	ExplosionBlast.spawn(get_parent(), global_position + Vector2(0, -20), 34.0, &"medium")
	queue_free()


func _draw() -> void:
	# Rear spine weak-point indicator
	draw_rect(Rect2(-14.0 * _face - 1, -28, 3, 12), Color("FFB347"))
	# Frontal riot shield shimmer when active
	if shield_up:
		draw_rect(Rect2(14.0 * _face - 2, -34, 4, 30), Color(0.22, 0.74, 0.97, 0.5))
	# Slam shockwave flash
	if _state == S.SLAM:
		draw_rect(Rect2(-30, -6, 60, 6), Color(1.0, 0.23, 0.36, 0.7))
