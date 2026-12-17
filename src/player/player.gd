class_name Player
extends CharacterBody2D
## Kael Vance. Platforming, 6 Metroidvania abilities (EMP Burst, Double Jump,
## Cyber Dash, Network Override, Hydro-Thruster, Magnetic Grip), 3-hit
## Arc-Baton combo, Pulse Shot, and Splicer-04 real-time hack tether.
##
## Movement constants are derived with the platformer skill's jump_tuner maths:
## 3.5 tile jump (56 px), 0.34 s to apex, 60 Hz fixed tick.

enum State { NORMAL, ATTACK, DASH, WALL_GRIP, SWIM, HURT, DEAD }

# --- movement -------------------------------------------------------------
const RUN_SPEED := 135.0
const GROUND_ACCEL_TIME := 0.07
const AIR_MULT := 0.7
const JUMP_HEIGHT := 56.0
const APEX_TIME := 0.34
const RISE_GRAVITY := 2.0 * JUMP_HEIGHT / (APEX_TIME * APEX_TIME)
const JUMP_VELOCITY := -2.0 * JUMP_HEIGHT / APEX_TIME
const DOUBLE_JUMP_VELOCITY := JUMP_VELOCITY * 0.92
const FALL_GRAVITY := RISE_GRAVITY * 1.8
const MAX_FALL := 320.0
const JUMP_CUT := 0.45
const APEX_HANG := 0.5
const APEX_THRESHOLD := 40.0
const COYOTE_TICKS := 6
const BUFFER_TICKS := 7
const CORNER_PX := 5
const NEVER := -1000000

# --- phase 4 abilities ----------------------------------------------------
const DASH_SPEED := 360.0
const DASH_TIME := 0.16
const DASH_IFRAME_TIME := 0.14
const DASH_COOLDOWN := 0.55
const DASH_COOLDOWN_STABILIZED := 0.40
const WALL_JUMP_VX := 155.0
const WALL_JUMP_VY := JUMP_VELOCITY * 0.95
const WALL_JUMP_LOCK := 0.14
const SWIM_SPEED := 110.0
const SWIM_DASH_SPEED := 240.0
const LAYER_MAGNETIC_WALL := 256   # bit 9 (1 << 8)

# --- combat ---------------------------------------------------------------
const COMBO: Array[Dictionary] = [
	{"damage": 10, "charge": 8.0, "time": 0.30, "active": Vector2(0.05, 0.22), "lunge": 45.0, "kb": 110.0, "box": Vector2(38.0, 30.0), "offset": Vector2(20.0, -16.0)},
	{"damage": 12, "charge": 10.0, "time": 0.32, "active": Vector2(0.06, 0.24), "lunge": 45.0, "kb": 120.0, "box": Vector2(40.0, 30.0), "offset": Vector2(21.0, -16.0)},
	{"damage": 18, "charge": 14.0, "time": 0.42, "active": Vector2(0.08, 0.30), "lunge": 80.0, "kb": 200.0, "box": Vector2(46.0, 34.0), "offset": Vector2(24.0, -17.0)},
]
const COMBO_WINDOW := 0.25
const PULSE_COST := 8.0
const PULSE_COOLDOWN := 0.25
const PULSE_SPEED := 340.0
const PULSE_DAMAGE := 8
const HITSTOP := 0.045

# --- tech -----------------------------------------------------------------
const EMP_HOLD := 0.35
const EMP_COST := 40.0
const EMP_COOLDOWN := 2.5
const EMP_RADIUS := 72.0
const HACK_RANGE := 96.0
const HACK_BREAK_RANGE := 128.0
const TETHER_COLOR := Color("2AF5FF")

const HURT_TIME := 0.28
const KILL_Y_MARGIN := 64.0

const TEX_IDLE := preload("res://assets/art/characters/kael_idle_48.png")
const TEX_RUN := preload("res://assets/art/characters/kael_run_48.png")
const TEX_JUMP := preload("res://assets/art/characters/kael_jump_48.png")
const TEX_ATK1 := preload("res://assets/art/characters/kael_attack1_48.png")
const TEX_ATK2 := preload("res://assets/art/characters/kael_attack2_48.png")
const TEX_ATK3 := preload("res://assets/art/characters/kael_attack3_48.png")
const TEX_DASH := preload("res://assets/art/characters/kael_dash_48.png")
const TEX_TECH := preload("res://assets/art/characters/kael_tech_48.png")
const TEX_HACK_LAPTOP := preload("res://assets/art/characters/kael_hack_laptop_48.png")
const TEX_HURT := preload("res://assets/art/characters/kael_hurt_48.png")
const TEX_DEATH := preload("res://assets/art/characters/kael_death_48.png")
const TEX_SWIM := preload("res://assets/art/characters/kael_swim_48.png")
const TEX_SWIM_ATK := preload("res://assets/art/characters/kael_swim_attack_48.png")
const RUN_ANIM_FPS := 12.0

