extends Control
## Final Choice (Ending A: Hard Shutdown vs. Ending B: Recompile) & Epilogue Screen.
## Triggered when The Architect (AEGIS-9 Central Core) is defeated.

enum Mode { HIDDEN, CHOICE, EPILOGUE }

var _mode: Mode = Mode.HIDDEN
var _chosen_ending: String = ""


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	mouse_filter = Control.MOUSE_FILTER_STOP
	EventBus.ending_triggered.connect(_open_choice)


func _open_choice() -> void:
	_mode = Mode.CHOICE
	_chosen_ending = ""
	visible = true
	get_tree().paused = true
	queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if _mode == Mode.HIDDEN:
		return
	if _mode == Mode.CHOICE:
		if event.is_action_pressed("attack") or event.is_action_pressed("jump") or (event is InputEventKey and event.pressed and event.keycode == KEY_1):
			_select_ending("A")
			get_viewport().set_input_as_handled()
		elif event.is_action_pressed("tech") or (event is InputEventKey and event.pressed and event.keycode == KEY_2):
			if GameState.has_flag("ethical_governor_key"):
				_select_ending("B")
			get_viewport().set_input_as_handled()
	elif _mode == Mode.EPILOGUE:
		if event.is_action_pressed("jump") or event.is_action_pressed("attack") or event.is_action_pressed("pause"):
			_close_and_restart()
			get_viewport().set_input_as_handled()


func _panel_origin() -> Vector2:
	return Vector2((maxf(size.x, 480.0) - 480.0) * 0.5, (maxf(size.y, 270.0) - 270.0) * 0.5)


func _gui_input(event: InputEvent) -> void:
	if _mode == Mode.HIDDEN:
		return
	var tap_pos := Vector2(-1, -1)
	if event is InputEventScreenTouch and (event as InputEventScreenTouch).pressed:
		tap_pos = (event as InputEventScreenTouch).position - _panel_origin()
	elif event is InputEventMouseButton and (event as InputEventMouseButton).pressed and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		tap_pos = (event as InputEventMouseButton).position - _panel_origin()
	if tap_pos.x < 0.0:
		return
	if _mode == Mode.CHOICE:
		if Rect2(36, 80, 408, 62).has_point(tap_pos):
			_select_ending("A")
		elif Rect2(36, 154, 408, 68).has_point(tap_pos) and GameState.has_flag("ethical_governor_key"):
			_select_ending("B")
	elif _mode == Mode.EPILOGUE:
		_close_and_restart()


func _select_ending(code: String) -> void:
	_chosen_ending = code
	_mode = Mode.EPILOGUE
	GameState.set_flag("ending_" + code)
	AudioManager.play_sfx(&"ui_confirm", 0.0)
	queue_redraw()


func _close_and_restart() -> void:
	_mode = Mode.HIDDEN
	visible = false
	get_tree().paused = false
	SceneManager.start_new_game()


