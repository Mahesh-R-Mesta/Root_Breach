class_name TheArchitect
extends Node2D
## Final Boss: The Architect (AEGIS-9 Central Core) — The Neural Nexus.
## 3-Phase climax:
##   Phase 1 (100%-65%): Radial pulse spreads + aimed crimson data-lances.
##   Phase 2 (65%-30%):  Floor Static Corruption waves (use catwalks/Magnetic Grip).
##   Phase 3 (<30%):     Final Firewall active (0.25x dmg); 3 Root Access Nodes
##                       emerge — EMP or Hack all 3 to shatter firewall (2.5x dmg)!

signal defeated

enum S { LATTICE_IDLE, PULSE_RING, CORRUPTION_WARN, CORRUPTION_SURGE, FIREWALL_BREACHED, DEAD }

const BOSS_NAME := "THE ARCHITECT // AEGIS-9 CORE"
const MAX_HP := 300
const TEX_BOSS := preload("res://assets/art/enemies/boss_the_architect.png")
const TEX_CORRUPTION := preload("res://assets/art/enemies/corruption_surge_sheet.png")

var phase: int = 1
var firewall_active: bool = false
var nodes_remaining: int = 0

var _state: S = S.LATTICE_IDLE
var _t: float = 0.0
var _anim_t: float = 0.0
var _cycle: int = 0
var _flash_t: float = 0.0
var _root_nodes: Array[Node2D] = []
var _surge_sprites: Array[Sprite2D] = []
var _sprite: Sprite2D

var _health: HealthComponent
var _hurtbox: HurtboxComponent
var _emp: EmpReceiverComponent


func _ready() -> void:
	add_to_group(&"enemy")

	_sprite = Sprite2D.new()
	_sprite.texture = TEX_BOSS
	_sprite.scale = Vector2(0.95, 0.95)
	add_child(_sprite)

	_health = HealthComponent.new()
	_health.max_health = MAX_HP
	add_child(_health)
	_health.changed.connect(_on_hp_changed)
	_health.died.connect(_die)

	_hurtbox = HurtboxComponent.new()
	_hurtbox.collision_layer = 8
	_hurtbox.collision_mask = 0
	var hs := CollisionShape2D.new()
	var hc := CircleShape2D.new()
	hc.radius = 28.0
	hs.shape = hc
	_hurtbox.add_child(hs)
	add_child(_hurtbox)
	_hurtbox.health = _health
	_hurtbox.hit.connect(func(_hb: HitboxComponent) -> void: _flash_t = 0.08)

	_emp = EmpReceiverComponent.new()
	add_child(_emp)
	_emp.emp_hit.connect(_on_emp)

	EventBus.boss_hp_changed.emit(BOSS_NAME, MAX_HP, MAX_HP)

	# 17 tiled floor Static Corruption surge sprites spanning x = -272..+272 flush on floor (y = +144)
	for i in range(17):
		var cs := Sprite2D.new()
		cs.texture = TEX_CORRUPTION
		cs.hframes = 8
		cs.frame = 0
		cs.position = Vector2(-256.0 + float(i) * 32.0, 128.0)
		cs.flip_h = (i % 2 == 1)
		cs.z_index = 6
		cs.visible = false
		add_child(cs)
		_surge_sprites.append(cs)


func _exit_tree() -> void:
	EventBus.boss_hp_changed.emit("", 0, 0)


func _on_hp_changed(cur: int, mx: int) -> void:
	EventBus.boss_hp_changed.emit(BOSS_NAME, cur, mx)
	if phase == 1 and cur > 0 and cur <= int(mx * 0.65):
		phase = 2
		EventBus.toast.emit("AEGIS-9 PHASE 2 // PROTOCOL QUIET")
	elif phase == 2 and cur > 0 and cur <= int(mx * 0.30):
		phase = 3
		_activate_phase3_firewall()


func _activate_phase3_firewall() -> void:
	firewall_active = true
	_hurtbox.damage_multiplier = 0.25
	nodes_remaining = 3
	_spawn_root_nodes()
	EventBus.toast.emit("FINAL FIREWALL ACTIVE - BREACH 3 ROOT NODES!")