var state: State = State.NORMAL
var facing: int = 1

var _tick: int = 0
var _last_ground_tick: int = NEVER
var _last_press_tick: int = NEVER
var _locked: bool = true

var _air_jumps_left: int = 0
var _dash_time: float = 0.0
var _dash_cd: float = 0.0
var _dash_dir: Vector2 = Vector2.RIGHT
var _dash_ghosts: Array[Vector2] = []
var _wall_normal_x: float = 0.0
var _wall_lock: float = 0.0
var _water_depth: int = 0
var _jet_flash: float = 0.0

var _combo_index: int = 0
var _next_combo: int = 0
var _combo_window: float = 0.0
var _attack_time: float = 0.0
var _attack_buffered: bool = false
var _pulse_cd: float = 0.0
var _shoot_anim_t: float = 0.0

var _tech_down: bool = false
var _tech_hold: float = 0.0
var _emp_fired: bool = false
var _emp_cd: float = 0.0
var _tether_target: HackableComponent = null
var _tether_progress: float = 0.0
var _hack_candidate: HackableComponent = null

var _hurt_time: float = 0.0
var _hit_stop_id: int = 0
var _was_on_floor: bool = true
var _squash_tween: Tween
var _kill_y: float = 100000.0
var _last_safe_pos: Vector2 = Vector2.ZERO
var _safe_timer: int = 0

@onready var sprite: Sprite2D = $Sprite
@onready var camera: FeelCamera = $Camera2D
@onready var health: HealthComponent = $HealthComponent
@onready var hurtbox: HurtboxComponent = $Hurtbox
@onready var hitbox: HitboxComponent = $Hitbox
@onready var hitbox_shape: CollisionShape2D = $Hitbox/CollisionShape2D
@onready var _flash: HitFlashComponent = $HitFlash


func _ready() -> void:
	add_to_group(&"player")
	_flash.setup(sprite)
	hurtbox.hit.connect(_on_hurt)
	health.died.connect(_die)
	hitbox.hit_landed.connect(_on_hit_landed)
	hitbox.set_active(false)
	_last_safe_pos = global_position
	EventBus.player_hp_changed.emit(GameState.hp, GameState.MAX_HP)


func set_locked(locked: bool) -> void:
	_locked = locked
	if locked:
		_cancel_tether()


func is_phase_dashing() -> bool:
	return state == State.DASH and _dash_time <= DASH_IFRAME_TIME


func set_in_water(entered: bool) -> void:
	_water_depth = maxi(0, _water_depth + (1 if entered else -1))
	if _water_depth > 0 and GameState.has_ability(&"hydro_thruster"):
		if state in [State.NORMAL, State.WALL_GRIP]:
			state = State.SWIM
	elif _water_depth == 0 and state == State.SWIM:
		state = State.NORMAL


func apply_room_bounds(bounds: Rect2) -> void:
	camera.limit_left = int(bounds.position.x)
	camera.limit_top = int(bounds.position.y)
	camera.limit_right = int(bounds.end.x)
	camera.limit_bottom = int(bounds.end.y)
	_kill_y = bounds.end.y + KILL_Y_MARGIN
	_last_safe_pos = global_position
	_water_depth = 0
	if state == State.SWIM:
		state = State.NORMAL
	camera.reset_smoothing()


func revive() -> void:
	state = State.NORMAL
	health.reset()
	GameState.set_hp(GameState.MAX_HP)
	sprite.modulate = Color.WHITE
	sprite.rotation = 0.0


func _physics_process(delta: float) -> void:
	if _locked or state == State.DEAD:
		return
	_tick += 1
	_pulse_cd = maxf(0.0, _pulse_cd - delta)
	_shoot_anim_t = maxf(0.0, _shoot_anim_t - delta)
	_emp_cd = maxf(0.0, _emp_cd - delta)
	_dash_cd = maxf(0.0, _dash_cd - delta)
	_wall_lock = maxf(0.0, _wall_lock - delta)
	_jet_flash = maxf(0.0, _jet_flash - delta)
	if _combo_window > 0.0:
		_combo_window -= delta
		if _combo_window <= 0.0:
			_next_combo = 0

	var dir := Input.get_axis("move_left", "move_right")
	var vdir := Input.get_axis("move_up", "move_down")
	if state in [State.NORMAL, State.SWIM] and absf(dir) > 0.1 and _wall_lock <= 0.0:
		facing = 1 if dir > 0.0 else -1

	_handle_dash_input(dir, vdir)
	_handle_attack_input()
	_handle_pulse_input()
	_handle_tech_input(delta)
	_update_hack_candidate()
	_tick_tether(delta)

	if state == State.NORMAL and _water_depth > 0 and GameState.has_ability(&"hydro_thruster"):
		state = State.SWIM

	match state:
		State.DASH:
			_tick_dash(delta)
		State.WALL_GRIP:
			_tick_wall_grip(dir, delta)
		State.SWIM:
			_tick_swim(dir, vdir, delta)
		State.ATTACK:
			_tick_attack(delta)
			_move(dir, delta)
		_:
			_move(dir, delta)

	_update_safe_position()
	camera.set_facing(facing)
	if global_position.y > _kill_y:
		_fall_reset()
	_update_visuals()
	queue_redraw()


