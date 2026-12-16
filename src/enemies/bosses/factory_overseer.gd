class_name FactoryOverseer
extends Node2D
## Boss 1: Factory Overseer (MK-IV) — Industrial Core.
## Two-phase gantry-mounted industrial rig.
## Core hook: periodically lowers an Overheat Conduit; hitting it with EMP Burst
## or Splicer-04 Hack jams the cooling valve, exposing the Furnace Core (2x dmg).

signal defeated

enum S { IDLE, CRUSHER_WARN, CRUSHER_SLAM, PLASMA_SWEEP, CONDUIT_OPEN, CORE_EXPOSED, DEAD }

const BOSS_NAME := "FACTORY OVERSEER MK-IV"
const MAX_HP := 180
const TEX_IDLE := preload("res://assets/art/enemies/boss_factory_overseer_idle.png")
const TEX_ATTACK := preload("res://assets/art/enemies/boss_factory_overseer_attack.png")
const TEX_CONDUIT := preload("res://assets/art/enemies/overheat_conduit_sheet.png")
const TEX_VENT := preload("res://assets/art/enemies/floor_furnace_vent_sheet.png")
const TEX_CRUSHER := preload("res://assets/art/enemies/hydraulic_crusher_sheet.png")
const SPRITE_SCALE := Vector2(1.15, 1.15)
const SPRITE_BASE_POS := Vector2(0.0, -55.0)
const CONDUIT_RETRACTED := Vector2(-24.0, -52.0)
const CONDUIT_DEPLOYED := Vector2(-56.0, -24.0)
const VENT_COUNT := 13
const VENT_MIN_X := -444.0
const VENT_MAX_X := -40.0
const VENT_WIDTH := VENT_MAX_X - VENT_MIN_X

var phase: int = 1
var core_exposed: bool = false

var _state: S = S.IDLE
var _t: float = 0.0
var _anim_t: float = 0.0
var _cycle_step: int = 0
var _crusher_x: float = -120.0
var _crusher_y: float = -224.0
var _flash_t: float = 0.0
var _vent_warn: bool = false
var _vent_active: bool = false
var _vent_cool_t: float = 0.0
var _conduit_deploy: float = 0.0
var _sprite: Sprite2D
var _conduit_sprite: Sprite2D
var _crusher_sprite: Sprite2D
var _vent_sprites: Array[Sprite2D] = []

var _health: HealthComponent
var _hurtbox: HurtboxComponent
var _crusher_hit: HitboxComponent
var _conduit_hack: HackableComponent
var _conduit_emp: EmpReceiverComponent


