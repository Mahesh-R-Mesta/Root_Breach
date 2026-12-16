extends Control
## Placeholder HUD, drawn in code: HP segments, capacitor bar, ability chip,
## hack progress, toast line. Event-driven: no polling of gameplay nodes.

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


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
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
	if _toast_t > 0.0:
		_toast_t -= delta
		queue_redraw()


func _draw() -> void:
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