func _squash(target_scale: Vector2, dur: float = 0.14) -> void:
	if _squash_tween != null and _squash_tween.is_valid():
		_squash_tween.kill()
	sprite.scale = target_scale
	_squash_tween = create_tween()
	_squash_tween.tween_property(sprite, "scale", Vector2.ONE, dur).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


# =========================================================================
# Cyber Dash
# =========================================================================
func _handle_dash_input(dir: float, vdir: float) -> void:
	if not Input.is_action_just_pressed("dash"):
		return
	if not GameState.has_ability(&"cyber_dash") or _dash_cd > 0.0:
		return
	if state in [State.HURT, State.DEAD, State.DASH]:
		return
	_cancel_tether()
	hitbox.set_active(false)
	var prev_swim := state == State.SWIM
	state = State.DASH
	_dash_time = 0.0
	_dash_cd = DASH_COOLDOWN_STABILIZED if GameState.has_firmware(&"phase_stabilizer") else DASH_COOLDOWN
	_dash_ghosts.clear()
	if prev_swim:
		var v := Vector2(dir, vdir)
		_dash_dir = v.normalized() if v.length() > 0.1 else Vector2(facing, 0.0)
	else:
		_dash_dir = Vector2(1.0 if dir > 0.1 else (-1.0 if dir < -0.1 else float(facing)), 0.0)
		facing = 1 if _dash_dir.x >= 0.0 else -1
	hurtbox.enabled = false
	AudioManager.play_sfx(&"dash")
	VfxBurst.spawn(get_parent(), global_position + Vector2(0.0, -14.0), TETHER_COLOR, 7, 85.0, 40.0, 0.22)
	camera.add_trauma(0.14)


func _tick_dash(delta: float) -> void:
	_dash_time += delta
	if _dash_ghosts.size() < 4:
		_dash_ghosts.append(global_position)
	var spd := SWIM_DASH_SPEED if (_water_depth > 0 and GameState.has_ability(&"hydro_thruster")) else DASH_SPEED
	velocity = _dash_dir * spd
	move_and_slide()
	if _dash_time >= DASH_IFRAME_TIME:
		hurtbox.enabled = true
	if _dash_time >= DASH_TIME:
		hurtbox.enabled = true
		_dash_ghosts.clear()
		velocity *= 0.4
		state = State.SWIM if (_water_depth > 0 and GameState.has_ability(&"hydro_thruster")) else State.NORMAL


# =========================================================================
# Magnetic Grip (Wall Cling & Wall Jump)
# =========================================================================
func _touching_magnetic_wall() -> bool:
	if not is_on_wall() or not GameState.has_ability(&"magnetic_grip"):
		return false
	for i in range(get_slide_collision_count()):
		var col := get_slide_collision(i)
		var body := col.get_collider() as CollisionObject2D
		if body != null and (body.collision_layer & LAYER_MAGNETIC_WALL) != 0:
			var n := col.get_normal()
			if absf(n.x) > 0.5:
				_wall_normal_x = signf(n.x)
				return true
	return false


func _tick_wall_grip(dir: float, _delta: float) -> void:
	_air_jumps_left = 1 if GameState.has_ability(&"double_jump") else 0
	velocity = Vector2(-_wall_normal_x * 10.0, 0.0)
	move_and_slide()
	if Input.is_action_just_pressed("jump"):
		state = State.NORMAL
		velocity = Vector2(_wall_normal_x * WALL_JUMP_VX, WALL_JUMP_VY)
		facing = 1 if _wall_normal_x > 0.0 else -1
		_wall_lock = WALL_JUMP_LOCK
		_jet_flash = 0.14
		_squash(Vector2(0.86, 1.16))
		AudioManager.play_sfx(&"jump")
		VfxBurst.spawn(get_parent(), global_position + Vector2(0.0, -10.0), TETHER_COLOR, 5, 65.0, 140.0, 0.2)
		return
	var pushing_wall := (dir < -0.1 and _wall_normal_x > 0.0) or (dir > 0.1 and _wall_normal_x < 0.0)
	if is_on_floor() or not pushing_wall or not _touching_magnetic_wall():
		state = State.NORMAL


