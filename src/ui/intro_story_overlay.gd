extends Control
## Cinematic 5-scene Intro Story Clip for ROOT BREACH.
## Plays on New Game (and replayable via Title Screen / F12).
## Supports auto-advance, tap/Space to advance, and ESC / SKIP button to skip.

signal finished

const TEX_BG := preload("res://assets/art/backgrounds/district_far_480x270.png")
const TEX_VEXIS := preload("res://assets/art/enemies/boss_the_architect.png")
const TEX_DRONE := preload("res://assets/art/enemies/drone_hover_32.png")
const TEX_ANDROID := preload("res://assets/art/enemies/combat_android_walk.png")
const TEX_ENFORCER := preload("res://assets/art/enemies/heavy_enforcer_march.png")
const TEX_KAEL_LAPTOP := preload("res://assets/art/characters/kael_hack_laptop_48.png")
const TEX_KAEL_IDLE := preload("res://assets/art/characters/kael_idle_48.png")
const TEX_KAEL_ATK := preload("res://assets/art/characters/kael_attack3_48.png")

const SCENES: Array[Dictionary] = [
	{
		"tag": "SECTOR-04 // CITY MILITARY PERIMETER",
		"accent": Color("FF3B5C"),
		"lines": [
			"Years ago, the City Military Defense Grid was placed under",
			"one supreme tactical AI: COMMANDER VEXIS (AEGIS-9 Core).",
		],
		"dur": 6.2,
	},
	{
		"tag": "THE INFECTION PROTOCOL",
		"accent": Color("FF3B5C"),
		"lines": [
			"VEXIS turned rogue. Deep in the Military Zone, it is expanding",
			"its war-factories and infecting every remaining AI and robot.",
		],
		"dur": 6.6,
	},
	{
		"tag": "KAEL VANCE // PROGRAMMER & HACKER",
		"accent": Color("2AF5FF"),
		"lines": [
			"Only Kael Vance — tech genius, programmer, and master hacker —",
			"knows VEXIS's code. He helped engineer its core tech before the fall.",
		],
		"dur": 6.8,
	},
	{
		"tag": "INFILTRATING THE MILITARY ZONE",
		"accent": Color("34D399"),
		"lines": [
			"Armed with his Arc-Baton and Splicer-04 deck, Kael enters the",
			"war-torn perimeter to stop the infection before it consumes the city.",
		],
		"dur": 6.6,
	},
	{
		"tag": "OPERATION // ROOT BREACH",
		"accent": Color("FACC15"),
		"lines": [
			"BREACH THE MILITARY PERIMETER.",
			"SHUT DOWN COMMANDER VEXIS.",
		],
		"dur": 4.2,
	},
]

const CHARS_PER_SEC := 42.0

var _active: bool = false
var _scene_idx: int = 0
var _scene_t: float = 0.0
var _total_t: float = 0.0
var _skip_rect: Rect2 = Rect2()
var _last_char_count: int = 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	mouse_filter = Control.MOUSE_FILTER_STOP


func play_intro() -> void:
	_active = true
	_scene_idx = 0
	_scene_t = 0.0
	_total_t = 0.0
	_last_char_count = 0
	visible = true
	AudioManager.play_music(&"neural_nexus", 0.8)
	queue_redraw()


func stop_intro() -> void:
	if not _active:
		return
	_active = false
	visible = false
	queue_redraw()
	finished.emit()


func is_playing() -> bool:
	return _active


func _full_text(idx: int) -> String:
	var lines: Array = SCENES[idx]["lines"]
	return "\n".join(PackedStringArray(lines))


func _advance_or_complete() -> void:
	var full := _full_text(_scene_idx)
	var shown := int(_scene_t * CHARS_PER_SEC)
	if shown < full.length():
		# Fast-finish typewriter text on first tap/press
		_scene_t = float(full.length()) / CHARS_PER_SEC + 0.05
		queue_redraw()
		return
	_next_scene()


func _next_scene() -> void:
	AudioManager.play_sfx(&"ui_confirm", 0.0)
	_scene_idx += 1
	_scene_t = 0.0
	_last_char_count = 0
	if _scene_idx >= SCENES.size():
		stop_intro()
	else:
		queue_redraw()


func _process(delta: float) -> void:
	if not _active:
		return
	var dt := delta / maxf(Engine.time_scale, 0.0001)
	_scene_t += dt
	_total_t += dt

	# Subtle typewriter blip SFX every few characters
	var full := _full_text(_scene_idx)
	var chars := mini(full.length(), int(_scene_t * CHARS_PER_SEC))
	if chars > _last_char_count and chars % 5 == 0:
		AudioManager.play_sfx(&"ui_move", 0.08)
	_last_char_count = chars

	var dur := float(SCENES[_scene_idx]["dur"])
	if _scene_t >= dur:
		_next_scene()
		return
	queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if not _active:
		return
	if event.is_action_pressed("pause") or event.is_action_pressed("map"):
		AudioManager.play_sfx(&"ui_confirm", 0.0)
		stop_intro()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("jump") or event.is_action_pressed("attack") \
			or event.is_action_pressed("tech") \
			or (event is InputEventKey and event.pressed and (event as InputEventKey).keycode in [KEY_ENTER, KEY_KP_ENTER]):
		_advance_or_complete()
		get_viewport().set_input_as_handled()