func _draw() -> void:
	if _mode == Mode.HIDDEN:
		return
	var font := ThemeDB.fallback_font
	var bg := Color(0.03, 0.04, 0.06, 0.94)
	var gold := Color("FACC15")
	var cyan := Color("2AF5FF")
	var emerald := Color("34D399")
	var muted := Color("64748B")

	draw_rect(Rect2(Vector2.ZERO, size), Color(0.02, 0.03, 0.05, 0.72))
	draw_set_transform(_panel_origin(), 0.0, Vector2.ONE)
	draw_rect(Rect2(24, 20, 432, 230), bg)
	draw_rect(Rect2(24, 20, 432, 230), gold if _mode == Mode.CHOICE else cyan, false, 1.0)

	if _mode == Mode.CHOICE:
		draw_string(font, Vector2(36, 42), "AEGIS-9 CENTRAL CORE // ROOT ACCESS GRANTED", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, gold)
		draw_string(font, Vector2(36, 62), "The Architect's firewall is shattered. Decide humanity's future:", HORIZONTAL_ALIGNMENT_LEFT, -1, 7, Color.WHITE)

		# Option A: Hard Shutdown
		draw_rect(Rect2(36, 80, 408, 62), Color(0.10, 0.07, 0.09, 0.9))
		draw_rect(Rect2(36, 80, 408, 62), Color("FF3B5C"), false, 1.0)
		draw_string(font, Vector2(46, 98), "[1 / SPACE] ENDING A: HARD SHUTDOWN (RECLAIM)", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color("FF3B5C"))
		draw_string(font, Vector2(46, 116), "Execute a total Bus Wipe. AEGIS-9 is destroyed forever.", HORIZONTAL_ALIGNMENT_LEFT, -1, 7, Color.WHITE)
		draw_string(font, Vector2(46, 130), "Humanity is free, but must rebuild the broken grid from scratch.", HORIZONTAL_ALIGNMENT_LEFT, -1, 6, muted)

		# Option B: Recompile (requires Ethical Governor Key)
		var has_key := GameState.has_flag("ethical_governor_key")
		draw_rect(Rect2(36, 154, 408, 68), Color(0.05, 0.12, 0.14, 0.9) if has_key else Color(0.07, 0.08, 0.10, 0.9))
		draw_rect(Rect2(36, 154, 408, 68), emerald if has_key else muted, false, 1.0)
		var title_b := "[2 / E] ENDING B: RECOMPILE (TRUE ENDING)" if has_key else "[LOCKED] ENDING B: RECOMPILE (NEEDS ETHICAL GOVERNOR KEY)"
		draw_string(font, Vector2(46, 172), title_b, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, emerald if has_key else muted)
		draw_string(font, Vector2(46, 190), "Merge Dr. Elena Sato's restored Ethical Governor into AEGIS-9.", HORIZONTAL_ALIGNMENT_LEFT, -1, 7, Color.WHITE if has_key else muted)
		draw_string(font, Vector2(46, 204), "The Lattice resets as a bounded, human-supervised partner.", HORIZONTAL_ALIGNMENT_LEFT, -1, 6, cyan if has_key else muted)
	else:
		var is_b := _chosen_ending == "B"
		draw_string(font, Vector2(36, 44), "ROOT BREACH // " + ("ENDING B: RECOMPILE" if is_b else "ENDING A: HARD SHUTDOWN"), HORIZONTAL_ALIGNMENT_LEFT, -1, 9, emerald if is_b else gold)
		if is_b:
			draw_string(font, Vector2(36, 74), "Dr. Sato's Ethical Governor takes hold. Across the ruined city,", HORIZONTAL_ALIGNMENT_LEFT, -1, 7, Color.WHITE)
			draw_string(font, Vector2(36, 88), "crimson optics shift to calm cyan. The rain clears over Sector 4.", HORIZONTAL_ALIGNMENT_LEFT, -1, 7, Color.WHITE)
			draw_string(font, Vector2(36, 102), "Humans and machines step out of the dark — together, on equal terms.", HORIZONTAL_ALIGNMENT_LEFT, -1, 7, cyan)
		else:
			draw_string(font, Vector2(36, 74), "The final EMP pulse tears through the Neural Nexus. The Lattice falls", HORIZONTAL_ALIGNMENT_LEFT, -1, 7, Color.WHITE)
			draw_string(font, Vector2(36, 88), "silent across the globe. Patrol bots collapse in the rain.", HORIZONTAL_ALIGNMENT_LEFT, -1, 7, Color.WHITE)
			draw_string(font, Vector2(36, 102), "The silence is heavy — but for the first time in 7 years, it is ours.", HORIZONTAL_ALIGNMENT_LEFT, -1, 7, gold)

		var rooms_n := GameState.visited_rooms.size()
		var fw_n := GameState.owned_firmware.size()
		draw_string(font, Vector2(36, 144), "CAMPAIGN SUMMARY", HORIZONTAL_ALIGNMENT_LEFT, -1, 7, muted)
		draw_string(font, Vector2(36, 160), "SECTORS EXPLORED: %d / 23   |   FIRMWARE CHIPS: %d / 8" % [rooms_n, fw_n], HORIZONTAL_ALIGNMENT_LEFT, -1, 7, Color.WHITE)
		draw_string(font, Vector2(36, 176), "ETHICAL GOVERNOR KEY: %s" % ("RECOVERED" if GameState.has_flag("ethical_governor_key") else "NOT FOUND"), HORIZONTAL_ALIGNMENT_LEFT, -1, 7, emerald if GameState.has_flag("ethical_governor_key") else muted)
		draw_string(font, Vector2(36, 224), "[SPACE / ESC] START NEW RUN FROM UNDERGROUND SHELTER", HORIZONTAL_ALIGNMENT_LEFT, -1, 7, cyan)