# =========================================================================
# Hydro-Thruster (360° Underwater Swim)
# =========================================================================
func _tick_swim(dir: float, vdir: float, delta: float) -> void:
	if _water_depth == 0 or not GameState.has_ability(&"hydro_thruster"):
		state = State.NORMAL
		return
	var inp := Vector2(dir, vdir)
	if inp.length() > 1.0:
		inp = inp.normalized()
	var target := inp * SWIM_SPEED
	velocity = velocity.move_toward(target, 520.0 * delta)
	move_and_slide()


# =========================================================================
# Standard Movement + Double Jump
# =========================================================================
func _move(dir: float, delta: float) -> void:
	var on_floor := is_on_floor()
	var wet_slow := _water_depth > 0 and not GameState.has_ability(&"hydro_thruster")

	if on_floor:
		if not _was_on_floor and velocity.y >= 0.0:
			_squash(Vector2(1.16, 0.86), 0.12)
			AudioManager.play_sfx(&"land")
			VfxBurst.spawn(get_parent(), global_position, Color("94A3B8"), 5, 55.0, 180.0, 0.22)
		_air_jumps_left = 1 if GameState.has_ability(&"double_jump") else 0
		if _dash_cd > 0.0 and state != State.DASH:
			_dash_cd = minf(_dash_cd, 0.08)
	_was_on_floor = on_floor

	if state == State.HURT:
		_hurt_time -= delta
		if _water_depth > 0 and GameState.has_ability(&"hydro_thruster"):
			velocity = velocity.move_toward(Vector2.ZERO, 420.0 * delta)
			move_and_slide()
			if _hurt_time <= 0.0:
				state = State.SWIM
			return
		if _hurt_time <= 0.0:
			state = State.SWIM if (_water_depth > 0 and GameState.has_ability(&"hydro_thruster")) else State.NORMAL
	elif _wall_lock <= 0.0:
		var speed_scale := 1.0
		if wet_slow:
			speed_scale *= 0.55
		if _tether_target != null:
			speed_scale *= 0.5
		if state == State.ATTACK:
			speed_scale *= (0.0 if on_floor else 0.6)
		var target := dir * RUN_SPEED * speed_scale
		var accel := RUN_SPEED / GROUND_ACCEL_TIME * (1.0 if on_floor else AIR_MULT)
		velocity.x = move_toward(velocity.x, target, accel * delta)

	# Jump: tick-stamped buffer + coyote -> then Double Jump if airborne.
	if on_floor and velocity.y >= 0.0:
		_last_ground_tick = _tick
	if Input.is_action_just_pressed("jump"):
		_last_press_tick = _tick
	if state != State.HURT \
			and _tick - _last_press_tick <= BUFFER_TICKS \
			and _tick - _last_ground_tick <= COYOTE_TICKS:
		velocity.y = JUMP_VELOCITY * (0.65 if wet_slow else 1.0)
		_last_press_tick = NEVER
		_last_ground_tick = NEVER
		_squash(Vector2(0.86, 1.16), 0.14)
		AudioManager.play_sfx(&"jump")
		VfxBurst.spawn(get_parent(), global_position, Color("CBD5E1"), 4, 48.0, 160.0, 0.18)
		if not Input.is_action_pressed("jump"):
			velocity.y *= JUMP_CUT
	elif state != State.HURT \
			and Input.is_action_just_pressed("jump") \
			and _air_jumps_left > 0 \
			and not wet_slow:
		_air_jumps_left -= 1
		velocity.y = DOUBLE_JUMP_VELOCITY
		_last_press_tick = NEVER
		_jet_flash = 0.16
		_squash(Vector2(0.84, 1.18), 0.14)
		AudioManager.play_sfx(&"double_jump")
		VfxBurst.spawn(get_parent(), global_position, TETHER_COLOR, 7, 70.0, 120.0, 0.24)

	if Input.is_action_just_released("jump") and velocity.y < 0.0:
		velocity.y *= JUMP_CUT

	var g := FALL_GRAVITY if velocity.y > 0.0 else RISE_GRAVITY
	if Input.is_action_pressed("jump") and absf(velocity.y) < APEX_THRESHOLD:
		g *= APEX_HANG
	if wet_slow:
		g *= 0.45
	velocity.y = minf(velocity.y + g * delta, MAX_FALL * (0.45 if wet_slow else 1.0))

	_corner_correct(delta)
	move_and_slide()

	# Enter Magnetic Grip if pushing into a magnetized wall while airborne
	if state == State.NORMAL and not is_on_floor() and _touching_magnetic_wall():
		var pushing := (dir < -0.1 and _wall_normal_x > 0.0) or (dir > 0.1 and _wall_normal_x < 0.0)
		if pushing:
			state = State.WALL_GRIP
			velocity = Vector2.ZERO


