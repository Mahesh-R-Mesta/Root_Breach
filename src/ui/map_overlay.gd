extends Control
## Toggleable Pause Menu, World Map & Firmware, and Settings Overlay.
## Press Esc (pause) or Tab (map), or tap the top-right PAUSE / MAP HUD buttons.

signal return_to_title_requested

const PAUSE_ITEMS: Array[Dictionary] = [
	{"id": &"resume", "label": "RESUME GAME"},
	{"id": &"map", "label": "MAP & FIRMWARE"},
	{"id": &"settings", "label": "SETTINGS"},
	{"id": &"title", "label": "RETURN TO TITLE"},
]

const ROOM_NODES: Dictionary = {
	"shelter_hub": {"pos": Vector2(54, 66), "label": "SHELTER"},
	"district_01": {"pos": Vector2(106, 66), "label": "DIST-01"},
	"district_02": {"pos": Vector2(158, 66), "label": "DIST-02"},
	"district_03": {"pos": Vector2(210, 66), "label": "DIST-03"},
	"industrial_01": {"pos": Vector2(210, 85), "label": "IND-01"},
	"industrial_02": {"pos": Vector2(158, 85), "label": "IND-02"},
	"industrial_03": {"pos": Vector2(106, 85), "label": "IND-03"},
	"industrial_boss": {"pos": Vector2(54, 85), "label": "BOSS-1"},
	"research_01": {"pos": Vector2(54, 104), "label": "LAB-01"},
	"research_02": {"pos": Vector2(106, 104), "label": "LAB-02"},
	"research_03": {"pos": Vector2(158, 104), "label": "LAB-03"},
	"research_boss": {"pos": Vector2(210, 104), "label": "BOSS-2"},
	"submerged_01": {"pos": Vector2(210, 123), "label": "SUB-01"},
	"submerged_02": {"pos": Vector2(158, 123), "label": "SUB-02"},
	"submerged_03": {"pos": Vector2(106, 123), "label": "SUB-03"},
	"submerged_boss": {"pos": Vector2(54, 123), "label": "BOSS-3"},
	"warzone_01": {"pos": Vector2(54, 142), "label": "WAR-01"},
	"warzone_02": {"pos": Vector2(106, 142), "label": "WAR-02"},
	"warzone_03": {"pos": Vector2(158, 142), "label": "WAR-03"},
	"warzone_boss": {"pos": Vector2(210, 142), "label": "BOSS-4"},
	"nexus_01": {"pos": Vector2(210, 161), "label": "NEX-01"},
	"nexus_02": {"pos": Vector2(158, 161), "label": "NEX-02"},
	"nexus_boss": {"pos": Vector2(106, 161), "label": "CORE"},
	"sandbox_gym": {"pos": Vector2(54, 161), "label": "GYM"},
}
const ROOM_EDGES: Array = [
	["shelter_hub", "district_01"],
	["district_01", "district_02"],
	["district_02", "district_03"],
	["district_03", "industrial_01"],
	["industrial_01", "industrial_02"],
	["industrial_02", "industrial_03"],
	["industrial_03", "industrial_boss"],
	["industrial_boss", "research_01"],
	["research_01", "research_02"],
	["research_02", "research_03"],
	["research_03", "research_boss"],
	["research_boss", "submerged_01"],
	["submerged_01", "submerged_02"],
	["submerged_02", "submerged_03"],
	["submerged_03", "submerged_boss"],
	["submerged_boss", "warzone_01"],
	["warzone_01", "warzone_02"],
	["warzone_02", "warzone_03"],
	["warzone_03", "warzone_boss"],
	["warzone_boss", "nexus_01"],
	["nexus_01", "nexus_02"],
	["nexus_02", "nexus_boss"],
]

