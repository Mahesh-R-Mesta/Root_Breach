extends Control
## Gameplay HUD: HP segments, capacitor bar, EMP indicator, hack progress,
## boss HP bar, toast line, and interactive top-right MAP & PAUSE buttons.

signal pause_requested
signal map_requested

const TEAL := Color("34D399")
const CYAN := Color("2AF5FF")
const DARK := Color("090C12")
const STEEL := Color("3B475C")
const AMBER := Color("FFB347")

var _hp: int = GameState.MAX_HP
var _charge: float = GameState.charge
var _max_charge: float = GameState.max_charge
var _hack: float = -1.0
var _boss_name: String = ""
var _boss_hp: int = 0
var _boss_max: int = 0
var _toast: String = ""
var _toast_t: float = 0.0
var _map_btn_rect: Rect2 = Rect2()
var _pause_btn_rect: Rect2 = Rect2()
var _buttons_enabled: bool = false
var _last_paused: bool = false


func set_buttons_enabled(enabled: bool) -> void:
	if _buttons_enabled != enabled:
		_buttons_enabled = enabled
		queue_redraw()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(_update_button_rects)
	_update_button_rects()
	EventBus.player_hp_changed.connect(func(c: int, _m: int) -> void:
		_hp = c
		queue_redraw())
	EventBus.charge_changed.connect(func(c: float, m: float) -> void:
		_charge = c
		_max_charge = m
		queue_redraw())
	EventBus.hack_progress.connect(func(p: float) -> void:
		_hack = p
		queue_redraw())
	EventBus.boss_hp_changed.connect(func(bname: String, c: int, m: int) -> void:
		_boss_name = bname
		_boss_hp = c
		_boss_max = m
		queue_redraw())
	EventBus.toast.connect(func(t: String) -> void:
		_toast = t
		_toast_t = 2.2
		queue_redraw())
	EventBus.ability_unlocked.connect(func(_a: StringName) -> void: queue_redraw())


func _process(delta: float) -> void:
	var is_p := get_tree().paused
	if is_p != _last_paused:
		_last_paused = is_p
		_update_button_rects()
		queue_redraw()
	if _toast_t > 0.0:
		_toast_t -= delta
		queue_redraw()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_RESUMED or what == NOTIFICATION_APPLICATION_FOCUS_IN:
		call_deferred("_update_button_rects")
		call_deferred("queue_redraw")


func _update_button_rects() -> void:
	var vw := maxf(size.x, 480.0)
	var right_pad := 10.0
	var top_pad := 8.0
	var screen := DisplayServer.screen_get_size()
	if screen.x > 0 and screen.y > 0:
		var safe := DisplayServer.get_display_safe_area()
		if safe.size.x > 0 and safe.size.y > 0:
			var sx := vw / float(screen.x)
			var sy := maxf(size.y, 270.0) / float(screen.y)
			right_pad += clampf(float(screen.x - safe.end.x) * sx, 0.0, 44.0)
			top_pad += clampf(float(safe.position.y) * sy, 0.0, 20.0)
	_pause_btn_rect = Rect2(vw - right_pad - 24.0, top_pad, 24.0, 20.0)
	_map_btn_rect = Rect2(_pause_btn_rect.position.x - 36.0, top_pad, 32.0, 20.0)


func _input(event: InputEvent) -> void:
	if not _buttons_enabled or get_tree().paused:
		return
	var tap_pos := Vector2(-1, -1)
	if event is InputEventScreenTouch and (event as InputEventScreenTouch).pressed:
		tap_pos = (event as InputEventScreenTouch).position
	elif event is InputEventMouseButton and (event as InputEventMouseButton).pressed and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		tap_pos = (event as InputEventMouseButton).position
	if tap_pos.x < 0.0:
		return
	if _pause_btn_rect.grow(5.0).has_point(tap_pos):
		get_viewport().set_input_as_handled()
		pause_requested.emit()
	elif _map_btn_rect.grow(5.0).has_point(tap_pos):
		get_viewport().set_input_as_handled()
		map_requested.emit()


func _draw() -> void:
	_update_button_rects()
	var font := ThemeDB.fallback_font
	for i in range(GameState.MAX_HP):
		var r := Rect2(8 + i * 12, 8, 10, 6)
		draw_rect(r.grow(1), DARK)
		draw_rect(r, TEAL if i < _hp else STEEL.darkened(0.5))
	# capacitor bar
	var bar := Rect2(8, 18, 72, 5)
	draw_rect(bar.grow(1), DARK)
	draw_rect(Rect2(bar.position, Vector2(bar.size.x * (_charge / maxf(_max_charge, 1.0)), bar.size.y)), CYAN)
	if GameState.has_ability(&"emp_burst"):
		var x := bar.position.x + bar.size.x * (40.0 / maxf(_max_charge, 1.0))
		draw_line(Vector2(x, bar.position.y - 1), Vector2(x, bar.end.y + 1), AMBER, 1.0)
		draw_string(font, Vector2(84, 24), "EMP", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, CYAN if _charge >= 40.0 else STEEL)
	if _hack >= 0.0:
		var t := "BREACH %d%%" % int(clampf(_hack, 0.0, 1.0) * 100.0)
		draw_string(font, Vector2(0, 38), t, HORIZONTAL_ALIGNMENT_CENTER, size.x, 8, CYAN)
	if _toast_t > 0.0:
		var a := clampf(_toast_t / 0.4, 0.0, 1.0)
		draw_string(font, Vector2(0, 60), _toast, HORIZONTAL_ALIGNMENT_CENTER, size.x, 8, Color(1, 1, 1, a))
	if _boss_max > 0 and _boss_hp > 0:
		var bw := 220.0
		var bx := (size.x - bw) * 0.5
		var by := size.y - 22.0
		draw_string(font, Vector2(0, by - 4.0), _boss_name, HORIZONTAL_ALIGNMENT_CENTER, size.x, 7, Color("FF3B5C"))
		draw_rect(Rect2(bx - 1, by - 1, bw + 2, 8), DARK)
		draw_rect(Rect2(bx, by, bw, 6), STEEL.darkened(0.5))
		draw_rect(Rect2(bx, by, bw * (float(_boss_hp) / float(_boss_max)), 6), Color("FF3B5C"))
	if _buttons_enabled and not get_tree().paused:
		# Top-right MAP button
		draw_rect(_map_btn_rect, Color(0.04, 0.07, 0.12, 0.78))
		draw_rect(_map_btn_rect, Color(0.16, 0.96, 1.0, 0.75), false, 1.0)
		draw_string(font, Vector2(_map_btn_rect.position.x, _map_btn_rect.position.y + 13.0), "MAP", HORIZONTAL_ALIGNMENT_CENTER, _map_btn_rect.size.x, 7, CYAN)
		# Top-right PAUSE (II) button
		draw_rect(_pause_btn_rect, Color(0.04, 0.07, 0.12, 0.78))
		draw_rect(_pause_btn_rect, Color(0.98, 0.80, 0.08, 0.80), false, 1.0)
		var px := _pause_btn_rect.position.x + 8.0
		var py := _pause_btn_rect.position.y + 5.0
		draw_rect(Rect2(px, py, 3.0, 10.0), Color("FACC15"))
		draw_rect(Rect2(px + 5.0, py, 3.0, 10.0), Color("FACC15"))