func _spawn_root_nodes() -> void:
	for n in _root_nodes:
		if is_instance_valid(n):
			n.queue_free()
	_root_nodes.clear()
	var offsets := [Vector2(-112, 48), Vector2(0, 68), Vector2(112, 48)]
	for off in offsets:
		var holder := Node2D.new()
		holder.position = off
		var hk := HackableComponent.new()
		hk.hack_level = 1
		hk.breach_time = 0.6
		hk.hacked.connect(func(_h: Node) -> void: breach_node(holder))
		holder.add_child(hk)
		var er := EmpReceiverComponent.new()
		er.emp_hit.connect(func() -> void: breach_node(holder))
		holder.add_child(er)
		add_child(holder)
		_root_nodes.append(holder)


func breach_node(node: Node2D = null) -> void:
	if not firewall_active or _state == S.DEAD:
		return
	if node != null:
		if not _root_nodes.has(node):
			return
		_root_nodes.erase(node)
		node.queue_free()
	nodes_remaining = maxi(0, nodes_remaining - 1)
	if nodes_remaining == 0:
		firewall_active = false
		_hurtbox.damage_multiplier = 2.5
		_state = S.FIREWALL_BREACHED
		_t = 0.0
		EventBus.toast.emit("ROOT ACCESS ACHIEVED - CORE EXPOSED!")
	else:
		EventBus.toast.emit("ROOT NODE BREACHED (%d REMAINING)" % nodes_remaining)


func _on_emp() -> void:
	if _state == S.DEAD:
		return
	var bonus := 5 if GameState.has_firmware(&"emp_echo") else 0
	_health.damage(int(round((12 + bonus) * _hurtbox.damage_multiplier)))


func _physics_process(delta: float) -> void:
	if _state == S.DEAD:
		return
	_t += delta
	_flash_t = maxf(0.0, _flash_t - delta)
	var p := get_tree().get_first_node_in_group(&"player") as Player
	var spd := 0.72 if phase == 3 else (0.85 if phase == 2 else 1.0)

	match _state:
		S.LATTICE_IDLE:
			if _t >= 1.35 * spd:
				_t = 0.0
				_cycle = (_cycle + 1) % 2
				if _cycle == 1 or phase == 1:
					_state = S.PULSE_RING
					_fire_radial_pulse(p)
				else:
					_state = S.CORRUPTION_WARN
		S.PULSE_RING:
			if _t >= 0.75 * spd:
				_state = S.LATTICE_IDLE
				_t = 0.0
		S.CORRUPTION_WARN:
			if _t >= 0.75 * spd:
				_state = S.CORRUPTION_SURGE
				_t = 0.0
				EventBus.feedback_requested.emit(&"medium", global_position)
		S.CORRUPTION_SURGE:
			var on_ground_floor := p != null and p.global_position.y >= global_position.y + 130.0
			if on_ground_floor and p.is_on_floor() and not p.is_phase_dashing():
				var hb := HitboxComponent.new()
				hb.damage = 1
				hb.knockback = 130.0
				hb.global_position = p.global_position + Vector2(0, 12)
				p.hurtbox.receive_hit(hb)
				hb.free()
			if _t >= 0.85:
				_state = S.LATTICE_IDLE
				_t = 0.0
		S.FIREWALL_BREACHED:
			if _t >= 6.0:
				_state = S.LATTICE_IDLE
				_t = 0.0

	_anim_t += delta
	_update_surge_sprites()
	var t := Time.get_ticks_msec() / 1000.0
	var target_sc := Vector2(0.95 + sin(t * 3.0) * 0.03, 0.95 + sin(t * 3.0) * 0.03)
	var target_rot := sin(t * 1.6) * 0.04
	var target_pos := Vector2(0.0, sin(t * 2.4) * 4.5)
	match _state:
		S.PULSE_RING:
			target_sc = Vector2(1.12, 1.12)
		S.CORRUPTION_WARN:
			target_sc = Vector2(0.84, 1.08)
			target_pos += Vector2(randf_range(-1.5, 1.5), randf_range(-1.5, 1.5))
		S.CORRUPTION_SURGE:
			target_sc = Vector2(1.16, 0.88)
		S.FIREWALL_BREACHED:
			target_rot = sin(t * 14.0) * 0.09
			target_pos += Vector2(randf_range(-1.2, 1.2), 4.0)
	_sprite.scale = _sprite.scale.lerp(target_sc, 14.0 * delta)
	_sprite.rotation = lerpf(_sprite.rotation, target_rot, 14.0 * delta)
	_sprite.position = _sprite.position.lerp(target_pos, 16.0 * delta)
	if _flash_t > 0.0:
		_sprite.modulate = Color(2.5, 2.5, 2.5)
	elif _state == S.FIREWALL_BREACHED:
		_sprite.modulate = Color(0.55, 1.15, 1.35)
	elif phase >= 2:
		_sprite.modulate = Color(1.2, 0.85, 0.85)
	else:
		_sprite.modulate = Color.WHITE
	queue_redraw()