func _corner_correct(delta: float) -> void:
	if velocity.y >= 0.0:
		return
	var motion := Vector2(0.0, velocity.y * delta)
	if not test_move(global_transform, motion):
		return
	for i in range(1, CORNER_PX + 1):
		for s in [1, -1]:
			var offset := Vector2(float(i * s), 0.0)
			if not test_move(global_transform.translated(offset), motion):
				global_position.x += offset.x
				return


func _update_safe_position() -> void:
	if is_on_floor():
		_safe_timer += 1
		if _safe_timer >= 20:
			_last_safe_pos = global_position
	else:
		_safe_timer = 0


func _fall_reset() -> void:
	velocity = Vector2.ZERO
	global_position = _last_safe_pos
	camera.reset_smoothing()
	health.invuln_time = 1.0
	if health.damage(1):
		_after_damage()


# =========================================================================
# Melee
# =========================================================================
func _handle_attack_input() -> void:
	if not Input.is_action_just_pressed("attack"):
		return
	if state in [State.NORMAL, State.SWIM]:
		_start_attack(_next_combo)
	elif state == State.ATTACK:
		_attack_buffered = true


func _start_attack(index: int) -> void:
	state = State.ATTACK
	_combo_index = index
	_attack_time = 0.0
	_attack_buffered = false
	_combo_window = 0.0
	var step: Dictionary = COMBO[index]
	hitbox.damage = step["damage"]
	hitbox.knockback = step["kb"]
	var box_size: Vector2 = step["box"]
	var box_off: Vector2 = step["offset"]
	if hitbox_shape.shape is RectangleShape2D:
		(hitbox_shape.shape as RectangleShape2D).size = box_size
	hitbox_shape.position = Vector2(box_off.x * facing, box_off.y)
	if is_on_floor():
		velocity.x = facing * float(step["lunge"])
	AudioManager.play_sfx(&"melee_swing")


func _tick_attack(delta: float) -> void:
	_attack_time += delta
	var step: Dictionary = COMBO[_combo_index]
	var window: Vector2 = step["active"]
	var live := _attack_time >= window.x and _attack_time <= window.y
	if live != hitbox.monitoring:
		hitbox.set_active(live)
	if live and GameState.has_firmware(&"arc_deflect"):
		_deflect_nearby_bolts()
	if _attack_time >= float(step["time"]):
		hitbox.set_active(false)
		if _attack_buffered and _combo_index < COMBO.size() - 1:
			_start_attack(_combo_index + 1)
		else:
			state = State.SWIM if (_water_depth > 0 and GameState.has_ability(&"hydro_thruster")) else State.NORMAL
			_next_combo = 0 if _combo_index >= COMBO.size() - 1 else _combo_index + 1
			_combo_window = COMBO_WINDOW


func _deflect_nearby_bolts() -> void:
	var swing_pos := global_position + Vector2(21.0 * facing, -16.0)
	for child in get_parent().get_children():
		if child is Projectile and not (child as Projectile).player_team:
			var p := child as Projectile
			if p.global_position.distance_to(swing_pos) <= 34.0:
				p.queue_free()
				Projectile.spawn(get_parent(), p.global_position, -p.velocity * 1.2, PULSE_DAMAGE, true)


func _on_hit_landed(target_hurtbox: HurtboxComponent) -> void:
	var gain := float(COMBO[_combo_index]["charge"])
	if GameState.has_firmware(&"kinetic_siphon"):
		gain *= 1.35
	GameState.add_charge(gain)
	var heavy := _combo_index >= 2
	camera.add_trauma(0.42 if heavy else 0.24)
	AudioManager.play_sfx(&"hit_impact")
	var spark_pos := target_hurtbox.global_position if target_hurtbox != null else global_position + Vector2(16.0 * facing, -14.0)
	VfxBurst.spawn(get_parent(), spark_pos, Color("FACC15") if heavy else TETHER_COLOR, 12 if heavy else 7, 130.0 if heavy else 95.0, 220.0, 0.26)
	_hit_stop(0.065 if heavy else HITSTOP)


func _hit_stop(duration: float = HITSTOP) -> void:
	_hit_stop_id += 1
	var my_id := _hit_stop_id
	Engine.time_scale = 0.05
	await get_tree().create_timer(duration, true, false, true).timeout
	if my_id == _hit_stop_id:
		Engine.time_scale = 1.0


# =========================================================================
# Pulse Shot
# =========================================================================
func _handle_pulse_input() -> void:
	if not Input.is_action_just_pressed("shoot") or _pulse_cd > 0.0:
		return
	if state in [State.HURT, State.DASH]:
		return
	if not GameState.spend_charge(PULSE_COST):
		EventBus.toast.emit("LOW CHARGE")
		return
	_pulse_cd = PULSE_COOLDOWN
	_shoot_anim_t = 0.22
	_squash(Vector2(0.90, 1.08), 0.10)
	var origin := global_position + Vector2(18.0 * facing, -16.0)
	Projectile.spawn(get_parent(), origin, Vector2(PULSE_SPEED * facing, 0.0), PULSE_DAMAGE, true)
	AudioManager.play_sfx(&"pulse_shot")
	VfxBurst.spawn(get_parent(), origin, TETHER_COLOR, 4, 65.0, 40.0, 0.14)