func _ready() -> void:
	add_to_group(&"enemy")

	_sprite = Sprite2D.new()
	_sprite.texture = TEX_IDLE
	_sprite.hframes = 8
	_sprite.frame = 0
	_sprite.scale = SPRITE_SCALE
	_sprite.position = SPRITE_BASE_POS
	add_child(_sprite)

	_conduit_sprite = Sprite2D.new()
	_conduit_sprite.texture = TEX_CONDUIT
	_conduit_sprite.hframes = 6
	_conduit_sprite.frame = 0
	_conduit_sprite.position = CONDUIT_RETRACTED
	_conduit_sprite.visible = false
	add_child(_conduit_sprite)

	_crusher_sprite = Sprite2D.new()
	_crusher_sprite.texture = TEX_CRUSHER
	_crusher_sprite.hframes = 3
	_crusher_sprite.frame = 0
	_crusher_sprite.position = Vector2(_crusher_x, _crusher_y)
	_crusher_sprite.z_index = 4
	_crusher_sprite.visible = false
	add_child(_crusher_sprite)

	# 13 tiled floor furnace vent modules spanning x = -444..-40 (activated in Phase 2)
	for i in range(VENT_COUNT):
		var vs := Sprite2D.new()
		vs.texture = TEX_VENT
		vs.hframes = 8
		vs.frame = 0
		vs.position = Vector2(VENT_MIN_X + 16.0 + float(i) * 31.0, -15.0)
		vs.flip_h = (i % 2 == 1)
		vs.visible = false
		add_child(vs)
		_vent_sprites.append(vs)

	_health = HealthComponent.new()
	_health.max_health = MAX_HP
	add_child(_health)
	_health.changed.connect(_on_hp_changed)
	_health.died.connect(_die)

	# Main chassis / Furnace Core hurtbox
	_hurtbox = HurtboxComponent.new()
	_hurtbox.collision_layer = 8
	_hurtbox.collision_mask = 0
	var hs := CollisionShape2D.new()
	var hr := RectangleShape2D.new()
	hr.size = Vector2(56, 72)
	hs.shape = hr
	hs.position = Vector2(0, -48)
	_hurtbox.add_child(hs)
	add_child(_hurtbox)
	_hurtbox.health = _health
	_hurtbox.damage_multiplier = 0.5   # Armored unless Furnace Core is exposed!
	_hurtbox.hit.connect(func(_hb: HitboxComponent) -> void: _flash_t = 0.08)

	# Hydraulic crusher hitbox (moves horizontally to target player)
	_crusher_hit = HitboxComponent.new()
	_crusher_hit.collision_layer = 32
	_crusher_hit.collision_mask = 4
	_crusher_hit.damage = 2
	_crusher_hit.knockback = 180.0
	_crusher_hit.monitoring = false
	var cs := CollisionShape2D.new()
	var cr := RectangleShape2D.new()
	cr.size = Vector2(44, 48)
	cs.shape = cr
	cs.position = Vector2(0, -24)
	_crusher_hit.add_child(cs)
	add_child(_crusher_hit)

	# Lowerable Overheat Conduit (EMP or Hack exposes the Furnace Core)
	_conduit_hack = HackableComponent.new()
	_conduit_hack.position = Vector2(-56, -24)
	_conduit_hack.hack_level = 1
	_conduit_hack.breach_time = 0.75
	_conduit_hack.enabled = false
	add_child(_conduit_hack)
	_conduit_hack.hacked.connect(func(_h: Node) -> void: expose_core())

	_conduit_emp = EmpReceiverComponent.new()
	_conduit_emp.position = Vector2(-56, -24)
	add_child(_conduit_emp)
	_conduit_emp.emp_hit.connect(func() -> void:
		if _state == S.CONDUIT_OPEN:
			expose_core())

	EventBus.boss_hp_changed.emit(BOSS_NAME, MAX_HP, MAX_HP)


func _exit_tree() -> void:
	EventBus.boss_hp_changed.emit("", 0, 0)


func _on_hp_changed(cur: int, mx: int) -> void:
	EventBus.boss_hp_changed.emit(BOSS_NAME, cur, mx)
	if phase == 1 and cur > 0 and cur <= int(mx * 0.5):
		phase = 2
		EventBus.toast.emit("OVERSEER OVERCLOCKED - PHASE 2")


func expose_core() -> void:
	if _state == S.DEAD:
		return
	core_exposed = true
	_state = S.CORE_EXPOSED
	_t = 0.0
	_conduit_hack.enabled = false
	_conduit_hack.highlighted = false
	_hurtbox.damage_multiplier = 2.0
	EventBus.toast.emit("COOLING JAMMED - FURNACE CORE EXPOSED!")


