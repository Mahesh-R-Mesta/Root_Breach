extends Control
## Compact Metroidvania "Capability Acquired" modal window.
## Pauses the game when Kael unlocks a new ability, displays its pixel-art icon,
## description, and Desktop + Android Touch controls, and resumes cleanly on close.

const CAPABILITY_INFO: Dictionary = {
	&"emp_burst": {
		"name": "EMP CORE // EMP BURST",
		"desc": "Discharge a 360-degree shockwave that stuns bots,\nstrips shields, and opens Blue EMP Barriers.",
		"controls": "PC: HOLD [E / L]   |   TOUCH: HOLD [TEC]",
		"icon": "res://assets/art/ui/abilities/emp_burst.png",
		"accent": Color("2AF5FF"),
	},
	&"double_jump": {
		"name": "PULSE BOOTS // DOUBLE JUMP",
		"desc": "Thruster soles fire a mid-air plasma burst,\nallowing Kael to jump a second time in the air.",
		"controls": "PC: [SPACE / Z] IN AIR   |   TOUCH: [JMP] IN AIR",
		"icon": "res://assets/art/ui/abilities/double_jump.png",
		"accent": Color("34D399"),
	},
	&"cyber_dash": {
		"name": "PHASE BOOSTER // CYBER DASH",
		"desc": "High-speed invulnerable phase dash that passes\nstraight through Red Laser Gates and enemy strikes.",
		"controls": "PC: [SHIFT / K]   |   TOUCH: [DSH]",
		"icon": "res://assets/art/ui/abilities/cyber_dash.png",
		"accent": Color("38BDF8"),
	},
	&"network_override": {
		"name": "SPLICER-04 LV.2 // NETWORK OVERRIDE",
		"desc": "Unlock Level-2 bulkheads and hijack stunned\nCombat Androids or crash Heavy Enforcer armor.",
		"controls": "PC: TAP [E / L]   |   TOUCH: TAP [TEC]",
		"icon": "res://assets/art/ui/abilities/network_override.png",
		"accent": Color("34D399"),
	},
	&"hydro_thruster": {
		"name": "HYDRO-THRUSTER // 360 SWIM",
		"desc": "Aquatic propulsion pack granting full 360-degree\nunderwater movement and boosted swim dashes.",
		"controls": "PC: [WASD / ARROWS] IN WATER   |   TOUCH: [STICK]",
		"icon": "res://assets/art/ui/abilities/hydro_thruster.png",
		"accent": Color("22D3EE"),
	},
	&"magnetic_grip": {
		"name": "MAGNETIC GLOVES // WALL GRIP",
		"desc": "Electromagnetic palms cling to metallic walls and\nlaunch wall-jumps to scale vertical shafts.",
		"controls": "PC: PUSH WALL + [SPACE]   |   TOUCH: WALL + [JMP]",
		"icon": "res://assets/art/ui/abilities/magnetic_grip.png",
		"accent": Color("FACC15"),
	},
}

const MODAL_SIZE := Vector2(328, 152)
const CLOSE_GRACE := 0.35

var _open: bool = false
var _queue: Array[StringName] = []
var _current_id: StringName = &""
var _current_tex: Texture2D = null
var _open_t: float = 0.0
var _btn_rect: Rect2 = Rect2()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	mouse_filter = Control.MOUSE_FILTER_STOP
	EventBus.ability_unlocked.connect(_on_ability_unlocked)


func _on_ability_unlocked(ability: StringName) -> void:
	if GameState.suppress_ability_popup or not CAPABILITY_INFO.has(ability):
		return
	if _open:
		if ability != _current_id and not _queue.has(ability):
			_queue.append(ability)
		return
	show_capability(ability)


func show_capability(ability: StringName) -> void:
	if not CAPABILITY_INFO.has(ability):
		return
	_current_id = ability
	var info: Dictionary = CAPABILITY_INFO[ability]
	var icon_path: String = String(info["icon"])
	_current_tex = load(icon_path) as Texture2D if ResourceLoader.exists(icon_path) else null
	_open = true
	_open_t = 0.0
	visible = true
	get_tree().paused = true
	queue_redraw()


func close_modal() -> void:
	if not _open:
		return
	AudioManager.play_sfx(&"ui_confirm", 0.0)
	if not _queue.is_empty():
		var nxt: StringName = _queue.pop_front()
		show_capability(nxt)
		return
	_open = false
	_current_id = &""
	_current_tex = null
	visible = false
	get_tree().paused = false
	queue_redraw()


func is_open() -> bool:
	return _open


