extends Control
## Main Menu / Title Screen & Credits Overlay for ROOT BREACH v1.0.0.
## Supports keyboard, gamepad, and direct mouse/touch taps (Windows & Android).

signal start_new_requested
signal continue_requested
signal story_requested
signal settings_requested
signal dev_level_requested(scene_path: String, unlock_all: bool)

const DEV_REGIONS: Array[Dictionary] = [
	{
		"name": "1. FORGOTTEN DIST.",
		"rooms": [
			{"label": "Shelter Hub (Start)", "path": "res://src/world/regions/forgotten_district/shelter_hub.tscn"},
			{"label": "District 01", "path": "res://src/world/regions/forgotten_district/district_01.tscn"},
			{"label": "District 02", "path": "res://src/world/regions/forgotten_district/district_02.tscn"},
			{"label": "District 03", "path": "res://src/world/regions/forgotten_district/district_03.tscn"},
		],
	},
	{
		"name": "2. INDUSTRIAL CORE",
		"rooms": [
			{"label": "Industrial 01", "path": "res://src/world/regions/industrial_core/industrial_01.tscn"},
			{"label": "Industrial 02", "path": "res://src/world/regions/industrial_core/industrial_02.tscn"},
			{"label": "Industrial 03", "path": "res://src/world/regions/industrial_core/industrial_03.tscn"},
			{"label": "[BOSS] Factory Overseer", "path": "res://src/world/regions/industrial_core/industrial_boss.tscn", "boss": true},
		],
	},
	{
		"name": "3. RESEARCH LAB",
		"rooms": [
			{"label": "Research 01", "path": "res://src/world/regions/research_facility/research_01.tscn"},
			{"label": "Research 02", "path": "res://src/world/regions/research_facility/research_02.tscn"},
			{"label": "Research 03", "path": "res://src/world/regions/research_facility/research_03.tscn"},
			{"label": "[BOSS] The Hunter", "path": "res://src/world/regions/research_facility/research_boss.tscn", "boss": true},
		],
	},
	{
		"name": "4. SUBMERGED NET",
		"rooms": [
			{"label": "Submerged 01", "path": "res://src/world/regions/submerged_network/submerged_01.tscn"},
			{"label": "Submerged 02", "path": "res://src/world/regions/submerged_network/submerged_02.tscn"},
			{"label": "Submerged 03", "path": "res://src/world/regions/submerged_network/submerged_03.tscn"},
			{"label": "[BOSS] Abyssal Core", "path": "res://src/world/regions/submerged_network/submerged_boss.tscn", "boss": true},
		],
	},
	{
		"name": "5. WARZONE",
		"rooms": [
			{"label": "Warzone 01", "path": "res://src/world/regions/autonomous_warzone/warzone_01.tscn"},
			{"label": "Warzone 02", "path": "res://src/world/regions/autonomous_warzone/warzone_02.tscn"},
			{"label": "Warzone 03", "path": "res://src/world/regions/autonomous_warzone/warzone_03.tscn"},
			{"label": "[BOSS] War Machine", "path": "res://src/world/regions/autonomous_warzone/warzone_boss.tscn", "boss": true},
		],
	},
	{
		"name": "6. NEURAL NEXUS",
		"rooms": [
			{"label": "Nexus 01", "path": "res://src/world/regions/neural_nexus/nexus_01.tscn"},
			{"label": "Nexus 02", "path": "res://src/world/regions/neural_nexus/nexus_02.tscn"},
			{"label": "[FINAL] The Architect", "path": "res://src/world/regions/neural_nexus/nexus_boss.tscn", "boss": true},
		],
	},
	{
		"name": "7. SANDBOX / TEST",
		"rooms": [
			{"label": "Combat Sandbox Gym", "path": "res://src/world/sandbox_gym.tscn"},
		],
	},
]

var _active: bool = false
var _showing_credits: bool = false
var _showing_dev_levels: bool = false
var _dev_standalone: bool = false
var _dev_region_idx: int = 0
var _dev_room_idx: int = 0
var _dev_unlock_all: bool = true
var _dev_region_rects: Array[Rect2] = []
var _dev_room_rects: Array[Rect2] = []
var _dev_unlock_rect: Rect2 = Rect2()
var _dev_back_rect: Rect2 = Rect2()
var _items: Array[Dictionary] = []
var _selected: int = 0
var _button_rects: Array[Rect2] = []


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	mouse_filter = Control.MOUSE_FILTER_STOP


func open_title() -> void:
	_active = true
	_showing_credits = false
	_showing_dev_levels = false
	_dev_standalone = false
	visible = true
	_rebuild_items()
	_selected = 0
	queue_redraw()


