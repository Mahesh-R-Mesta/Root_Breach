extends Control
## Full Android / Mobile Touch Controls for NEURAL COLLAPSE.
## Features:
##   - Dynamic floating left thumbstick (centers where left thumb touches, clamped to safe area)
##   - Multi-touch right-hand action cluster: JMP, ATK, TEC (tap=Hack, hold=EMP with live ring), DSH, PLS
##   - Top-right MAP/PAUSE touch button
##   - DisplayServer safe-area insets, haptic vibration, SettingsManager opacity/scale/mode
##   - Auto-hides and releases inputs cleanly when paused or on Title/Ending screens

const BASE_STICK_CENTER := Vector2(42, 228)
const BASE_STICK_RADIUS := 26.0
const DEADZONE := 0.22
const EMP_HOLD_TIME := 0.35
const BUTTON_ICONS := {
	&"jump": preload("res://assets/art/ui/touch/jump.png"),
	&"attack": preload("res://assets/art/ui/touch/attack.png"),
	&"tech": preload("res://assets/art/ui/touch/tech.png"),
	&"dash": preload("res://assets/art/ui/touch/dash.png"),
	&"shoot": preload("res://assets/art/ui/touch/shoot.png"),
}
const BASE_BUTTONS := {
	&"jump": {"pos": Vector2(436, 226), "r": 21.0, "label": "JMP", "color": Color("34D399")},
	&"attack": {"pos": Vector2(388, 238), "r": 16.5, "label": "ATK", "color": Color("FF3B5C")},
	&"tech": {"pos": Vector2(390, 194), "r": 15.5, "label": "TEC", "color": Color("2AF5FF")},
	&"dash": {"pos": Vector2(438, 176), "r": 14.5, "label": "DSH", "color": Color("38BDF8")},
	&"shoot": {"pos": Vector2(346, 240), "r": 14.0, "label": "PLS", "color": Color("FACC15")},
}

var _rest_stick_center: Vector2 = BASE_STICK_CENTER
var _stick_center: Vector2 = BASE_STICK_CENTER
var _stick_radius: float = BASE_STICK_RADIUS
var _buttons: Dictionary = {}
var _stick_touch: int = -1
var _stick_vec: Vector2 = Vector2.ZERO
var _button_touch: Dictionary = {}   # touch index -> action
var _pressed: Dictionary = {}        # action -> true
var _active: bool = false
var _touch_seen: bool = false
var _force_preview: bool = false
var _tech_hold_t: float = 0.0
var _emp_vibrated: bool = false
var _safe_insets: Vector4 = Vector4.ZERO


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_touch_seen = OS.has_feature("android") or OS.has_feature("ios") \
			or DisplayServer.is_touchscreen_available() \
			or "--touch" in OS.get_cmdline_user_args()
	SettingsManager.settings_changed.connect(_rebuild_layout)
	resized.connect(_rebuild_layout)
	_rebuild_layout()


func set_preview(enabled: bool) -> void:
	_force_preview = enabled
	_rebuild_layout()


func is_touch_active() -> bool:
	return _active


func _should_show() -> bool:
	if _force_preview:
		return true
	match SettingsManager.touch_mode:
		1:
			return true
		2:
			return false
		_:
			return _touch_seen


func _rebuild_layout() -> void:
	_active = _should_show()
	visible = _active and not get_tree().paused
	var vw := maxf(size.x, 480.0)
	var vh := maxf(size.y, 270.0)
	_safe_insets = _safe_area_insets(vw, vh)
	var sc := clampf(SettingsManager.touch_scale, 0.75, 1.35)
	_stick_radius = BASE_STICK_RADIUS * sc
	_rest_stick_center = Vector2(
		clampf(BASE_STICK_CENTER.x + _safe_insets.x, _stick_radius + 12.0, 120.0),
		clampf(vh - (270.0 - BASE_STICK_CENTER.y) - _safe_insets.w, vh * 0.55, vh - _stick_radius - 12.0)
	)
	if _stick_touch == -1:
		_stick_center = _rest_stick_center
	_buttons.clear()
	for action: StringName in BASE_BUTTONS:
		var b: Dictionary = BASE_BUTTONS[action]
		var bp: Vector2 = b["pos"]
		var r := float(b["r"]) * sc
		var from_right := 480.0 - bp.x
		var from_bottom := 270.0 - bp.y
		var nx := vw - from_right - _safe_insets.y
		var ny := (bp.y + _safe_insets.z) if action == &"map" else (vh - from_bottom - _safe_insets.w)
		_buttons[action] = {
			"pos": Vector2(nx, ny),
			"r": r,
			"label": String(b["label"]),
			"color": b["color"],
		}
	modulate.a = clampf(SettingsManager.touch_opacity, 0.2, 1.0)
	queue_redraw()


