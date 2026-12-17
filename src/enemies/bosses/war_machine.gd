class_name WarMachine
extends CharacterBody2D
## Boss 4: War Machine (Bastion-07) — Autonomous Warzone.
## Heavily armored quadrupedal artillery walker.
## Core hook: flanking Magnetic Walls let Kael climb above mortar blasts and
## Override Bastion-07's shoulder turrets (Lv.2 Hack or EMP during overheat) to
## fire into its own backplate for 40 burst dmg + 2.0x armor-strip window!

signal defeated

enum S { MARCH, MORTAR_WARN, MORTAR_BLAST, GATLING, TURRET_EXPOSED, CRASHED, DEAD }

const BOSS_NAME := "WAR MACHINE // BASTION-07"
const MAX_HP := 240
const GRAVITY := 880.0
const TEX_MARCH := preload("res://assets/art/enemies/boss_war_machine_march.png")
const TEX_ATTACK := preload("res://assets/art/enemies/boss_war_machine_attack.png")
const TEX_MORTAR_BLAST := preload("res://assets/art/enemies/mortar_blast_sheet.png")
const BASE_SCALE := Vector2(1.05, 1.05)
const BASE_POS := Vector2(0.0, -34.5)

var phase: int = 1
var armor_stripped: bool = false

var _state: S = S.MARCH
var _t: float = 0.0
var _anim_t: float = 0.0
var _face: int = -1
var _cycle: int = 0
var _shots_left: int = 0
var _mortar_xs: Array[float] = []
var _mortar_sprites: Array[Sprite2D] = []
var _flash_t: float = 0.0
var _recoil_t: float = 0.0
var _sprite: Sprite2D

var _health: HealthComponent
var _hurtbox: HurtboxComponent
var _turret_hack: HackableComponent
var _emp: EmpReceiverComponent


func _ready() -> void:
	collision_layer = 0
	collision_mask = 1
	add_to_group(&"enemy")

	_sprite = Sprite2D.new()
	_sprite.texture = TEX_MARCH
	_sprite.hframes = 8
	_sprite.frame = 0
	_sprite.scale = BASE_SCALE
	_sprite.position = BASE_POS
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(_sprite)

	var body := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(64, 52)
	body.shape = r
	body.position = Vector2(0, -26)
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
	hr.size = Vector2(68, 54)
	hs.shape = hr
	hs.position = Vector2(0, -27)
	_hurtbox.add_child(hs)
	add_child(_hurtbox)
	_hurtbox.health = _health
	_hurtbox.damage_multiplier = 0.65   # Heavy military plating unless turrets overridden
	_hurtbox.hit.connect(func(_hb: HitboxComponent) -> void: _flash_t = 0.08)

	_turret_hack = HackableComponent.new()
	_turret_hack.position = Vector2(0, -56)
	_turret_hack.hack_level = 2
	_turret_hack.breach_time = 0.75
	_turret_hack.enabled = false
	add_child(_turret_hack)
	_turret_hack.hacked.connect(func(_h: Node) -> void: override_turrets())

	_emp = EmpReceiverComponent.new()
	_emp.position = Vector2(0, -32)
	add_child(_emp)
	_emp.emp_hit.connect(_on_emp)

	EventBus.boss_hp_changed.emit(BOSS_NAME, MAX_HP, MAX_HP)

	for i in range(5):
		var ms := Sprite2D.new()
		ms.texture = TEX_MORTAR_BLAST
		ms.hframes = 6
		ms.frame = 0
		ms.scale = Vector2(1.25, 1.25)
		ms.top_level = true
		ms.z_index = 20
		ms.visible = false
		add_child(ms)
		_mortar_sprites.append(ms)


func _exit_tree() -> void:
	EventBus.boss_hp_changed.emit("", 0, 0)


func _on_hp_changed(cur: int, mx: int) -> void:
	EventBus.boss_hp_changed.emit(BOSS_NAME, cur, mx)
	if phase == 1 and cur > 0 and cur <= int(mx * 0.5):
		phase = 2
		EventBus.toast.emit("BASTION-07 PHASE 2 - ARTILLERY OVERDRIVE")