func open_dev_level_select() -> void:
	if not OS.is_debug_build():
		return
	_dev_standalone = not _active
	_active = true
	_showing_credits = false
	_showing_dev_levels = true
	visible = true
	queue_redraw()


func close_title() -> void:
	_active = false
	_showing_credits = false
	_showing_dev_levels = false
	_dev_standalone = false
	visible = false
	queue_redraw()


func is_open() -> bool:
	return _active


func _rebuild_items() -> void:
	_items.clear()
	if SaveManager.has_save(1):
		_items.append({"id": &"continue", "label": "CONTINUE"})
	_items.append({"id": &"new_game", "label": "NEW GAME"})
	if OS.is_debug_build():
		_items.append({"id": &"dev_levels", "label": "DEV: LEVEL SELECT", "dev": true})
	_items.append({"id": &"story", "label": "INTRO STORY"})
	_items.append({"id": &"settings", "label": "SETTINGS"})
	_items.append({"id": &"credits", "label": "CREDITS"})
	if not OS.has_feature("android") and not OS.has_feature("ios") and not OS.has_feature("web"):
		_items.append({"id": &"quit", "label": "QUIT"})


func _unhandled_input(event: InputEvent) -> void:
	if not _active:
		return
	if _showing_credits:
		if event.is_action_pressed("jump") or event.is_action_pressed("attack") \
				or event.is_action_pressed("pause") or event.is_action_pressed("map"):
			_showing_credits = false
			AudioManager.play_sfx(&"ui_confirm", 0.0)
			queue_redraw()
			get_viewport().set_input_as_handled()
		return

	if _showing_dev_levels:
		if not OS.is_debug_build():
			_showing_dev_levels = false
			return
		var rooms: Array = DEV_REGIONS[_dev_region_idx]["rooms"]
		if event.is_action_pressed("pause") or event.is_action_pressed("map"):
			_close_dev_levels()
			get_viewport().set_input_as_handled()
		elif event.is_action_pressed("move_left"):
			_dev_region_idx = (_dev_region_idx - 1 + DEV_REGIONS.size()) % DEV_REGIONS.size()
			_dev_room_idx = 0
			AudioManager.play_sfx(&"ui_move", 0.0)
			queue_redraw()
			get_viewport().set_input_as_handled()
		elif event.is_action_pressed("move_right"):
			_dev_region_idx = (_dev_region_idx + 1) % DEV_REGIONS.size()
			_dev_room_idx = 0
			AudioManager.play_sfx(&"ui_move", 0.0)
			queue_redraw()
			get_viewport().set_input_as_handled()
		elif event.is_action_pressed("move_up"):
			_dev_room_idx = (_dev_room_idx - 1 + rooms.size()) % rooms.size()
			AudioManager.play_sfx(&"ui_move", 0.0)
			queue_redraw()
			get_viewport().set_input_as_handled()
		elif event.is_action_pressed("move_down"):
			_dev_room_idx = (_dev_room_idx + 1) % rooms.size()
			AudioManager.play_sfx(&"ui_move", 0.0)
			queue_redraw()
			get_viewport().set_input_as_handled()
		elif event.is_action_pressed("hack") or event.is_action_pressed("tech"):
			_dev_unlock_all = not _dev_unlock_all
			AudioManager.play_sfx(&"ui_move", 0.0)
			queue_redraw()
			get_viewport().set_input_as_handled()
		elif event.is_action_pressed("jump") or event.is_action_pressed("attack"):
			_launch_dev_room(_dev_region_idx, _dev_room_idx)
			get_viewport().set_input_as_handled()
		return

	if event.is_action_pressed("move_up"):
		_selected = (_selected - 1 + _items.size()) % _items.size()
		AudioManager.play_sfx(&"ui_move", 0.0)
		queue_redraw()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("move_down"):
		_selected = (_selected + 1) % _items.size()
		AudioManager.play_sfx(&"ui_move", 0.0)
		queue_redraw()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("jump") or event.is_action_pressed("attack") or event.is_action_pressed("tech"):
		_activate(_items[_selected]["id"])
		get_viewport().set_input_as_handled()