func _process(delta: float) -> void:
	var want_vis := _should_show() and not get_tree().paused
	_active = _should_show()
	if visible != want_vis:
		visible = want_vis
		if not want_vis:
			release_all()
		else:
			_rebuild_layout()
	if not visible:
		return
	if _pressed.has(&"tech"):
		_tech_hold_t += delta
		if _tech_hold_t >= EMP_HOLD_TIME and not _emp_vibrated and GameState.has_ability(&"emp_burst"):
			_emp_vibrated = true
			_vibrate(26)
		queue_redraw()
	elif _tech_hold_t > 0.0:
		_tech_hold_t = 0.0
		_emp_vibrated = false
		queue_redraw()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		release_all()
	elif what == NOTIFICATION_APPLICATION_RESUMED or what == NOTIFICATION_APPLICATION_FOCUS_IN:
		call_deferred("_rebuild_layout")


## Returns Vector4(left, right, top, bottom) safe-area insets in viewport px.
func _safe_area_insets(vw: float = 480.0, vh: float = 270.0) -> Vector4:
	var screen := DisplayServer.screen_get_size()
	if screen.x <= 0 or screen.y <= 0:
		return Vector4.ZERO
	var safe := DisplayServer.get_display_safe_area()
	if safe.size.x <= 0 or safe.size.y <= 0:
		return Vector4.ZERO
	var sx := vw / float(screen.x)
	var sy := vh / float(screen.y)
	var left := clampf(float(safe.position.x) * sx, 0.0, 48.0)
	var top := clampf(float(safe.position.y) * sy, 0.0, 24.0)
	var right := clampf(float(screen.x - safe.end.x) * sx, 0.0, 48.0)
	var bottom := clampf(float(screen.y - safe.end.y) * sy, 0.0, 24.0)
	return Vector4(left, right, top, bottom)


func _vibrate(ms: int) -> void:
	if SettingsManager.haptics_enabled and (OS.has_feature("android") or OS.has_feature("ios")):
		Input.vibrate_handheld(ms)


func _input(event: InputEvent) -> void:
	if get_tree().paused:
		return
	if event is InputEventScreenTouch:
		var e := event as InputEventScreenTouch
		if not _touch_seen:
			_touch_seen = true
			_rebuild_layout()
		if not _active:
			return
		if e.pressed:
			_on_press(e.index, e.position)
		else:
			_on_release(e.index)
	elif event is InputEventScreenDrag and _active:
		var d := event as InputEventScreenDrag
		if d.index == _stick_touch:
			_update_stick(d.position)


func _on_press(index: int, pos: Vector2) -> void:
	# Reserve top-right HUD corner for MAP and PAUSE buttons
	var vw := maxf(size.x, 480.0)
	if pos.x >= vw - 96.0 - _safe_insets.y and pos.y <= 38.0 + _safe_insets.z:
		return
	for action: StringName in _buttons:
		var b: Dictionary = _buttons[action]
		if pos.distance_to(b["pos"]) <= float(b["r"]) + 7.0:
			_button_touch[index] = action
			_set_action(action, true)
			_vibrate(14)
			queue_redraw()
			return
	if _stick_touch == -1 and pos.x < maxf(size.x, 480.0) * 0.48 and pos.y >= 42.0:
		_stick_touch = index
		var vh := maxf(size.y, 270.0)
		# Dynamic floating thumbstick centers where the thumb lands (clamped safely)
		_stick_center = Vector2(
			clampf(pos.x, _stick_radius + _safe_insets.x + 4.0, maxf(size.x, 480.0) * 0.36),
			clampf(pos.y, vh * 0.44, vh - _stick_radius - _safe_insets.w - 4.0)
		)
		_update_stick(pos)


func _on_release(index: int) -> void:
	if _button_touch.has(index):
		_set_action(_button_touch[index], false)
		_button_touch.erase(index)
	if index == _stick_touch:
		_stick_touch = -1
		_stick_vec = Vector2.ZERO
		_stick_center = _rest_stick_center
		_apply_stick()
	queue_redraw()


func _update_stick(pos: Vector2) -> void:
	_stick_vec = ((pos - _stick_center) / maxf(1.0, _stick_radius)).limit_length(1.0)
	_apply_stick()
	queue_redraw()


func _apply_stick() -> void:
	var v := _stick_vec
	_set_action(&"move_left", v.x < -DEADZONE, -v.x)
	_set_action(&"move_right", v.x > DEADZONE, v.x)
	_set_action(&"move_up", v.y < -DEADZONE, -v.y)
	_set_action(&"move_down", v.y > DEADZONE, v.y)


func _set_action(action: StringName, down: bool, strength: float = 1.0) -> void:
	if down:
		Input.action_press(action, clampf(strength, 0.0, 1.0))
		_pressed[action] = true
	elif _pressed.has(action):
		Input.action_release(action)
		_pressed.erase(action)