# =========================================================================
# Tech: tap = hack, hold = EMP
# =========================================================================
func _handle_tech_input(delta: float) -> void:
	if Input.is_action_just_pressed("tech"):
		_tech_down = true
		_tech_hold = 0.0
		_emp_fired = false
	if not _tech_down:
		return
	if Input.is_action_pressed("tech"):
		_tech_hold += delta
		if _tech_hold >= EMP_HOLD and not _emp_fired and GameState.has_ability(&"emp_burst"):
			_emp_fired = true
			_fire_emp()
	else:
		_tech_down = false
		if not _emp_fired:
			_tap_hack()


func _tap_hack() -> void:
	if _tether_target != null:
		_cancel_tether()
		return
	if _hack_candidate != null:
		_tether_target = _hack_candidate
		_tether_progress = 0.0
		var dx := _tether_target.global_position.x - global_position.x
		if absf(dx) > 4.0:
			facing = 1 if dx > 0.0 else -1
		EventBus.hack_progress.emit(0.0)
		AudioManager.play_sfx(&"hack_tick")


func _effective_hack_range() -> float:
	return HACK_RANGE * (1.4 if GameState.has_firmware(&"extended_tether") else 1.0)


func _update_hack_candidate() -> void:
	var best: HackableComponent = null
	var best_score := INF
	var center := global_position + Vector2(0.0, -14.0)
	var max_r := _effective_hack_range()
	for node in get_tree().get_nodes_in_group(&"hackable"):
		var h := node as HackableComponent
		if h == null or not h.can_be_hacked(GameState.splicer_level()):
			continue
		var to := h.global_position - center
		var d := to.length()
		if d > max_r:
			continue
		var score := d + (24.0 if signf(to.x) != float(facing) and absf(to.x) > 8.0 else 0.0)
		if score < best_score:
			best_score = score
			best = h
	if best != _hack_candidate:
		if _hack_candidate != null and is_instance_valid(_hack_candidate):
			_hack_candidate.highlighted = false
		_hack_candidate = best
	if _hack_candidate != null:
		_hack_candidate.highlighted = _tether_target == null


func _tick_tether(delta: float) -> void:
	if _tether_target == null:
		return
	if not is_instance_valid(_tether_target) or not _tether_target.can_be_hacked(GameState.splicer_level()):
		_cancel_tether()
		return
	var center := global_position + Vector2(0.0, -14.0)
	var break_r := HACK_BREAK_RANGE * (1.4 if GameState.has_firmware(&"extended_tether") else 1.0)
	if center.distance_to(_tether_target.global_position) > break_r or state == State.HURT:
		_cancel_tether()
		return
	var speed_mult := 1.25 if GameState.has_firmware(&"extended_tether") else 1.0
	_tether_progress += (delta * speed_mult) / maxf(0.05, _tether_target.breach_time)
	EventBus.hack_progress.emit(minf(_tether_progress, 1.0))
	if _tether_progress >= 1.0:
		var target := _tether_target
		var pos := target.global_position
		_cancel_tether()
		target.complete(self)
		AudioManager.play_sfx(&"hack_complete", 0.0)
		VfxBurst.spawn(get_parent(), pos, Color("34D399"), 10, 95.0, 100.0, 0.30)


func _cancel_tether() -> void:
	_tether_target = null
	_tether_progress = 0.0
	EventBus.hack_progress.emit(-1.0)


func _fire_emp() -> void:
	if _emp_cd > 0.0:
		return
	if not GameState.spend_charge(EMP_COST):
		EventBus.toast.emit("EMP NEEDS %d CHARGE" % int(EMP_COST))
		return
	_emp_cd = EMP_COOLDOWN
	var center := global_position + Vector2(0.0, -13.0)
	for node in get_tree().get_nodes_in_group(&"emp_receiver"):
		var r := node as EmpReceiverComponent
		if r != null and r.global_position.distance_to(center) <= EMP_RADIUS:
			r.on_emp()
	var wave := EmpWave.new()
	wave.radius = EMP_RADIUS
	wave.global_position = center
	get_parent().add_child(wave)
	camera.add_trauma(0.55)
	AudioManager.play_sfx(&"emp_blast", 0.04)
	AudioManager.duck_music(-6.0, 0.22, 0.45)
	VfxBurst.spawn(get_parent(), center, TETHER_COLOR, 18, 155.0, 60.0, 0.34)


# =========================================================================
# Damage / death
# =========================================================================
func _on_hurt(hb: HitboxComponent) -> void:
	if is_phase_dashing():
		return
	_after_damage()
	var away := signf(global_position.x - hb.global_position.x)
	if away == 0.0:
		away = -float(facing)
	velocity = Vector2(away * maxf(hb.knockback, 90.0), -120.0)