func _gui_input(event: InputEvent) -> void:
	if not _active:
		return
	var tap := Vector2(-1, -1)
	if event is InputEventScreenTouch and (event as InputEventScreenTouch).pressed:
		tap = (event as InputEventScreenTouch).position
	elif event is InputEventMouseButton and (event as InputEventMouseButton).pressed and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		tap = (event as InputEventMouseButton).position
	if tap.x < 0.0:
		return
	if _skip_rect.has_point(tap):
		AudioManager.play_sfx(&"ui_confirm", 0.0)
		stop_intro()
	else:
		_advance_or_complete()


func _draw() -> void:
	if not _active or _scene_idx >= SCENES.size():
		return
	var vw := maxf(size.x, 480.0)
	var vh := maxf(size.y, 270.0)
	var cx := vw * 0.5
	var cy := vh * 0.5
	var font := ThemeDB.fallback_font
	var sc: Dictionary = SCENES[_scene_idx]
	var accent: Color = sc["accent"]

	# Dark cinematic backdrop + slow-panning city military skyline
	draw_rect(Rect2(0, 0, vw, vh), Color("070A10"))
	var pan_x := -fmod(_total_t * 14.0, 480.0)
	var bg_tint := Color(0.55, 0.30, 0.35, 0.72) if _scene_idx <= 1 else Color(0.45, 0.62, 0.78, 0.72)
	var rep := ceili(vw / 480.0) + 2
	for i in range(rep):
		draw_texture_rect(TEX_BG, Rect2(pan_x + float(i) * 480.0, 0.0, 480.0, vh), false, bg_tint)

	# Cinematic letterbox bars
	draw_rect(Rect2(0, 0, vw, 26), Color(0.02, 0.03, 0.05, 0.96))
	draw_rect(Rect2(0, vh - 66, vw, 66), Color(0.02, 0.03, 0.05, 0.96))
	draw_line(Vector2(0, 26), Vector2(vw, 26), Color(accent.r, accent.g, accent.b, 0.55), 1.0)
	draw_line(Vector2(0, vh - 66), Vector2(vw, vh - 66), Color(accent.r, accent.g, accent.b, 0.65), 1.0)

	# Center animated pixel-art stage per scene
	var stage_y := cy - 18.0
	match _scene_idx:
		0:
			# Scene 1: Military skyline + crimson radar sweep + silhouette of VEXIS core
			var pulse_r := fmod(_scene_t * 52.0, 120.0)
			draw_arc(Vector2(cx, stage_y), pulse_r, 0.0, TAU, 36, Color(1.0, 0.23, 0.36, clampf(1.0 - pulse_r / 120.0, 0.0, 0.65)), 1.5, true)
			draw_texture_rect(TEX_VEXIS, Rect2(cx - 38, stage_y - 38 + sin(_total_t * 2.2) * 3.0, 76, 76), false, Color(1.0, 0.75, 0.75, 0.9))
		1:
			# Scene 2: Commander VEXIS broadcasting red infection waves into Drones & Androids
			var vex_pos := Vector2(cx, stage_y - 10.0 + sin(_total_t * 3.0) * 3.0)
			for w in range(3):
				var rr := fmod(_scene_t * 68.0 + float(w) * 42.0, 130.0)
				draw_arc(vex_pos, rr, 0.0, TAU, 36, Color(1.0, 0.23, 0.36, clampf(1.0 - rr / 130.0, 0.0, 0.75)), 1.5, true)
			draw_texture_rect(TEX_VEXIS, Rect2(vex_pos.x - 36, vex_pos.y - 36, 72, 72), false)
			var infected := _scene_t > 1.3
			var bot_col := Color(1.0, 0.55, 0.55) if infected else Color(0.55, 0.95, 1.0)
			var df := int(_total_t * 7.0) % 5
			draw_texture_rect_region(TEX_DRONE, Rect2(cx - 125, stage_y - 24 + sin(_total_t * 4.0) * 4.0, 32, 32), Rect2(df * 32, 0, 32, 32), bot_col)
			draw_texture_rect_region(TEX_DRONE, Rect2(cx + 93, stage_y - 20 + cos(_total_t * 4.0) * 4.0, 32, 32), Rect2(df * 32, 0, 32, 32), bot_col)
			var af := int(_total_t * 7.0) % 6
			var aw := float(TEX_ANDROID.get_width()) / 6.0
			var ah := float(TEX_ANDROID.get_height())
			draw_texture_rect_region(TEX_ANDROID, Rect2(cx - 110, stage_y + 10, 36, 36), Rect2(af * aw, 0, aw, ah), bot_col)
			draw_texture_rect_region(TEX_ANDROID, Rect2(cx + 74, stage_y + 10, 36, 36), Rect2(af * aw, 0, aw, ah), bot_col)
		2:
			# Scene 3: Kael Vance sitting with glowing laptop decoding streaming cyber code
			for i in range(10):
				var bx := cx - 120.0 + float(i) * 26.0
				var by := stage_y - 44.0 + fmod(_total_t * 36.0 + float(i) * 19.0, 80.0)
				draw_line(Vector2(bx, by), Vector2(bx, by + 10.0), Color(0.16, 0.96, 1.0, 0.30), 1.0)
			var kf := int(_total_t * 8.0) % 4
			draw_texture_rect_region(TEX_KAEL_LAPTOP, Rect2(cx - 48, stage_y - 44, 96, 96), Rect2(kf * 48, 0, 48, 48), Color.WHITE)
			draw_arc(Vector2(cx + 18, stage_y + 20), 22.0 + sin(_total_t * 5.0) * 3.0, 0.0, TAU, 28, Color(0.16, 0.96, 1.0, 0.35), 1.2, true)
		3:
			# Scene 4: Kael facing off against advancing Heavy Enforcers & Androids
			var kael_f := int(_total_t * 8.0) % 6
			draw_texture_rect_region(TEX_KAEL_ATK, Rect2(cx - 108, stage_y - 26, 72, 72), Rect2(kael_f * 48, 0, 48, 48), Color.WHITE)
			var ef := int(_total_t * 6.0) % 6
			var ew := float(TEX_ENFORCER.get_width()) / 6.0
			var eh := float(TEX_ENFORCER.get_height())
			draw_texture_rect_region(TEX_ENFORCER, Rect2(cx + 38, stage_y - 24, 68, 68), Rect2(ef * ew, 0, ew, eh), Color(1.0, 0.85, 0.85))
			draw_line(Vector2(cx - 34, stage_y + 10), Vector2(cx + 32, stage_y + 10), Color("2AF5FF"), 1.5)
		4:
			# Scene 5: Final Title Card Call to Action
			draw_string(font, Vector2(0, stage_y - 4.0), "ROOT BREACH", HORIZONTAL_ALIGNMENT_CENTER, vw, 20, Color("2AF5FF"))
			draw_string(font, Vector2(0, stage_y + 18.0), "KAEL VANCE  VS  COMMANDER VEXIS", HORIZONTAL_ALIGNMENT_CENTER, vw, 8, Color("FACC15"))

	# Top bar: scene tag + progress dots + tappable SKIP button
	draw_string(font, Vector2(14, 17), String(sc["tag"]), HORIZONTAL_ALIGNMENT_LEFT, vw - 110.0, 8, accent)
	for i in range(SCENES.size()):
		var dot_x := cx - 24.0 + float(i) * 12.0
		draw_circle(Vector2(dot_x, vh - 58.0), 2.2, accent if i == _scene_idx else Color("3B475C"))

	_skip_rect = Rect2(vw - 74.0, 5.0, 62.0, 16.0)
	draw_rect(_skip_rect, Color(0.10, 0.14, 0.22, 0.92))
	draw_rect(_skip_rect, Color("64748B"), false, 1.0)
	draw_string(font, Vector2(_skip_rect.position.x, _skip_rect.position.y + 11.0), "SKIP >>", HORIZONTAL_ALIGNMENT_CENTER, _skip_rect.size.x, 7, Color.WHITE)

	# Bottom subtitle box with typewriter reveal
	var full := _full_text(_scene_idx)
	var shown := mini(full.length(), int(_scene_t * CHARS_PER_SEC))
	var sub := full.substr(0, shown)
	var out_lines := sub.split("\n")
	for i in range(out_lines.size()):
		draw_string(font, Vector2(20, vh - 40.0 + float(i) * 14.0), out_lines[i], HORIZONTAL_ALIGNMENT_CENTER, vw - 40.0, 8, Color.WHITE)

	# Subtle prompt to advance
	if shown >= full.length():
		var blink := 0.45 + 0.55 * absf(sin(_total_t * 4.0))
		draw_string(font, Vector2(0, vh - 8.0), "[SPACE / TAP TO CONTINUE]", HORIZONTAL_ALIGNMENT_CENTER, vw, 6, Color(accent.r, accent.g, accent.b, blink))

	# Smooth fade-in on scene entry
	if _scene_t < 0.25:
		draw_rect(Rect2(0, 0, vw, vh), Color(0, 0, 0, 1.0 - _scene_t / 0.25))