func _gui_input(event: InputEvent) -> void:
	if not _active:
		return
	var tap_pos := Vector2(-1, -1)
	if event is InputEventMouseButton and (event as InputEventMouseButton).pressed and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		tap_pos = (event as InputEventMouseButton).position
	elif event is InputEventScreenTouch and (event as InputEventScreenTouch).pressed:
		tap_pos = (event as InputEventScreenTouch).position
	if tap_pos.x < 0.0:
		return
	if _showing_credits:
		_showing_credits = false
		AudioManager.play_sfx(&"ui_confirm", 0.0)
		queue_redraw()
		return
	if _showing_dev_levels:
		if _dev_back_rect.has_point(tap_pos):
			_close_dev_levels()
			return
		if _dev_unlock_rect.has_point(tap_pos):
			_dev_unlock_all = not _dev_unlock_all
			AudioManager.play_sfx(&"ui_move", 0.0)
			queue_redraw()
			return
		for r_i in range(_dev_region_rects.size()):
			if _dev_region_rects[r_i].has_point(tap_pos):
				_dev_region_idx = r_i
				_dev_room_idx = 0
				AudioManager.play_sfx(&"ui_move", 0.0)
				queue_redraw()
				return
		for rm_i in range(_dev_room_rects.size()):
			if _dev_room_rects[rm_i].has_point(tap_pos):
				_dev_room_idx = rm_i
				_launch_dev_room(_dev_region_idx, rm_i)
				return
		return
	for i in range(_button_rects.size()):
		if _button_rects[i].has_point(tap_pos):
			_selected = i
			_activate(_items[i]["id"])
			return


func _activate(id: StringName) -> void:
	AudioManager.play_sfx(&"ui_confirm", 0.0)
	match id:
		&"continue":
			close_title()
			continue_requested.emit()
		&"new_game":
			close_title()
			start_new_requested.emit()
		&"dev_levels":
			if OS.is_debug_build():
				_showing_dev_levels = true
				queue_redraw()
		&"story":
			close_title()
			story_requested.emit()
		&"settings":
			settings_requested.emit()
		&"credits":
			_showing_credits = true
			queue_redraw()
		&"quit":
			get_tree().quit()


func _close_dev_levels() -> void:
	AudioManager.play_sfx(&"ui_confirm", 0.0)
	if _dev_standalone:
		close_title()
		get_tree().paused = false
	else:
		_showing_dev_levels = false
		queue_redraw()


func _launch_dev_room(reg_idx: int, rm_idx: int) -> void:
	if not OS.is_debug_build():
		return
	var rooms: Array = DEV_REGIONS[reg_idx]["rooms"]
	if rm_idx < 0 or rm_idx >= rooms.size():
		return
	var path: String = String(rooms[rm_idx]["path"])
	AudioManager.play_sfx(&"ui_confirm", 0.0)
	close_title()
	dev_level_requested.emit(path, _dev_unlock_all)