func _update_surge_sprites() -> void:
	var show_warn := (_state == S.CORRUPTION_WARN)
	var show_surge := (_state == S.CORRUPTION_SURGE)
	var vis := show_warn or show_surge
	for i in range(_surge_sprites.size()):
		var cs := _surge_sprites[i]
		cs.visible = vis
		if not vis:
			continue
		if show_warn:
			var wf := int(_anim_t * 10.0 + float(i)) % 2
			cs.frame = wf
			cs.scale = Vector2.ONE
			cs.position.y = 128.0
			cs.modulate = Color(1.0, 0.95, 0.85, 0.88 if wf == 1 else 0.58)
		else:
			var base_f := int(_anim_t * 18.0)
			cs.frame = 2 + ((base_f + i * 2) % 6)
			var sy := 0.95 + 0.16 * absf(sin(_anim_t * 22.0 + float(i) * 0.9))
			cs.scale = Vector2(1.0, sy)
			cs.position.y = 128.0 - (sy - 1.0) * 16.0
			cs.modulate = Color(1.15, 1.02, 1.08, 1.0)


func _fire_radial_pulse(p: Player) -> void:
	var count := 8 if phase >= 2 else 6
	var base := (p.global_position + Vector2(0, -14) - global_position).angle() if p != null else PI * 0.5
	for i in range(count):
		var ang := base + TAU * float(i) / float(count)
		Projectile.spawn(get_parent(), global_position + Vector2.from_angle(ang) * 28.0, Vector2.from_angle(ang) * 165.0, 1, false)


func _die() -> void:
	_state = S.DEAD
	firewall_active = false
	_hurtbox.enabled = false
	for n in _root_nodes:
		if is_instance_valid(n):
			n.queue_free()
	_root_nodes.clear()
	for cs in _surge_sprites:
		cs.visible = false
	remove_from_group(&"enemy")
	EventBus.boss_hp_changed.emit("", 0, 0)
	defeated.emit()
	ExplosionBlast.spawn_chain(get_parent(), global_position, 40.0, 5)
	var tw := create_tween()
	tw.tween_property(self, "modulate:a", 0.0, 0.8)
	tw.tween_callback(queue_free)


func _draw() -> void:
	var gold := Color("FACC15")
	var cyan := Color("38BDF8")
	# Firewall ring in Phase 3
	if firewall_active:
		draw_arc(Vector2.ZERO, 46.0, 0.0, TAU, 40, gold, 2.0, true)
	# Draw active Root Access Nodes
	for n in _root_nodes:
		if is_instance_valid(n):
			draw_line(Vector2.ZERO, n.position, Color(0.22, 0.74, 0.97, 0.45), 1.0)
			draw_rect(Rect2(n.position - Vector2(8, 8), Vector2(16, 16)), Color("141923"))
			draw_rect(Rect2(n.position - Vector2(8, 8), Vector2(16, 16)), cyan, false, 1.0)
			draw_circle(n.position, 3.0, cyan)
	# Soft floor glow halo beneath animated Static Corruption sprites
	if _state == S.CORRUPTION_WARN:
		var blink := 0.45 + 0.55 * float(int(_t * 18.0) % 2)
		draw_rect(Rect2(-272, 138, 544, 6), Color(0.98, 0.78, 0.10, 0.25 * blink))
	elif _state == S.CORRUPTION_SURGE:
		var flk := 0.8 + 0.2 * sin(_anim_t * 30.0)
		draw_rect(Rect2(-272, 120, 544, 24), Color(1.0, 0.14, 0.34, 0.18 * flk))
		draw_rect(Rect2(-272, 136, 544, 8), Color(1.0, 0.32, 0.52, 0.30 * flk))