const SETTINGS_ITEMS: Array[Dictionary] = [
	{"key": "master_vol", "label": "MASTER VOLUME", "kind": "pct"},
	{"key": "music_vol", "label": "MUSIC VOLUME", "kind": "pct"},
	{"key": "sfx_vol", "label": "SFX VOLUME", "kind": "pct"},
	{"key": "screen_shake_strength", "label": "SCREEN SHAKE", "kind": "pct"},
	{"key": "reduce_flashing", "label": "REDUCE FLASHING", "kind": "bool"},
	{"key": "touch_mode", "label": "TOUCH CONTROLS", "kind": "touch_mode"},
	{"key": "touch_opacity", "label": "TOUCH OPACITY", "kind": "pct"},
	{"key": "touch_scale", "label": "TOUCH SCALE", "kind": "scale"},
]
const TAB_BTN_RECT := Rect2(300, 19, 76, 16)
const CLOSE_BTN_RECT := Rect2(382, 19, 72, 16)

var _open: bool = false
var allow_hotkeys: bool = false
var _selected_fw: int = 0
var _tab: int = 0   # 0 = MAP & FIRMWARE, 1 = SETTINGS, 2 = PAUSE MENU
var _selected_setting: int = 0
var _selected_pause: int = 0
var _dragging_slider: int = -1


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	mouse_filter = Control.MOUSE_FILTER_STOP


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		if _open:
			toggle()
		elif allow_hotkeys:
			open_pause()
		else:
			return
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("map"):
		if not _open:
			if not allow_hotkeys:
				return
			open_map()
		elif _tab != 0:
			_tab = 0
			AudioManager.play_sfx(&"ui_confirm", 0.0)
			queue_redraw()
		else:
			toggle()
		get_viewport().set_input_as_handled()
		return
	if not _open:
		return
	if _tab == 2:
		_handle_pause_input(event)
		return
	if event.is_action_pressed("dash"):
		_tab = 1 - _tab
		AudioManager.play_sfx(&"ui_confirm", 0.0)
		queue_redraw()
		get_viewport().set_input_as_handled()
		return
	if _tab == 1:
		_handle_settings_input(event)
		return
	if event.is_action_pressed("move_up"):
		_selected_fw = maxi(0, _selected_fw - 1)
		AudioManager.play_sfx(&"ui_move", 0.0)
		queue_redraw()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("move_down"):
		var count := maxi(1, GameState.owned_firmware.size())
		_selected_fw = mini(count - 1, _selected_fw + 1)
		AudioManager.play_sfx(&"ui_move", 0.0)
		queue_redraw()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("jump") or event.is_action_pressed("attack") or event.is_action_pressed("tech"):
		if _selected_fw >= 0 and _selected_fw < GameState.owned_firmware.size():
			GameState.toggle_firmware(GameState.owned_firmware[_selected_fw])
			AudioManager.play_sfx(&"ui_confirm", 0.0)
			queue_redraw()
		get_viewport().set_input_as_handled()


func _handle_pause_input(event: InputEvent) -> void:
	if event.is_action_pressed("move_up"):
		_selected_pause = (_selected_pause - 1 + PAUSE_ITEMS.size()) % PAUSE_ITEMS.size()
		AudioManager.play_sfx(&"ui_move", 0.0)
		queue_redraw()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("move_down"):
		_selected_pause = (_selected_pause + 1) % PAUSE_ITEMS.size()
		AudioManager.play_sfx(&"ui_move", 0.0)
		queue_redraw()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("jump") or event.is_action_pressed("attack") or event.is_action_pressed("tech"):
		_activate_pause_item(PAUSE_ITEMS[_selected_pause]["id"])
		get_viewport().set_input_as_handled()


func _activate_pause_item(id: StringName) -> void:
	AudioManager.play_sfx(&"ui_confirm", 0.0)
	match id:
		&"resume":
			if _open:
				toggle()
		&"map":
			_tab = 0
			queue_redraw()
		&"settings":
			_tab = 1
			queue_redraw()
		&"title":
			if _open:
				toggle()
			return_to_title_requested.emit()


func _handle_settings_input(event: InputEvent) -> void:
	if event.is_action_pressed("move_up"):
		_selected_setting = maxi(0, _selected_setting - 1)
		AudioManager.play_sfx(&"ui_move", 0.0)
		queue_redraw()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("move_down"):
		_selected_setting = mini(SETTINGS_ITEMS.size() - 1, _selected_setting + 1)
		AudioManager.play_sfx(&"ui_move", 0.0)
		queue_redraw()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("move_left"):
		_adjust_setting(-0.1)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("move_right"):
		_adjust_setting(0.1)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("jump") or event.is_action_pressed("attack") or event.is_action_pressed("tech"):
		_adjust_setting(0.1, true)
		get_viewport().set_input_as_handled()


