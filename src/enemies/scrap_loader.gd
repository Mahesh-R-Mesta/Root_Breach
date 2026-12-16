class_name ScrapLoader
extends CharacterBody2D
## Squat wheeled industrial welder bot. Rolls slowly, emits a telegraphed
## short-range flame arc; EMP stalls its furnace core.

enum S { ROLL, TELEGRAPH, FLAME, STUNNED, DEAD }

const GRAVITY := 880.0
const STUN_TIME := 2.5
const TEX_LOADER := preload("res://assets/art/enemies/scrap_loader_anim.png")
const TEX_FLAME := preload("res://assets/art/enemies/flame_jet_sheet.png")

var _state: S = S.ROLL
var _t: float = 0.0
var _face: int = -1
var _home_x: float = 0.0
var _flash_t: float = 0.0
var _flame_fade_t: float = 0.0
var _sprite: Sprite2D
var _flame_sprite: Sprite2D

var _health: HealthComponent
var _hurtbox: HurtboxComponent
var _flame_box: HitboxComponent
var _emp: EmpReceiverComponent


func _ready() -> void:
	collision_layer = 0
	collision_mask = 1
	add_to_group(&"enemy")
	_home_x = global_position.x

	_sprite = Sprite2D.new()
	_sprite.texture = TEX_LOADER
	_sprite.hframes = 4
	_sprite.position = Vector2(0, -13)
	_sprite.scale = Vector2(0.72, 0.72)
	add_child(_sprite)

	_flame_sprite = Sprite2D.new()
	_flame_sprite.texture = TEX_FLAME
	_flame_sprite.hframes = 6
	_flame_sprite.frame = 0
	_flame_sprite.z_index = 2
	_flame_sprite.visible = false
	add_child(_flame_sprite)

	var body := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(20, 18)
	body.shape = r
	body.position = Vector2(0, -9)
	add_child(body)

	_health = HealthComponent.new()
	_health.max_health = 35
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
	_hurtbox.hit.connect(func(_hb: HitboxComponent) -> void: _flash_t = 0.08)

	_flame_box = HitboxComponent.new()
	_flame_box.collision_layer = 32
	_flame_box.collision_mask = 4
	_flame_box.damage = 1
	_flame_box.knockback = 100.0
	_flame_box.monitoring = false
	var fs := CollisionShape2D.new()
	var fr := RectangleShape2D.new()
	fr.size = Vector2(26, 14)
	fs.shape = fr
	fs.position = Vector2(20, -10)
	_flame_box.add_child(fs)
	add_child(_flame_box)

	_emp = EmpReceiverComponent.new()
	_emp.position = Vector2(0, -10)
	add_child(_emp)
	_emp.emp_hit.connect(_on_emp)