func _after_damage() -> void:
	GameState.set_hp(health.current)
	_cancel_tether()
	hitbox.set_active(false)
	hurtbox.enabled = true
	if state != State.DEAD:
		state = State.HURT
		_hurt_time = HURT_TIME
	_flash.flash(0.12)
	camera.add_trauma(0.62)
	AudioManager.play_sfx(&"player_hurt")
	AudioManager.duck_music(-7.0, 0.18, 0.40)
	VfxBurst.spawn(get_parent(), global_position + Vector2(0.0, -14.0), Color("FF3B5C"), 12, 120.0, 220.0, 0.28)


func _die() -> void:
	state = State.DEAD
	velocity = Vector2.ZERO
	_cancel_tether()
	hitbox.set_active(false)
	EventBus.player_died.emit()
	await get_tree().create_timer(1.0).timeout
	SceneManager.respawn()


# =========================================================================
# Visuals
# =========================================================================
func _is_laptop_hacking() -> bool:
	return _tether_target != null and is_on_floor() and absf(velocity.x) < 12.0


func _set_strip(tex: Texture2D, hframes: int, frame_idx: int) -> void:
	if sprite.texture != tex:
		sprite.texture = tex
		sprite.hframes = hframes
	sprite.frame = clampi(frame_idx, 0, hframes - 1)


func _update_visuals() -> void:
	sprite.flip_h = facing < 0
	var bob := 0.0
	var scale_v := Vector2.ONE
	var target_rot := 0.0
	var t := Time.get_ticks_msec() / 1000.0
	var in_water := _water_depth > 0
	var swimming_pose := state == State.SWIM or (in_water and not is_on_floor())
	if state == State.DEAD:
		sprite.modulate = Color(1, 1, 1, 0.5)
	elif state == State.DASH:
		sprite.modulate = Color(0.75, 1.0, 1.0, 0.92)
	elif health.is_invulnerable():
		sprite.modulate = Color(1, 1, 1, 0.45 if int(t * 20.0) % 2 == 0 else 1.0)
	else:
		sprite.modulate = Color.WHITE

	if state == State.DEAD:
		_set_strip(TEX_DEATH, 6, 5)
	elif state == State.HURT:
		var hf := clampf(1.0 - (_hurt_time / HURT_TIME), 0.0, 0.99)
		_set_strip(TEX_HURT, 4, int(hf * 4.0))
	elif state == State.ATTACK:
		var step_time: float = float(COMBO[_combo_index]["time"])
		var frac := clampf(_attack_time / maxf(step_time, 0.05), 0.0, 0.99)
		if in_water:
			_set_strip(TEX_SWIM_ATK, 5, int(frac * 5.0))
			bob = roundf(sin(t * 5.0) * 1.2)
			target_rot = clampf(velocity.y * 0.0020 * float(facing), -0.28, 0.28)
		elif _combo_index == 0:
			_set_strip(TEX_ATK1, 4, int(frac * 4.0))
		elif _combo_index == 1:
			_set_strip(TEX_ATK2, 4, int(frac * 4.0))
		else:
			_set_strip(TEX_ATK3, 6, int(frac * 6.0))
	elif state == State.DASH:
		var df := clampf(_dash_time / DASH_TIME, 0.0, 0.99)
		if in_water:
			_set_strip(TEX_SWIM, 8, int(df * 8.0))
			target_rot = clampf(velocity.y * 0.0024 * float(facing), -0.35, 0.35)
		else:
			_set_strip(TEX_DASH, 4, int(df * 4.0))
	elif _shoot_anim_t > 0.0:
		var sf := clampf(1.0 - (_shoot_anim_t / 0.22), 0.0, 0.99)
		if in_water:
			_set_strip(TEX_SWIM_ATK, 5, int(sf * 5.0))
			bob = roundf(sin(t * 5.0) * 1.2)
			target_rot = clampf(velocity.y * 0.0020 * float(facing), -0.28, 0.28)
		else:
			_set_strip(TEX_TECH, 4, int(sf * 4.0))
	elif _is_laptop_hacking():
		_set_strip(TEX_HACK_LAPTOP, 4, int(t * 8.0) % 4)
	elif _tether_target != null or (_tech_down and _tech_hold > 0.12):
		if in_water:
			_set_strip(TEX_SWIM_ATK, 5, 1 + (int(t * 8.0) % 3))
			bob = roundf(sin(t * 5.0) * 1.2)
		else:
			_set_strip(TEX_TECH, 4, int(t * 8.0) % 4)
	elif swimming_pose:
		var swim_fps := 11.0 if velocity.length() > 18.0 else 5.5
		_set_strip(TEX_SWIM, 8, int(t * swim_fps) % 8)
		bob = roundf(sin(t * 4.5) * 1.5)
		target_rot = clampf(velocity.y * 0.0022 * float(facing), -0.32, 0.32)
	elif state == State.WALL_GRIP:
		_set_strip(TEX_JUMP, 4, 1)
	elif not is_on_floor():
		var jf := 1 if velocity.y < -40.0 else (2 if absf(velocity.y) <= 40.0 else 3)
		_set_strip(TEX_JUMP, 4, jf)
	elif absf(velocity.x) > 10.0:
		_set_strip(TEX_RUN, 8, int(t * RUN_ANIM_FPS) % 8)
	else:
		_set_strip(TEX_IDLE, 5, int(t * 6.0) % 5)

	sprite.scale = scale_v
	sprite.rotation = lerpf(sprite.rotation, target_rot, 0.22)
	sprite.position = Vector2(0.0, (-18.0 if (in_water and (swimming_pose or state == State.ATTACK or _shoot_anim_t > 0.0)) else -22.0) + bob)