func _adjust_setting(delta: float, toggle_only: bool = false) -> void:
	var item: Dictionary = SETTINGS_ITEMS[_selected_setting]
	var key: String = String(item["key"])
	var kind: String = String(item["kind"])
	if kind == "bool":
		SettingsManager.set(key, not bool(SettingsManager.get(key)))
	elif kind == "touch_mode":
		var cur_m := int(SettingsManager.get(key))
		var step := 1 if (toggle_only or delta >= 0.0) else -1
		SettingsManager.set(key, (cur_m + step + 3) % 3)
	elif not toggle_only:
		var min_v := 0.75 if kind == "scale" else (0.2 if key == "touch_opacity" else 0.0)
		var max_v := 1.35 if kind == "scale" else 1.0
		var cur := float(SettingsManager.get(key))
		var nxt := snappedf(clampf(cur + delta, min_v, max_v), 0.05)
		SettingsManager.set(key, nxt)
	else:
		return
	SettingsManager.apply_all()
	SettingsManager.save_settings()
	AudioManager.play_sfx(&"ui_confirm", 0.0)
	queue_redraw()


func _gui_input(event: InputEvent) -> void:
	if not _open:
		return
	if event is InputEventScreenTouch:
		var e := event as InputEventScreenTouch
		if e.pressed:
			_handle_pointer_down(e.position)
		else:
			_dragging_slider = -1
	elif event is InputEventScreenDrag and _dragging_slider != -1:
		_apply_slider_drag(_dragging_slider, (event as InputEventScreenDrag).position.x)
	elif event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		var mb := event as InputEventMouseButton
		if mb.pressed:
			_handle_pointer_down(mb.position)
		else:
			_dragging_slider = -1
	elif event is InputEventMouseMotion and _dragging_slider != -1:
		_apply_slider_drag(_dragging_slider, (event as InputEventMouseMotion).position.x)


func _panel_origin() -> Vector2:
	return Vector2((maxf(size.x, 480.0) - 480.0) * 0.5, (maxf(size.y, 270.0) - 270.0) * 0.5)


func _handle_pointer_down(raw_pos: Vector2) -> void:
	var pos := raw_pos - _panel_origin()
	if _tab == 2:
		for i in range(PAUSE_ITEMS.size()):
			var btn := Rect2(150.0, 96.0 + float(i) * 30.0, 180.0, 24.0)
			if btn.has_point(pos):
				_selected_pause = i
				_activate_pause_item(PAUSE_ITEMS[i]["id"])
				return
		return
	if CLOSE_BTN_RECT.has_point(pos):
		AudioManager.play_sfx(&"ui_confirm", 0.0)
		toggle()
		return
	if TAB_BTN_RECT.has_point(pos):
		_tab = 1 - _tab
		AudioManager.play_sfx(&"ui_confirm", 0.0)
		queue_redraw()
		return
	if _tab == 0:
		for i in range(GameState.owned_firmware.size()):
			var y := 76.0 + float(i) * 20.0
			if Rect2(266, y - 10, 184, 18).has_point(pos):
				_selected_fw = i
				GameState.toggle_firmware(GameState.owned_firmware[i])
				AudioManager.play_sfx(&"ui_confirm", 0.0)
				queue_redraw()
				return
	else:
		for i in range(SETTINGS_ITEMS.size()):
			var y := 82.0 + float(i) * 19.0
			var row_rect := Rect2(34, y - 11, 412, 17)
			if row_rect.has_point(pos):
				_selected_setting = i
				var kind: String = String(SETTINGS_ITEMS[i]["kind"])
				if kind in ["pct", "scale"] and pos.x >= 244.0 and pos.x <= 390.0:
					_dragging_slider = i
					_apply_slider_drag(i, pos.x)
				else:
					_adjust_setting(0.1, true)
				return