func _physics_process(delta: float) -> void:
	if _state == S.DEAD:
		return
	_t += delta
	_anim_t += delta
	_flash_t = maxf(0.0, _flash_t - delta)
	var spd := 0.78 if phase == 2 else 1.0
	var p := get_tree().get_first_node_in_group(&"player") as Player

	match _state:
		S.IDLE:
			_vent_warn = false
			_vent_active = false
			if _t >= 1.1 * spd:
				_t = 0.0
				_cycle_step = (_cycle_step + 1) % 3
				if _cycle_step == 1:
					_crusher_x = clampf(p.global_position.x - global_position.x, -260.0, -56.0) if p != null else -140.0
					_state = S.CRUSHER_WARN
				elif _cycle_step == 2:
					_state = S.PLASMA_SWEEP
					_fire_plasma_volley()
				else:
					_state = S.CONDUIT_OPEN
					_conduit_hack.enabled = true
		S.CRUSHER_WARN:
			if _t >= 0.65 * spd:
				_state = S.CRUSHER_SLAM
				_t = 0.0
				_crusher_hit.position = Vector2(_crusher_x, 0.0)
				_crusher_hit.set_active(true)
				AudioManager.play_sfx(&"explosion", 0.14)
				EventBus.feedback_requested.emit(&"medium", global_position)
		S.CRUSHER_SLAM:
			if _t >= 0.35:
				_crusher_hit.set_active(false)
				_state = S.IDLE
				_t = 0.0
		S.PLASMA_SWEEP:
			if phase == 2:
				_vent_warn = _t > 0.10 and _t <= 0.35
				_vent_active = _t > 0.35 and _t < 0.85
				if _vent_active and p != null and p.is_on_floor() and not p.is_phase_dashing():
					var on_ground_floor := absf(p.global_position.y - global_position.y) <= 10.0
					var in_vent_x := p.global_position.x >= global_position.x + VENT_MIN_X and p.global_position.x <= global_position.x + VENT_MAX_X
					if on_ground_floor and in_vent_x:
						var hb := HitboxComponent.new()
						hb.damage = 1
						hb.knockback = 120.0
						hb.global_position = global_position
						p.hurtbox.receive_hit(hb)
						hb.free()
			if _t >= 1.0 * spd:
				if _vent_active:
					_vent_cool_t = 0.30
				_vent_warn = false
				_vent_active = false
				_state = S.IDLE
				_t = 0.0
		S.CONDUIT_OPEN:
			if _t >= 4.0:
				_conduit_hack.enabled = false
				_conduit_hack.highlighted = false
				_state = S.IDLE
				_t = 0.0
		S.CORE_EXPOSED:
			if _t >= 4.2:
				core_exposed = false
				_hurtbox.damage_multiplier = 0.5
				_state = S.IDLE
				_t = 0.0

	_vent_cool_t = maxf(0.0, _vent_cool_t - delta)
	_update_vents()
	_update_crusher(delta)
	_update_conduit(delta)
	_update_sprite()
	queue_redraw()


func _update_crusher(delta: float) -> void:
	if _state == S.CRUSHER_WARN:
		var warn_dur := 0.65 * (0.78 if phase == 2 else 1.0)
		var prog := clampf(_t / maxf(0.01, warn_dur), 0.0, 1.0)
		_crusher_y = move_toward(_crusher_y, -132.0, 520.0 * delta)
		_crusher_sprite.visible = true
		var jitter := sin(_anim_t * 50.0) * (1.8 * prog)
		_crusher_sprite.position = Vector2(_crusher_x + jitter, _crusher_y)
		_crusher_sprite.frame = 1 if (prog > 0.45 and int(_anim_t * 14.0) % 2 == 0) else 0
	elif _state == S.CRUSHER_SLAM:
		_crusher_y = move_toward(_crusher_y, -18.0, 1650.0 * delta)
		_crusher_sprite.visible = true
		_crusher_sprite.position = Vector2(_crusher_x, _crusher_y)
		_crusher_sprite.frame = 2 if _t < 0.22 else 1
	else:
		if _crusher_y > -224.0:
			_crusher_y = move_toward(_crusher_y, -224.0, 420.0 * delta)
			_crusher_sprite.visible = _crusher_y > -220.0
			_crusher_sprite.position = Vector2(_crusher_x, _crusher_y)
			_crusher_sprite.frame = 0
		else:
			_crusher_sprite.visible = false