func _process(delta: float) -> void:
	if not _open:
		return
	_open_t += delta / maxf(Engine.time_scale, 0.0001)
	if _open_t <= 0.5:
		queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if not _open:
		return
	if _open_t < CLOSE_GRACE:
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("jump") or event.is_action_pressed("attack") \
			or event.is_action_pressed("tech") or event.is_action_pressed("pause") \
			or event.is_action_pressed("map") or (event is InputEventKey and event.pressed and (event as InputEventKey).keycode in [KEY_ENTER, KEY_KP_ENTER]):
		close_modal()
		get_viewport().set_input_as_handled()


func _gui_input(event: InputEvent) -> void:
	if not _open or _open_t < CLOSE_GRACE:
		return
	var tap_pos := Vector2(-1, -1)
	if event is InputEventScreenTouch and (event as InputEventScreenTouch).pressed:
		tap_pos = (event as InputEventScreenTouch).position
	elif event is InputEventMouseButton and (event as InputEventMouseButton).pressed and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		tap_pos = (event as InputEventMouseButton).position
	if tap_pos.x >= 0.0:
		close_modal()


func _draw() -> void:
	if not _open or not CAPABILITY_INFO.has(_current_id):
		return
	var info: Dictionary = CAPABILITY_INFO[_current_id]
	var accent: Color = info["accent"]
	var font := ThemeDB.fallback_font
	var vw := maxf(size.x, 480.0)
	var vh := maxf(size.y, 270.0)
	var origin := ((Vector2(vw, vh) - MODAL_SIZE) * 0.5).round()

	# Dimmed backdrop
	draw_rect(Rect2(0, 0, vw, vh), Color(0.02, 0.03, 0.05, 0.72))

	# Compact modal card
	var card := Rect2(origin, MODAL_SIZE)
	draw_rect(card, Color(0.045, 0.062, 0.095, 0.97))
	draw_rect(card, accent, false, 1.5)
	draw_rect(Rect2(origin + Vector2(3, 3), MODAL_SIZE - Vector2(6, 6)), Color(accent.r, accent.g, accent.b, 0.25), false, 0.8)

	# Header bar
	draw_rect(Rect2(origin.x + 1, origin.y + 1, MODAL_SIZE.x - 2, 18), Color(accent.r, accent.g, accent.b, 0.16))
	draw_string(font, Vector2(origin.x, origin.y + 13), "CAPABILITY ACQUIRED", HORIZONTAL_ALIGNMENT_CENTER, MODAL_SIZE.x, 8, accent)

	# Left framed pixel-art icon box (56x56)
	var icon_box := Rect2(origin + Vector2(14, 28), Vector2(58, 58))
	draw_rect(icon_box, Color(0.025, 0.038, 0.06, 0.95))
	draw_rect(icon_box, accent, false, 1.0)
	if _current_tex != null:
		# Draw crisp pixel-art icon centered inside the 58x58 frame
		var icon_rect := Rect2(icon_box.position + Vector2(5, 5), Vector2(48, 48))
		draw_texture_rect(_current_tex, icon_rect, false)

	# Right title + multi-line description
	var tx := origin.x + 82.0
	var tw := MODAL_SIZE.x - 94.0
	draw_string(font, Vector2(tx, origin.y + 40), String(info["name"]), HORIZONTAL_ALIGNMENT_LEFT, tw, 8, Color.WHITE)
	var lines := String(info["desc"]).split("\n")
	for i in range(lines.size()):
		draw_string(font, Vector2(tx, origin.y + 58 + float(i) * 13.0), lines[i], HORIZONTAL_ALIGNMENT_LEFT, tw, 7, Color("CBD5E1"))

	# Controls bar
	var ctrl_rect := Rect2(origin + Vector2(14, 94), Vector2(MODAL_SIZE.x - 28, 22))
	draw_rect(ctrl_rect, Color(0.07, 0.10, 0.16, 0.95))
	draw_rect(ctrl_rect, Color("3B475C"), false, 1.0)
	draw_string(font, Vector2(ctrl_rect.position.x, ctrl_rect.position.y + 14), String(info["controls"]), HORIZONTAL_ALIGNMENT_CENTER, ctrl_rect.size.x, 7, Color("FACC15"))

	# Continue button
	_btn_rect = Rect2(origin + Vector2((MODAL_SIZE.x - 132.0) * 0.5, 123), Vector2(132, 20))
	var ready := _open_t >= CLOSE_GRACE
	draw_rect(_btn_rect, Color(accent.r, accent.g, accent.b, 0.24 if ready else 0.08))
	draw_rect(_btn_rect, accent if ready else Color("3B475C"), false, 1.0)
	draw_string(font, Vector2(_btn_rect.position.x, _btn_rect.position.y + 13), "CONTINUE  [SPACE / TAP]", HORIZONTAL_ALIGNMENT_CENTER, _btn_rect.size.x, 7, Color.WHITE if ready else Color("64748B"))