func _apply_slider_drag(idx: int, raw_x_px: float) -> void:
	var x_px := raw_x_px - _panel_origin().x
	var item: Dictionary = SETTINGS_ITEMS[idx]
	var key: String = String(item["key"])
	var kind: String = String(item["kind"])
	var t := clampf((x_px - 250.0) / 130.0, 0.0, 1.0)
	var min_v := 0.75 if kind == "scale" else (0.2 if key == "touch_opacity" else 0.0)
	var max_v := 1.35 if kind == "scale" else 1.0
	var val := snappedf(lerpf(min_v, max_v, t), 0.05)
	SettingsManager.set(key, val)
	SettingsManager.apply_all()
	SettingsManager.save_settings()
	queue_redraw()


func open_pause() -> void:
	_tab = 2
	_selected_pause = 0
	if not _open:
		toggle()
	else:
		queue_redraw()


func open_map() -> void:
	_tab = 0
	if not _open:
		toggle()
	else:
		queue_redraw()


func open_settings() -> void:
	_tab = 1
	if not _open:
		toggle()
	else:
		queue_redraw()


func toggle() -> void:
	_open = not _open
	visible = _open
	get_tree().paused = _open
	if _open:
		_selected_fw = clampi(_selected_fw, 0, maxi(0, GameState.owned_firmware.size() - 1))
		queue_redraw()