func _update_vents() -> void:
	var show_vents := phase >= 2 and _state != S.DEAD
	for i in range(_vent_sprites.size()):
		var vs := _vent_sprites[i]
		vs.visible = show_vents
		if not show_vents:
			continue
		if _vent_active:
			var base_f := int(_anim_t * 16.0)
			vs.frame = 2 + ((base_f + i * 2) % 6)
			var sy := 0.96 + 0.14 * sin(_anim_t * 20.0 + float(i) * 1.1)
			vs.scale = Vector2(1.0, sy)
			vs.position.y = -15.0 - (sy - 1.0) * 15.0
			vs.modulate = Color(1.12, 1.04, 0.96, 1.0)
		elif _vent_warn:
			var warn_f := int(_anim_t * 10.0 + float(i)) % 2
			vs.frame = warn_f
			vs.scale = Vector2.ONE
			vs.position.y = -15.0
			var blink := 0.95 + 0.25 * float(warn_f)
			vs.modulate = Color(blink, 0.95, 0.85, 1.0)
		elif _vent_cool_t > 0.0:
			var k := _vent_cool_t / 0.30
			vs.frame = 1 if k > 0.5 else 0
			vs.scale = Vector2.ONE
			vs.position.y = -15.0
			vs.modulate = Color(0.55 + 0.55 * k, 0.48 + 0.42 * k, 0.48 + 0.32 * k, 0.96)
		else:
			vs.frame = 0
			vs.scale = Vector2.ONE
			vs.position.y = -15.0
			vs.modulate = Color(0.50, 0.44, 0.44, 0.92)


func _update_conduit(delta: float) -> void:
	var target := 1.0 if _state == S.CONDUIT_OPEN else 0.0
	var speed := 4.5 if target > _conduit_deploy else 6.0
	_conduit_deploy = move_toward(_conduit_deploy, target, speed * delta)
	if _conduit_deploy <= 0.01:
		_conduit_sprite.visible = false
		return
	_conduit_sprite.visible = true
	var eased := 1.0 - pow(1.0 - _conduit_deploy, 3.0)
	_conduit_sprite.position = CONDUIT_RETRACTED.lerp(CONDUIT_DEPLOYED, eased)
	_conduit_sprite.scale = Vector2(0.75 + 0.25 * eased, 0.75 + 0.25 * eased)
	_conduit_sprite.frame = int(_anim_t * 10.0) % 6
	var pulse := 0.5 + 0.5 * sin(_anim_t * 12.0)
	_conduit_sprite.modulate = Color(1.0 + 0.15 * pulse, 1.0 + 0.15 * pulse, 1.0 + 0.15 * pulse)