func _draw() -> void:
	if not _active:
		return
	var font := ThemeDB.fallback_font
	var cyan := Color("2AF5FF")
	var emerald := Color("34D399")
	var gold := Color("FACC15")
	var muted := Color("94A3B8")
	var border := Color("3B475C")

	var vw := maxf(size.x, 480.0)
	var vh := maxf(size.y, 270.0)
	var ox := (vw - 480.0) * 0.5
	var oy := (vh - 270.0) * 0.5

	draw_rect(Rect2(0, 0, vw, vh), Color(0.025, 0.035, 0.055, 0.78))

	if _showing_credits:
		draw_set_transform(Vector2(ox, oy), 0.0, Vector2.ONE)
		draw_rect(Rect2(54, 28, 372, 214), Color(0.05, 0.07, 0.11, 0.95))
		draw_rect(Rect2(54, 28, 372, 214), cyan, false, 1.0)
		draw_string(font, Vector2(54, 52), "ROOT BREACH // CREDITS & CONTROLS", HORIZONTAL_ALIGNMENT_CENTER, 372, 10, cyan)
		draw_string(font, Vector2(72, 76), "CREATED BY: SOLO INDIE STUDIO + AI COLLABORATION", HORIZONTAL_ALIGNMENT_LEFT, 336, 7, Color.WHITE)
		draw_string(font, Vector2(72, 92), "ENGINE: GODOT 4.7.2-STABLE (GDSCRIPT / GL_COMPATIBILITY)", HORIZONTAL_ALIGNMENT_LEFT, 336, 7, emerald)
		draw_string(font, Vector2(72, 108), "PIXEL ART: PIXELLAB SPRITE SUITE  |  AUDIO: PROCEDURAL SYNTH", HORIZONTAL_ALIGNMENT_LEFT, 336, 7, muted)
		draw_line(Vector2(72, 120), Vector2(408, 120), border, 1.0)
		draw_string(font, Vector2(72, 138), "CONTROLS (KEYBOARD / GAMEPAD / ANDROID TOUCH)", HORIZONTAL_ALIGNMENT_LEFT, 336, 7, gold)
		draw_string(font, Vector2(72, 154), "MOVE: A/D or Arrows   JUMP: Space/Z   MELEE: J/X   PULSE: U", HORIZONTAL_ALIGNMENT_LEFT, 336, 6, Color.WHITE)
		draw_string(font, Vector2(72, 168), "DASH: Shift/K   HACK (TAP) / EMP (HOLD): E/L   MAP/SETTINGS: Tab/Esc", HORIZONTAL_ALIGNMENT_LEFT, 336, 6, Color.WHITE)
		draw_string(font, Vector2(72, 194), "6 REGIONS  |  23 INTERCONNECTED ROOMS  |  5 BOSSES  |  2 ENDINGS", HORIZONTAL_ALIGNMENT_LEFT, 336, 7, cyan)
		draw_string(font, Vector2(54, 228), "[PRESS SPACE / ESC / TAP TO RETURN]", HORIZONTAL_ALIGNMENT_CENTER, 372, 7, muted)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		return

	if _showing_dev_levels and OS.is_debug_build():
		_draw_dev_level_select(font, ox, oy, cyan, gold, emerald, muted, border)
		return

	# Title banner (centered dynamically for any aspect ratio)
	draw_string(font, Vector2(0, oy + 46.0), "ROOT BREACH", HORIZONTAL_ALIGNMENT_CENTER, vw, 22, cyan)
	draw_string(font, Vector2(0, oy + 64.0), "COMMANDER VEXIS // FAILOVER PROTOCOL", HORIZONTAL_ALIGNMENT_CENTER, vw, 7, gold)
	draw_line(Vector2(vw * 0.5 - 110.0, oy + 72.0), Vector2(vw * 0.5 + 110.0, oy + 72.0), border, 1.0)

	# Menu buttons
	_button_rects.clear()
	var step_y := 21.0 if _items.size() >= 7 else 23.0
	var btn_h := 18.0 if _items.size() >= 7 else 19.0
	var start_y := oy + 80.0
	for i in range(_items.size()):
		var item: Dictionary = _items[i]
		var rect := Rect2(vw * 0.5 - 84.0, start_y + float(i) * step_y, 168.0, btn_h)
		_button_rects.append(rect)
		var sel := (i == _selected)
		var is_dev := bool(item.get("dev", false))
		var accent := gold if is_dev else cyan
		draw_rect(rect, Color(0.18, 0.14, 0.05, 0.92) if (sel and is_dev) else (Color(0.06, 0.22, 0.30, 0.92) if sel else Color(0.06, 0.08, 0.13, 0.88)))
		draw_rect(rect, accent if sel else (Color(0.55, 0.44, 0.12, 0.85) if is_dev else border), false, 1.0)
		var prefix := "> " if sel else "  "
		draw_string(font, Vector2(rect.position.x, rect.position.y + 12.5), prefix + String(item["label"]), HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, 8, Color.WHITE if sel else (gold if is_dev else muted))

	# Footer
	var ver_str := "v1.0.0 [DEV]" if OS.is_debug_build() else "v1.0.0"
	draw_string(font, Vector2(14, vh - 12.0), ver_str, HORIZONTAL_ALIGNMENT_LEFT, 120, 6, gold if OS.is_debug_build() else muted)
	draw_string(font, Vector2(0, vh - 12.0), "[UP/DN] SELECT   [SPACE/J/TAP] CONFIRM", HORIZONTAL_ALIGNMENT_CENTER, vw, 6, muted)