func override_turrets() -> void:
	if _state == S.DEAD:
		return
	armor_stripped = true
	_state = S.CRASHED
	_t = 0.0
	_turret_hack.enabled = false
	_turret_hack.highlighted = false
	_hurtbox.damage_multiplier = 2.0
	_health.damage(40)
	EventBus.toast.emit("SHOULDER TURRETS HIJACKED - ARMOR STRIPPED!")


func _on_emp() -> void:
	if _state == S.DEAD:
		return
	var bonus := 5 if GameState.has_firmware(&"emp_echo") else 0
	_health.damage(12 + bonus)
	if _state == S.MORTAR_WARN:
		# EMP cancels mortar barrage and exposes shoulder turrets briefly!
		_mortar_xs.clear()
		_state = S.TURRET_EXPOSED
		_t = 0.0
		_turret_hack.enabled = true
		EventBus.toast.emit("MORTARS JAMMED - OVERRIDE SHOULDER TURRETS!")


func _physics_process(delta: float) -> void:
	if _state == S.DEAD:
		return
	_t += delta
	_anim_t += delta
	_flash_t = maxf(0.0, _flash_t - delta)
	_recoil_t = maxf(0.0, _recoil_t - delta)
	velocity.y = minf(velocity.y + GRAVITY * delta, 320.0)
	var p := get_tree().get_first_node_in_group(&"player") as Player
	var spd := 0.78 if phase == 2 else 1.0

	match _state:
		S.MARCH:
			var walk_spd := 52.0 if phase == 2 else 36.0
			if p != null:
				var dx := p.global_position.x - global_position.x
				if absf(dx) > 14.0:
					_face = 1 if dx > 0.0 else -1
					velocity.x = _face * walk_spd
				else:
					velocity.x = move_toward(velocity.x, 0.0, 320.0 * delta)
			else:
				velocity.x = _face * walk_spd
			if _t >= 1.6 * spd:
				_t = 0.0
				_cycle = (_cycle + 1) % 3
				if _cycle == 1:
					_start_mortar_warn(p)
				elif _cycle == 2:
					_state = S.GATLING
					_shots_left = 5 if phase == 2 else 4
					velocity.x = 0.0
				else:
					_state = S.TURRET_EXPOSED
					_turret_hack.enabled = true
					velocity.x = 0.0
		S.MORTAR_WARN:
			velocity.x = 0.0
			if _t >= 0.75 * spd:
				_state = S.MORTAR_BLAST
				_t = 0.0
				_detonate_mortars(p)
				_update_mortar_sprites(0.0)
				AudioManager.play_sfx(&"explosion", 0.08)
				EventBus.feedback_requested.emit(&"medium", global_position)
		S.MORTAR_BLAST:
			_update_mortar_sprites(_t)
			if _t >= 0.60:
				_mortar_xs.clear()
				for ms in _mortar_sprites:
					ms.visible = false
				_state = S.MARCH
				_t = 0.0
		S.GATLING:
			velocity.x = 0.0
			if _t >= 0.16:
				_t = 0.0
				_fire_gatling()
				_shots_left -= 1
				if _shots_left <= 0:
					_state = S.MARCH
					_t = 0.0
		S.TURRET_EXPOSED:
			velocity.x = 0.0
			if _t >= 3.5:
				_turret_hack.enabled = false
				_turret_hack.highlighted = false
				_state = S.MARCH
				_t = 0.0
		S.CRASHED:
			velocity.x = 0.0
			if _t >= 4.0:
				armor_stripped = false
				_hurtbox.damage_multiplier = 0.65
				_state = S.MARCH
				_t = 0.0

	move_and_slide()
	_update_sprite_animation(delta)
	queue_redraw()