func _update_sprite() -> void:
	var scale_mod := Vector2.ONE
	var pos_off := Vector2.ZERO
	match _state:
		S.PLASMA_SWEEP:
			if _sprite.texture != TEX_ATTACK:
				_sprite.texture = TEX_ATTACK
				_sprite.hframes = 9
			var dur := 1.0 * (0.78 if phase == 2 else 1.0)
			_sprite.frame = clampi(int((_t / maxf(0.01, dur)) * 9.0), 0, 8)
			if _sprite.frame >= 5 and _sprite.frame <= 6:
				pos_off.x = 2.5
		S.CRUSHER_WARN:
			if _sprite.texture != TEX_ATTACK:
				_sprite.texture = TEX_ATTACK
				_sprite.hframes = 9
			var warn_dur := 0.65 * (0.78 if phase == 2 else 1.0)
			_sprite.frame = clampi(1 + int((_t / maxf(0.01, warn_dur)) * 3.5), 1, 4)
			scale_mod = Vector2(1.04, 0.96)
		S.CRUSHER_SLAM:
			if _sprite.texture != TEX_ATTACK:
				_sprite.texture = TEX_ATTACK
				_sprite.hframes = 9
			_sprite.frame = clampi(5 + int((_t / 0.35) * 3.0), 5, 7)
			var k := clampf(1.0 - _t / 0.2, 0.0, 1.0)
			scale_mod = Vector2(1.0 + 0.07 * k, 1.0 - 0.06 * k)
			pos_off.y = 3.0 * k
		S.CORE_EXPOSED:
			if _sprite.texture != TEX_ATTACK:
				_sprite.texture = TEX_ATTACK
				_sprite.hframes = 9
			_sprite.frame = 2 + (int(_anim_t * 10.0) % 3)
			pos_off.x = sin(_anim_t * 36.0) * 1.5
		_:
			if _sprite.texture != TEX_IDLE:
				_sprite.texture = TEX_IDLE
				_sprite.hframes = 8
			var fps := 11.0 if phase == 2 else 8.0
			_sprite.frame = int(_anim_t * fps) % 8

	_sprite.scale = SPRITE_SCALE * scale_mod
	_sprite.position = SPRITE_BASE_POS + pos_off
	if _flash_t > 0.0:
		_sprite.modulate = Color(2.4, 2.4, 2.4)
	elif core_exposed:
		var pulse := 0.5 + 0.5 * sin(_anim_t * 14.0)
		_sprite.modulate = Color(1.25 + 0.2 * pulse, 1.15 + 0.15 * pulse, 0.78)
	elif phase == 2:
		_sprite.modulate = Color(1.12, 0.90, 0.86)
	else:
		_sprite.modulate = Color.WHITE


func _fire_plasma_volley() -> void:
	var origin := global_position + Vector2(-28.0, -44.0)
	var speed := 200.0 if phase == 2 else 185.0
	var count := 6 if phase == 2 else 4
	for i in range(count):
		var spread := lerpf(-0.20, 0.16, float(i) / maxf(1.0, float(count - 1)))
		var dir := Vector2(-1.0, spread).normalized()
		var proj := Projectile.spawn(get_parent(), origin, dir * speed, 1, false, self)
		proj.life = 4.5
	var p := get_tree().get_first_node_in_group(&"player") as Player
	if p != null and p.global_position.x < origin.x - 16.0:
		var aim_dir := (p.global_position + Vector2(0.0, -12.0) - origin).normalized()
		var aimed := Projectile.spawn(get_parent(), origin, aim_dir * speed, 1, false, self)
		aimed.life = 4.5


func _die() -> void:
	_state = S.DEAD
	core_exposed = false
	_vent_warn = false
	_vent_active = false
	_vent_cool_t = 0.0
	_crusher_sprite.visible = false
	for vs in _vent_sprites:
		vs.visible = false
	_crusher_hit.set_active(false)
	_hurtbox.enabled = false
	_conduit_hack.enabled = false
	remove_from_group(&"enemy")
	EventBus.boss_hp_changed.emit("", 0, 0)
	defeated.emit()
	ExplosionBlast.spawn_chain(get_parent(), global_position + Vector2(0, -52), 34.0, 4)
	var tw := create_tween()
	tw.tween_property(self, "modulate:a", 0.0, 0.65)
	tw.tween_callback(queue_free)