func _draw() -> void:
	if not _open:
		return
	var font := ThemeDB.fallback_font
	var bg := Color(0.035, 0.047, 0.07, 0.90)
	var border := Color("3B475C")
	var cyan := Color("2AF5FF")
	var emerald := Color("34D399")
	var muted := Color("64748B")

	draw_rect(Rect2(Vector2.ZERO, size), Color(0.02, 0.03, 0.05, 0.65))
	draw_set_transform(_panel_origin(), 0.0, Vector2.ONE)
	if _tab == 2:
		_draw_pause_menu(font, border, cyan, muted)
		return
	draw_rect(Rect2(16, 16, 448, 238), bg)
	draw_rect(Rect2(16, 16, 448, 238), border, false, 1.0)
	var title := "ROOT BREACH // LATTICE MAP & FIRMWARE" if _tab == 0 else "ROOT BREACH // AUDIO & ACCESSIBILITY"
	draw_string(font, Vector2(28, 30), title, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, cyan)
	# Tappable header buttons (works on Android touch + mouse + keyboard)
	draw_rect(TAB_BTN_RECT, Color(0.08, 0.16, 0.24, 0.95))
	draw_rect(TAB_BTN_RECT, cyan, false, 1.0)
	draw_string(font, Vector2(TAB_BTN_RECT.position.x, TAB_BTN_RECT.position.y + 11), "SETTINGS" if _tab == 0 else "MAP", HORIZONTAL_ALIGNMENT_CENTER, TAB_BTN_RECT.size.x, 7, Color.WHITE)
	draw_rect(CLOSE_BTN_RECT, Color(0.14, 0.08, 0.10, 0.95))
	draw_rect(CLOSE_BTN_RECT, Color("FF3B5C"), false, 1.0)
	draw_string(font, Vector2(CLOSE_BTN_RECT.position.x, CLOSE_BTN_RECT.position.y + 11), "X CLOSE", HORIZONTAL_ALIGNMENT_CENTER, CLOSE_BTN_RECT.size.x, 7, Color.WHITE)

	if _tab == 1:
		_draw_settings_tab(font, border, cyan, emerald, muted)
		return

	# --- Left panel: Interconnected Map ---
	draw_rect(Rect2(26, 42, 224, 130), Color(0.07, 0.09, 0.14, 0.9))
	draw_rect(Rect2(26, 42, 224, 130), border, false, 1.0)
	draw_string(font, Vector2(34, 56), "DISCOVERED SECTORS", HORIZONTAL_ALIGNMENT_LEFT, -1, 7, muted)

	for edge in ROOM_EDGES:
		var a: String = edge[0]
		var b: String = edge[1]
		if GameState.visited_rooms.has(a) or GameState.visited_rooms.has(b):
			draw_line(ROOM_NODES[a]["pos"], ROOM_NODES[b]["pos"], border, 2.0)

	var cur_id := String(SceneManager.current_room.room_id) if SceneManager.current_room != null else ""
	for rid: String in ROOM_NODES:
		var visited: bool = GameState.visited_rooms.has(rid) or rid == cur_id
		if not visited:
			continue
		var pos: Vector2 = ROOM_NODES[rid]["pos"]
		var rect := Rect2(pos - Vector2(20, 7), Vector2(40, 14))
		var fill := Color("0E3A4D") if rid == cur_id else Color("1E293B")
		draw_rect(rect, fill)
		draw_rect(rect, cyan if rid == cur_id else emerald, false, 1.0)
		draw_string(font, Vector2(rect.position.x + 2, pos.y + 3), String(ROOM_NODES[rid].get("label", rid.to_upper().substr(0, 7))), HORIZONTAL_ALIGNMENT_CENTER, 36, 6, Color.WHITE)

	# --- Bottom-left: Abilities ---
	draw_string(font, Vector2(28, 188), "ABILITIES", HORIZONTAL_ALIGNMENT_LEFT, -1, 7, muted)
	for i in range(GameState.ABILITIES.size()):
		var ab: StringName = GameState.ABILITIES[i]
		var has_it := GameState.has_ability(ab)
		var col := i % 2
		var row := i / 2
		var p := Vector2(28 + col * 116, 202 + row * 14)
		draw_string(font, p, ("[*] " if has_it else "[ ] ") + String(ab).to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, 7, cyan if has_it else muted)

	# --- Right panel: Firmware Equip (3 Slots) ---
	draw_rect(Rect2(262, 42, 192, 200), Color(0.07, 0.09, 0.14, 0.9))
	draw_rect(Rect2(262, 42, 192, 200), border, false, 1.0)
	draw_string(font, Vector2(270, 56), "FIRMWARE (%d/%d)" % [GameState.equipped_firmware.size(), FirmwareCatalog.MAX_SLOTS], HORIZONTAL_ALIGNMENT_LEFT, -1, 7, emerald)

	if GameState.owned_firmware.is_empty():
		draw_string(font, Vector2(270, 78), "No Firmware chips found yet.", HORIZONTAL_ALIGNMENT_LEFT, -1, 7, muted)
	else:
		for i in range(GameState.owned_firmware.size()):
			var id: StringName = GameState.owned_firmware[i]
			var info: Dictionary = FirmwareCatalog.MODULES.get(id, {"name": String(id), "desc": ""})
			var eq := GameState.has_firmware(id)
			var y := 76.0 + i * 20.0
			if i == _selected_fw:
				draw_rect(Rect2(266, y - 10, 184, 16), Color(0.16, 0.96, 1.0, 0.15))
			var prefix := "[ON] " if eq else "[  ] "
			draw_string(font, Vector2(270, y), prefix + String(info["name"]), HORIZONTAL_ALIGNMENT_LEFT, -1, 7, emerald if eq else Color.WHITE)
		if _selected_fw >= 0 and _selected_fw < GameState.owned_firmware.size():
			var sel_id: StringName = GameState.owned_firmware[_selected_fw]
			var sel_info: Dictionary = FirmwareCatalog.MODULES.get(sel_id, {"desc": ""})
			draw_string(font, Vector2(270, 224), String(sel_info["desc"]), HORIZONTAL_ALIGNMENT_LEFT, 178, 6, cyan)
			draw_string(font, Vector2(270, 236), "[UP/DN] SELECT  [SPACE/E] TOGGLE", HORIZONTAL_ALIGNMENT_LEFT, -1, 6, muted)