func release_all() -> void:
	for a: StringName in _pressed.keys():
		Input.action_release(a)
	_pressed.clear()
	_button_touch.clear()
	_stick_touch = -1
	_stick_vec = Vector2.ZERO
	_stick_center = _rest_stick_center
	_tech_hold_t = 0.0
	_emp_vibrated = false


func _exit_tree() -> void:
	release_all()


func _draw() -> void:
	if not visible:
		return
	var font := ThemeDB.fallback_font
	var cyan := Color("2AF5FF")

	# Left floating virtual thumbstick (crisp HD antialiased double-bezel)
	var active_stick := _stick_touch != -1
	var stick_border := Color(0.16, 0.96, 1.0, 0.90) if active_stick else Color(0.75, 0.84, 0.94, 0.68)
	draw_circle(_stick_center, _stick_radius, Color(0.03, 0.05, 0.09, 0.56))
	draw_arc(_stick_center, _stick_radius, 0.0, TAU, 48, stick_border, 1.6, true)
	draw_arc(_stick_center, _stick_radius - 3.0, 0.0, TAU, 48, Color(stick_border.r, stick_border.g, stick_border.b, 0.28), 0.8, true)
	# Crisp directional ticks inside stick ring
	for dir: Vector2 in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
		draw_line(_stick_center + dir * (_stick_radius - 7.5), _stick_center + dir * (_stick_radius - 3.5), stick_border, 1.2, true)
	var knob_pos := _stick_center + _stick_vec * (_stick_radius - 7.0)
	var knob_r := 9.5
	draw_circle(knob_pos, knob_r, Color(0.07, 0.20, 0.28, 0.88) if active_stick else Color(0.09, 0.15, 0.22, 0.78))
	draw_arc(knob_pos, knob_r, 0.0, TAU, 36, cyan if active_stick else stick_border, 1.4, true)
	draw_circle(knob_pos, 2.5, cyan if active_stick else Color(0.75, 0.84, 0.94, 0.75))

	# Right action buttons + MAP (crisp HD antialiased circles + drop-shadow labels)
	for action: StringName in _buttons:
		var b: Dictionary = _buttons[action]
		var pos: Vector2 = b["pos"]
		var r: float = float(b["r"])
		var accent: Color = b["color"]
		var down := _pressed.has(action)
		var locked := (action == &"dash" and not GameState.has_ability(&"cyber_dash"))
		var fill_a := 0.14 if locked else (0.48 if down else 0.20)
		var ring_col := Color(accent.r, accent.g, accent.b, 0.38 if locked else (1.0 if down else 0.85))

		draw_circle(pos, r, Color(0.03, 0.05, 0.09, 0.62))
		draw_circle(pos, r - 1.0, Color(accent.r, accent.g, accent.b, fill_a))
		draw_arc(pos, r, 0.0, TAU, 40, ring_col, 1.8 if down else 1.3, true)
		draw_arc(pos, r - 2.5, 0.0, TAU, 40, Color(ring_col.r, ring_col.g, ring_col.b, 0.25), 0.7, true)

		# Live EMP hold charge ring around TEC button
		if action == &"tech" and down and _tech_hold_t > 0.04 and GameState.has_ability(&"emp_burst"):
			var pct := clampf(_tech_hold_t / EMP_HOLD_TIME, 0.0, 1.0)
			draw_arc(pos, r + 3.0, -PI * 0.5, -PI * 0.5 + TAU * pct, 36, cyan, 2.2, true)

		# Crisp HD icon centered inside button (replaces text labels)
		var icon: Texture2D = BUTTON_ICONS.get(action, null)
		if icon != null:
			var icon_sz := r * (1.36 if down else 1.28)
			var icon_rect := Rect2(pos - Vector2(icon_sz * 0.5, icon_sz * 0.5), Vector2(icon_sz, icon_sz))
			var icon_a := 0.35 if locked else (1.0 if down else 0.94)
			# Subtle drop shadow for contrast over bright backgrounds
			draw_texture_rect(icon, Rect2(icon_rect.position + Vector2(0.8, 1.0), icon_rect.size), false, Color(0, 0, 0, 0.55 * icon_a))
			draw_texture_rect(icon, icon_rect, false, Color(1, 1, 1, icon_a))
		else:
			var lbl := String(b["label"])
			var lbl_col := Color(1, 1, 1, 0.42 if locked else 0.96)
			draw_string(font, pos + Vector2(-r + 0.6, 3.6), lbl, HORIZONTAL_ALIGNMENT_CENTER, r * 2.0, 7, Color(0, 0, 0, 0.75))
			draw_string(font, pos + Vector2(-r, 3.0), lbl, HORIZONTAL_ALIGNMENT_CENTER, r * 2.0, 7, lbl_col)