func _draw() -> void:
	var dark := Color("141923")
	var steel := Color("3B475C")
	var highlight := Color("64748B")
	# Subtle vulnerable aura ring behind sprite when Furnace Core is exposed
	if core_exposed:
		var pulse := 0.5 + 0.5 * sin(_anim_t * 14.0)
		draw_circle(Vector2(-4, -64), 24.0 + pulse * 5.0, Color(1.0, 0.8, 0.15, 0.22 + 0.12 * pulse))
	# Ceiling-mounted telescoping hydraulic piston shaft & crusher drop-zone telegraph
	if _crusher_sprite.visible:
		var shaft_top := -228.0
		var shaft_bot := _crusher_sprite.position.y - 14.0
		var shaft_h := maxf(0.0, shaft_bot - shaft_top)
		if shaft_h > 0.0:
			# Outer hydraulic cylinder + inner chrome piston rod
			draw_rect(Rect2(_crusher_x - 10, shaft_top, 20, minf(shaft_h, 52.0)), dark)
			draw_rect(Rect2(_crusher_x - 8, shaft_top, 16, minf(shaft_h, 50.0)), steel)
			draw_rect(Rect2(_crusher_x - 6, shaft_top, 5, minf(shaft_h, 50.0)), highlight)
			draw_rect(Rect2(_crusher_x - 6, shaft_top, 12, shaft_h), dark)
			draw_rect(Rect2(_crusher_x - 4, shaft_top, 8, shaft_h), highlight)
			draw_rect(Rect2(_crusher_x - 3, shaft_top, 2, shaft_h), Color("CBD5E1"))
	if _state == S.CRUSHER_WARN:
		var blink := 0.5 + 0.5 * float(int(_t * 18.0) % 2)
		# Translucent red-amber laser crush lane + ground target brackets
		draw_rect(Rect2(_crusher_x - 22, _crusher_y + 16.0, 44, -(_crusher_y + 16.0)), Color(1.0, 0.42, 0.14, 0.14 * blink))
		draw_line(Vector2(_crusher_x - 22, _crusher_y + 16.0), Vector2(_crusher_x - 22, 0), Color(1.0, 0.65, 0.22, 0.65 * blink), 1.0)
		draw_line(Vector2(_crusher_x + 22, _crusher_y + 16.0), Vector2(_crusher_x + 22, 0), Color(1.0, 0.65, 0.22, 0.65 * blink), 1.0)
		draw_rect(Rect2(_crusher_x - 22, -4, 44, 4), Color(1.0, 0.72, 0.25, 0.85 * blink))
	elif _state == S.CRUSHER_SLAM and _t < 0.22:
		# Impact dust & molten spark shockwave burst on the floor
		var k := clampf(1.0 - _t / 0.22, 0.0, 1.0)
		var spread := (1.0 - k) * 24.0
		draw_rect(Rect2(_crusher_x - 26.0 - spread, -6.0 * k, 52.0 + spread * 2.0, 6.0 * k), Color(1.0, 0.68, 0.24, 0.65 * k))
		draw_rect(Rect2(_crusher_x - 22.0 - spread * 0.5, -3.0 * k, 44.0 + spread, 3.0 * k), Color(1.0, 0.94, 0.72, 0.85 * k))
	# Articulated armored cable connecting boss to deployed Overheat Conduit sprite
	if _conduit_deploy > 0.01:
		var pod_top := _conduit_sprite.position + Vector2(0.0, -13.0 * _conduit_sprite.scale.y)
		var mid := (CONDUIT_RETRACTED + pod_top) * 0.5 + Vector2(-4.0, -6.0)
		draw_line(CONDUIT_RETRACTED, mid, dark, 5.0)
		draw_line(mid, pod_top, dark, 5.0)
		draw_line(CONDUIT_RETRACTED, mid, highlight, 2.5)
		draw_line(mid, pod_top, highlight, 2.5)
		draw_circle(mid, 2.5, steel)
	# Soft heat-glow halo along floor when Phase 2 furnace vents ignite
	if _vent_warn:
		var blink := 0.45 + 0.55 * float(int(_t * 18.0) % 2)
		draw_rect(Rect2(VENT_MIN_X, -4, VENT_WIDTH, 4), Color(1.0, 0.52, 0.08, 0.28 * blink))
	elif _vent_active:
		var flk := 0.85 + 0.15 * sin(_anim_t * 28.0)
		draw_rect(Rect2(VENT_MIN_X, -24, VENT_WIDTH, 24), Color(1.0, 0.45, 0.06, 0.16 * flk))
		draw_rect(Rect2(VENT_MIN_X, -10, VENT_WIDTH, 10), Color(1.0, 0.72, 0.16, 0.24 * flk))