func _draw_dev_level_select(font: Font, ox: float, oy: float, cyan: Color, gold: Color, emerald: Color, muted: Color, border: Color) -> void:
	_dev_region_rects.clear()
	_dev_room_rects.clear()
	var panel := Rect2(ox + 26.0, oy + 16.0, 428.0, 238.0)
	draw_rect(panel, Color(0.04, 0.06, 0.10, 0.96))
	draw_rect(panel, gold, false, 1.0)

	# Header
	draw_string(font, Vector2(panel.position.x + 12.0, panel.position.y + 16.0), "DEV LEVEL SELECT  [DEBUG BUILD ONLY]", HORIZONTAL_ALIGNMENT_LEFT, 310, 9, gold)
	_dev_back_rect = Rect2(panel.position.x + panel.size.x - 66.0, panel.position.y + 5.0, 56.0, 16.0)
	draw_rect(_dev_back_rect, Color(0.14, 0.10, 0.12, 0.92))
	draw_rect(_dev_back_rect, border, false, 1.0)
	draw_string(font, Vector2(_dev_back_rect.position.x, _dev_back_rect.position.y + 11.5), "BACK", HORIZONTAL_ALIGNMENT_CENTER, _dev_back_rect.size.x, 7, Color.WHITE)
	draw_line(Vector2(panel.position.x + 8.0, panel.position.y + 24.0), Vector2(panel.position.x + panel.size.x - 8.0, panel.position.y + 24.0), border, 1.0)

	# Left column: Regions
	var reg_x := panel.position.x + 12.0
	var reg_y := panel.position.y + 32.0
	for i in range(DEV_REGIONS.size()):
		var r_rect := Rect2(reg_x, reg_y + float(i) * 23.0, 152.0, 20.0)
		_dev_region_rects.append(r_rect)
		var r_sel := (i == _dev_region_idx)
		draw_rect(r_rect, Color(0.16, 0.14, 0.05, 0.95) if r_sel else Color(0.07, 0.09, 0.14, 0.9))
		draw_rect(r_rect, gold if r_sel else border, false, 1.0)
		draw_string(font, Vector2(r_rect.position.x + 6.0, r_rect.position.y + 13.5), String(DEV_REGIONS[i]["name"]), HORIZONTAL_ALIGNMENT_LEFT, r_rect.size.x - 10.0, 7, Color.WHITE if r_sel else muted)

	# Vertical divider
	draw_line(Vector2(reg_x + 162.0, panel.position.y + 28.0), Vector2(reg_x + 162.0, panel.position.y + 196.0), border, 1.0)

	# Right column: Rooms in selected region
	var rm_x := reg_x + 172.0
	var rm_y := panel.position.y + 32.0
	var rooms: Array = DEV_REGIONS[_dev_region_idx]["rooms"]
	for j in range(rooms.size()):
		var rm: Dictionary = rooms[j]
		var rm_rect := Rect2(rm_x, rm_y + float(j) * 34.0, 232.0, 28.0)
		_dev_room_rects.append(rm_rect)
		var sel := (j == _dev_room_idx)
		var is_boss := bool(rm.get("boss", false))
		var accent := Color("FF3B5C") if is_boss else cyan
		draw_rect(rm_rect, Color(0.08, 0.22, 0.28, 0.95) if (sel and not is_boss) else (Color(0.24, 0.08, 0.12, 0.95) if (sel and is_boss) else Color(0.07, 0.09, 0.14, 0.9)))
		draw_rect(rm_rect, accent if sel else border, false, 1.0)
		var pfx := "> " if sel else "  "
		draw_string(font, Vector2(rm_rect.position.x + 8.0, rm_rect.position.y + 13.0), pfx + String(rm["label"]), HORIZONTAL_ALIGNMENT_LEFT, rm_rect.size.x - 16.0, 8, Color.WHITE if sel else (Color("FDA4AF") if is_boss else muted))
		var short_path := String(rm["path"]).get_file()
		draw_string(font, Vector2(rm_rect.position.x + 16.0, rm_rect.position.y + 23.0), short_path, HORIZONTAL_ALIGNMENT_LEFT, rm_rect.size.x - 24.0, 6, Color(0.55, 0.65, 0.78))

	# Bottom bar: Unlock All Abilities toggle + controls hint
	draw_line(Vector2(panel.position.x + 8.0, panel.position.y + 202.0), Vector2(panel.position.x + panel.size.x - 8.0, panel.position.y + 202.0), border, 1.0)
	_dev_unlock_rect = Rect2(panel.position.x + 12.0, panel.position.y + 208.0, 178.0, 22.0)
	draw_rect(_dev_unlock_rect, Color(0.05, 0.18, 0.14, 0.92) if _dev_unlock_all else Color(0.08, 0.10, 0.14, 0.9))
	draw_rect(_dev_unlock_rect, emerald if _dev_unlock_all else border, false, 1.0)
	var chk := "[X] UNLOCK ALL ABILITIES" if _dev_unlock_all else "[ ] UNLOCK ALL ABILITIES"
	draw_string(font, Vector2(_dev_unlock_rect.position.x + 8.0, _dev_unlock_rect.position.y + 14.5), chk, HORIZONTAL_ALIGNMENT_LEFT, 166, 7, emerald if _dev_unlock_all else muted)
	draw_string(font, Vector2(panel.position.x + 198.0, panel.position.y + 222.0), "[L/R] REGION  [U/D] ROOM  [SPACE/TAP] PLAY", HORIZONTAL_ALIGNMENT_LEFT, 222, 6, muted)