func _update_sprite_animation(delta: float) -> void:
	if _sprite == null:
		return
	_sprite.flip_h = _face > 0
	var target_sc := BASE_SCALE
	var target_rot := 0.0
	var target_pos := BASE_POS

	match _state:
		S.MARCH:
			if _sprite.texture != TEX_MARCH:
				_sprite.texture = TEX_MARCH
				_sprite.hframes = 8
			var fps := 13.5 if phase == 2 else 10.0
			_sprite.frame = int(_anim_t * fps) % 8
		S.MORTAR_WARN:
			if _sprite.texture != TEX_ATTACK:
				_sprite.texture = TEX_ATTACK
				_sprite.hframes = 9
			_sprite.frame = 7 + (int(_anim_t * 14.0) % 2)
			target_sc = BASE_SCALE * Vector2(1.04, 0.94)
			target_pos = BASE_POS + Vector2(randf_range(-0.8, 0.8), 2.0)
		S.MORTAR_BLAST:
			if _sprite.texture != TEX_ATTACK:
				_sprite.texture = TEX_ATTACK
				_sprite.hframes = 9
			_sprite.frame = clampi(1 + int((_t / 0.60) * 5.0), 1, 5)
			if _sprite.frame <= 3:
				target_sc = BASE_SCALE * Vector2(0.95, 1.06)
				target_pos = BASE_POS + Vector2(-3.5 * float(_face), 1.5)
		S.GATLING:
			if _sprite.texture != TEX_ATTACK:
				_sprite.texture = TEX_ATTACK
				_sprite.hframes = 9
			_sprite.frame = 1 + (int(_anim_t * 22.0) % 4)
			if _recoil_t > 0.0:
				target_pos = BASE_POS + Vector2(-4.0 * float(_face), 0.0)
				target_sc = BASE_SCALE * Vector2(0.96, 1.03)
		S.TURRET_EXPOSED:
			if _sprite.texture != TEX_MARCH:
				_sprite.texture = TEX_MARCH
				_sprite.hframes = 8
			_sprite.frame = 0
			target_pos = BASE_POS + Vector2(0.0, sin(_anim_t * 8.0) * 1.0)
		S.CRASHED:
			if _sprite.texture != TEX_MARCH:
				_sprite.texture = TEX_MARCH
				_sprite.hframes = 8
			_sprite.frame = 0
			target_sc = BASE_SCALE * Vector2(1.06, 0.90)
			target_rot = 0.06 * float(_face) + sin(_anim_t * 20.0) * 0.03
			target_pos = BASE_POS + Vector2(sin(_anim_t * 28.0) * 1.4, 3.5)

	_sprite.scale = _sprite.scale.lerp(target_sc, 16.0 * delta)
	_sprite.rotation = lerpf(_sprite.rotation, target_rot, 14.0 * delta)
	_sprite.position = _sprite.position.lerp(target_pos, 18.0 * delta)

	if _flash_t > 0.0:
		_sprite.modulate = Color(2.5, 2.5, 2.5)
	elif _state == S.CRASHED:
		var pulse := 0.5 + 0.5 * sin(_anim_t * 16.0)
		_sprite.modulate = Color(0.75 + 0.25 * pulse, 1.18, 1.30)
	elif _state == S.TURRET_EXPOSED:
		var pulse := 0.5 + 0.5 * sin(_anim_t * 10.0)
		_sprite.modulate = Color(0.88 + 0.12 * pulse, 1.08, 1.15)
	elif _state == S.MORTAR_WARN:
		_sprite.modulate = Color(1.16, 0.94, 0.78)
	else:
		_sprite.modulate = Color.WHITE


func _update_mortar_sprites(elapsed: float) -> void:
	var f := clampi(int((elapsed / 0.60) * 6.0), 0, 5)
	for i in range(_mortar_sprites.size()):
		var ms := _mortar_sprites[i]
		if i < _mortar_xs.size():
			ms.visible = true
			ms.global_position = Vector2(_mortar_xs[i], global_position.y - 50.0)
			ms.frame = f
		else:
			ms.visible = false