func _draw_settings_tab(font: Font, border: Color, cyan: Color, emerald: Color, muted: Color) -> void:
	draw_rect(Rect2(26, 44, 428, 198), Color(0.07, 0.09, 0.14, 0.9))
	draw_rect(Rect2(26, 44, 428, 198), border, false, 1.0)
	draw_string(font, Vector2(38, 62), "SYSTEM CONFIGURATION (SAVED TO USER://SETTINGS.CFG)", HORIZONTAL_ALIGNMENT_LEFT, -1, 7, emerald)

	for i in range(SETTINGS_ITEMS.size()):
		var item: Dictionary = SETTINGS_ITEMS[i]
		var key: String = String(item["key"])
		var kind: String = String(item["kind"])
		var y := 82.0 + float(i) * 19.0
		if i == _selected_setting:
			draw_rect(Rect2(34, y - 11, 412, 16), Color(0.16, 0.96, 1.0, 0.14))
		draw_string(font, Vector2(42, y), String(item["label"]), HORIZONTAL_ALIGNMENT_LEFT, -1, 7, cyan if i == _selected_setting else Color.WHITE)
		if kind == "bool":
			var on := bool(SettingsManager.get(key))
			draw_string(font, Vector2(320, y), "[ON]" if on else "[OFF]", HORIZONTAL_ALIGNMENT_LEFT, -1, 7, emerald if on else muted)
		elif kind == "touch_mode":
			var m := int(SettingsManager.get(key))
			var labels := ["AUTO", "ALWAYS ON", "OFF"]
			draw_string(font, Vector2(304, y), "[%s]" % labels[clampi(m, 0, 2)], HORIZONTAL_ALIGNMENT_LEFT, -1, 7, cyan if m != 2 else muted)
		else:
			var v := float(SettingsManager.get(key))
			var norm := clampf((v - 0.75) / 0.60, 0.0, 1.0) if kind == "scale" else clampf(v, 0.0, 1.0)
			var bar := Rect2(250, y - 7, 130, 7)
			draw_rect(bar, Color("141923"))
			draw_rect(Rect2(bar.position, Vector2(bar.size.x * norm, bar.size.y)), cyan if i == _selected_setting else emerald)
			draw_rect(bar, border, false, 1.0)
			draw_string(font, Vector2(390, y), "%d%%" % int(round(v * 100.0)), HORIZONTAL_ALIGNMENT_LEFT, -1, 7, Color.WHITE)

	draw_string(font, Vector2(42, 236), "[TAP/DRAG] OR [ARROWS] ADJUST   [SHIFT/K] MAP   [ESC] CLOSE", HORIZONTAL_ALIGNMENT_LEFT, -1, 6, muted)


func _draw_pause_menu(font: Font, border: Color, cyan: Color, muted: Color) -> void:
	var gold := Color("FACC15")
	draw_rect(Rect2(118, 42, 244, 186), Color(0.035, 0.047, 0.07, 0.96))
	draw_rect(Rect2(118, 42, 244, 186), gold, false, 1.0)
	draw_string(font, Vector2(118, 66), "GAME PAUSED", HORIZONTAL_ALIGNMENT_CENTER, 244, 12, gold)
	draw_line(Vector2(142, 76), Vector2(338, 76), border, 1.0)
	for i in range(PAUSE_ITEMS.size()):
		var item: Dictionary = PAUSE_ITEMS[i]
		var btn := Rect2(150.0, 96.0 + float(i) * 30.0, 180.0, 24.0)
		var sel := (i == _selected_pause)
		var is_title: bool = (StringName(item["id"]) == &"title")
		var accent := Color("FF3B5C") if is_title else cyan
		draw_rect(btn, Color(0.20, 0.07, 0.10, 0.95) if (sel and is_title) else (Color(0.06, 0.22, 0.30, 0.95) if sel else Color(0.07, 0.09, 0.14, 0.92)))
		draw_rect(btn, accent if sel else border, false, 1.0)
		var pfx := "> " if sel else "  "
		draw_string(font, Vector2(btn.position.x, btn.position.y + 15.5), pfx + String(item["label"]), HORIZONTAL_ALIGNMENT_CENTER, btn.size.x, 8, Color.WHITE if sel else muted)
	draw_string(font, Vector2(118, 222), "[UP/DN] SELECT  [SPACE/TAP] CONFIRM  [ESC] RESUME", HORIZONTAL_ALIGNMENT_CENTER, 244, 6, muted)