func _physics_process(delta: float) -> void:
	if _state == S.DEAD:
		return
	_t += delta
	_flash_t = maxf(0.0, _flash_t - delta)
	_flame_fade_t = maxf(0.0, _flame_fade_t - delta)
	velocity.y = minf(velocity.y + GRAVITY * delta, 320.0)

	var p := get_tree().get_first_node_in_group(&"player") as Player
	match _state:
		S.ROLL:
			var offset_x := global_position.x - _home_x
			if offset_x > 48.0 and _face > 0:
				_face = -1
			elif offset_x < -48.0 and _face < 0:
				_face = 1
			elif is_on_wall():
				var wn := get_wall_normal().x
				if wn != 0.0:
					_face = 1 if wn > 0.0 else -1
			velocity.x = _face * 36.0
			if p != null and absf(p.global_position.x - global_position.x) < 46.0 and absf(p.global_position.y - global_position.y) < 28.0:
				var dx := p.global_position.x - global_position.x
				if absf(dx) > 4.0:
					_face = 1 if dx > 0.0 else -1
				_state = S.TELEGRAPH
				_t = 0.0
				velocity.x = 0.0
		S.TELEGRAPH:
			velocity.x = 0.0
			if _t >= 0.45:
				_state = S.FLAME
				_t = 0.0
				_flame_box.get_child(0).position = Vector2(20.0 * _face, -10.0)
				_flame_box.set_active(true)
		S.FLAME:
			if _t >= 0.5:
				_flame_box.set_active(false)
				_flame_fade_t = 0.14
				_state = S.ROLL
				_t = 0.0
		S.STUNNED:
			velocity.x = 0.0
			if _t >= STUN_TIME:
				_state = S.ROLL
				_hurtbox.damage_multiplier = 1.0

	move_and_slide()
	_sprite.flip_h = _face < 0
	var target_sc := Vector2(0.72, 0.72)
	var target_rot := 0.0
	var target_pos := Vector2(0.0, -13.0)
	if _state == S.ROLL and absf(velocity.x) > 4.0:
		_sprite.frame = int((Time.get_ticks_msec() / 1000.0) * 9.0) % 4
		target_rot = 0.03 * _face
	elif _state == S.TELEGRAPH:
		_sprite.frame = int(_t * 14.0) % 4
		target_sc = Vector2(0.80, 0.64)
		target_pos = Vector2(-1.5 * _face + randf_range(-0.6, 0.6), -11.5)
	elif _state == S.FLAME:
		_sprite.frame = 1 + (int(_t * 16.0) % 2)
		target_sc = Vector2(0.68, 0.76)
		target_pos = Vector2(-2.5 * _face + randf_range(-0.5, 0.5), -13.5)
	else:
		_sprite.frame = 0
	_sprite.scale = _sprite.scale.lerp(target_sc, 16.0 * delta)
	_sprite.rotation = lerpf(_sprite.rotation, target_rot, 16.0 * delta)
	_sprite.position = _sprite.position.lerp(target_pos, 18.0 * delta)
	if _flash_t > 0.0:
		_sprite.modulate = Color(2.5, 2.5, 2.5)
	elif _state == S.STUNNED:
		_sprite.modulate = Color(0.55, 1.0, 1.0)
	elif _state == S.TELEGRAPH:
		_sprite.modulate = Color("FFB347")
	else:
		_sprite.modulate = Color.WHITE
	_update_flame_sprite()


func _update_flame_sprite() -> void:
	_flame_sprite.flip_h = _face < 0
	if _state == S.TELEGRAPH:
		_flame_sprite.visible = true
		_flame_sprite.frame = 0
		var pulse := 0.65 + 0.30 * absf(sin(_t * 24.0))
		_flame_sprite.scale = Vector2(pulse, pulse)
		_flame_sprite.position = Vector2((10.0 + 18.0 * pulse) * _face, -13.0)
		_flame_sprite.modulate = Color(1.1, 1.0, 0.9, 0.95)
	elif _state == S.FLAME:
		_flame_sprite.visible = true
		_flame_sprite.frame = 1 + (int(_t * 18.0) % 4)
		var sy := 0.94 + 0.14 * sin(_t * 34.0)
		_flame_sprite.scale = Vector2(1.0, sy)
		_flame_sprite.position = Vector2(28.0 * _face, -13.0 + randf_range(-0.5, 0.5))
		_flame_sprite.modulate = Color(1.12, 1.05, 0.96, 1.0)
	elif _flame_fade_t > 0.0:
		_flame_sprite.visible = true
		_flame_sprite.frame = 5
		_flame_sprite.scale = Vector2.ONE
		_flame_sprite.position = Vector2(28.0 * _face, -13.0)
		_flame_sprite.modulate = Color(1.0, 0.95, 0.9, _flame_fade_t / 0.14)
	else:
		_flame_sprite.visible = false


func _on_emp() -> void:
	if _state == S.DEAD:
		return
	_state = S.STUNNED
	_t = 0.0
	_flame_box.set_active(false)
	_hurtbox.damage_multiplier = 1.5
	var bonus := 5 if GameState.has_firmware(&"emp_echo") else 0
	_health.damage(10 + bonus)


func _die() -> void:
	_state = S.DEAD
	_flame_box.set_active(false)
	_flame_sprite.visible = false
	_hurtbox.enabled = false
	remove_from_group(&"enemy")
	GameState.add_charge(15.0)
	ExplosionBlast.spawn(get_parent(), global_position + Vector2(0, -10), 28.0, &"medium")
	queue_free()