func _draw() -> void:
	# Underwater swimming hydro-thruster & kick bubble trail
	if _water_depth > 0 and state != State.DEAD:
		var bt := Time.get_ticks_msec() / 1000.0
		var moving_fast := velocity.length() > 24.0
		var b_count := 4 if moving_fast else 2
		for i in range(b_count):
			var phase_b := fmod(bt * (2.2 if moving_fast else 1.2) + float(i) / float(b_count), 1.0)
			var bx := -12.0 * float(facing) - float(facing) * phase_b * (16.0 if moving_fast else 5.0) + sin(bt * 6.0 + float(i) * 2.3) * 2.0
			var by := -10.0 - phase_b * 14.0
			var br := lerpf(2.0, 0.8, phase_b)
			draw_circle(Vector2(bx, by), br, Color(0.65, 0.95, 1.0, (1.0 - phase_b) * 0.55))
	# Cyber Dash ghost trail
	if state == State.DASH:
		for i in range(_dash_ghosts.size()):
			var lp := to_local(_dash_ghosts[i])
			var alpha := 0.15 + 0.12 * float(i)
			draw_rect(Rect2(lp.x - 5, lp.y - 26, 10, 24), Color(0.16, 0.96, 1.0, alpha))
	# Double Jump / Wall Jump heel thruster burst
	if _jet_flash > 0.0:
		var a := clampf(_jet_flash / 0.16, 0.0, 1.0)
		draw_circle(Vector2(-3, -2), 4.0 * a, Color(0.16, 0.96, 1.0, a))
		draw_circle(Vector2(3, -2), 4.0 * a, Color(0.16, 0.96, 1.0, a))
	# Magnetic Grip sparks
	if state == State.WALL_GRIP:
		draw_circle(Vector2(-_wall_normal_x * 6.0, -6.0), 2.0, Color("2AF5FF"))
		draw_circle(Vector2(-_wall_normal_x * 6.0, -18.0), 2.0, Color("2AF5FF"))
	# Arc-Baton swing
	if state == State.ATTACK and hitbox.monitoring:
		var c := Vector2(10.0 * facing, -14.0)
		var a0 := -1.2 if facing > 0 else PI - 0.2
		var a1 := 0.2 if facing > 0 else PI + 1.2
		draw_arc(c, 17.0, a0, a1, 10, Color("2AF5FF"), 2.0)
		draw_arc(c, 14.0, a0, a1, 10, Color("E0FFFF"), 1.0)
	# Pulse Shot muzzle flare at extended hand
	if _shoot_anim_t > 0.13:
		var mf := clampf((_shoot_anim_t - 0.13) / 0.09, 0.0, 1.0)
		var mp := Vector2(18.0 * facing, -16.0)
		draw_circle(mp, 5.5 * mf, Color(0.16, 0.96, 1.0, 0.75 * mf))
		draw_circle(mp, 2.5 * mf, Color(0.92, 1.0, 1.0, mf))
	# Hack tether
	if _tether_target != null and is_instance_valid(_tether_target):
		var from := Vector2(9.5 * facing, -7.0) if _is_laptop_hacking() else Vector2(8.0 * facing, -14.0)
		var to := to_local(_tether_target.global_position)
		var seg := 6
		var t := Time.get_ticks_msec() / 1000.0
		var prev := from
		for i in range(1, seg + 1):
			var f := float(i) / seg
			var p := from.lerp(to, f) + Vector2(0.0, sin(t * 30.0 + i * 1.7) * 2.0 * (1.0 - absf(f - 0.5) * 2.0))
			draw_line(prev, p, TETHER_COLOR, 1.0)
			prev = p
		draw_arc(to, 9.0, -PI * 0.5, -PI * 0.5 + TAU * _tether_progress, 20, TETHER_COLOR, 2.0)