func _start_mortar_warn(p: Player) -> void:
	_state = S.MORTAR_WARN
	_t = 0.0
	velocity.x = 0.0
	_mortar_xs.clear()
	var count := 5 if phase == 2 else 3
	var px := p.global_position.x if p != null else global_position.x - 120.0
	for i in range(count):
		var offset := (float(i) - float(count - 1) * 0.5) * 64.0
		_mortar_xs.append(clampf(px + offset, 48.0, 520.0))


func _detonate_mortars(p: Player) -> void:
	if p == null or p.is_phase_dashing():
		return
	for mx in _mortar_xs:
		if absf(p.global_position.x - mx) <= 22.0 and p.global_position.y >= 190.0:
			var hb := HitboxComponent.new()
			hb.damage = 2
			hb.knockback = 160.0
			hb.global_position = Vector2(mx, 232.0)
			p.hurtbox.receive_hit(hb)
			hb.free()
			return


func _fire_gatling() -> void:
	_recoil_t = 0.09
	var origin := global_position + Vector2(36.0 * _face, -40.0)
	Projectile.spawn(get_parent(), origin, Vector2(215.0 * _face, randf_range(-16.0, 16.0)), 1, false)


func _die() -> void:
	_state = S.DEAD
	_turret_hack.enabled = false
	_hurtbox.enabled = false
	_mortar_xs.clear()
	for ms in _mortar_sprites:
		ms.visible = false
	remove_from_group(&"enemy")
	EventBus.boss_hp_changed.emit("", 0, 0)
	defeated.emit()
	ExplosionBlast.spawn_chain(get_parent(), global_position + Vector2(0, -34), 34.0, 4)
	var tw := create_tween()
	tw.tween_property(self, "modulate:a", 0.0, 0.65)
	tw.tween_callback(queue_free)


func _draw() -> void:
	# Dorsal exposed-turret / armor-stripped beacon cue
	if _state in [S.TURRET_EXPOSED, S.CRASHED]:
		var p := 0.5 + 0.5 * sin(_anim_t * 14.0)
		draw_circle(Vector2(0, -56), 11.0 + p * 4.0, Color(0.16, 0.96, 1.0, 0.22 + 0.16 * p))
		draw_circle(Vector2(0, -56), 4.0 + p * 1.5, Color(0.16, 0.96, 1.0, 0.80))
	# Mortar target reticles (incoming shell tracer + ground lock brackets)
	if _state == S.MORTAR_WARN:
		var warn_dur := 0.75 * (0.76 if phase == 2 else 1.0)
		var prog := clampf(_t / maxf(0.01, warn_dur), 0.0, 1.0)
		var blink := 0.55 + 0.45 * float(int(_t * 20.0) % 2)
		var col := Color(1.0, lerpf(0.75, 0.25, prog), 0.18, 0.9 * blink)
		for mx in _mortar_xs:
			var lx := mx - global_position.x
			var half_w := lerpf(20.0, 14.0, prog)
			draw_rect(Rect2(lx - half_w, -4, half_w * 2.0, 4), Color(col.r, col.g, col.b, 0.35))
			draw_line(Vector2(lx - half_w, -8), Vector2(lx - half_w, 0), col, 2.0)
			draw_line(Vector2(lx + half_w, -8), Vector2(lx + half_w, 0), col, 2.0)
			draw_line(Vector2(lx - half_w, -8), Vector2(lx - half_w + 5.0, -8), col, 1.5)
			draw_line(Vector2(lx + half_w, -8), Vector2(lx + half_w - 5.0, -8), col, 1.5)
			draw_line(Vector2(lx, -120), Vector2(lx, -4), Color(col.r, col.g, col.b, 0.22 * blink), 1.0)
			if prog > 0.65:
				var sp := (prog - 0.65) / 0.35
				var sy := lerpf(-130.0, -6.0, sp)
				draw_line(Vector2(lx, sy - 14.0), Vector2(lx, sy), Color(1.0, 0.85, 0.35, 0.95), 2.5)
				draw_circle(Vector2(lx, sy), 2.5, Color.WHITE)
