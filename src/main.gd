extends Node
## Root of the game. Owns the persistent World container, Player, HUD and fade.
## Debug (editor/debug builds only): F5 = quick save, F9 = quick load.

@onready var world: Node2D = $World
@onready var player: Player = $Player
@onready var fade: ColorRect = $Fade/ColorRect
@onready var hud: Control = $HUD/Hud
@onready var map_overlay: Control = $Menu/MapOverlay
@onready var touch_overlay: Control = $Touch/TouchOverlay
@onready var title_overlay: Control = $Title/TitleOverlay
@onready var intro_story: Control = $IntroStory/IntroStoryOverlay
@onready var ability_popup: Control = $AbilityPopup/AbilityUnlockOverlay

var _intro_starts_new_game: bool = false


func _ready() -> void:
	SceneManager.register(world, player, fade)
	EventBus.player_died.connect(func() -> void: EventBus.toast.emit("SIGNAL LOST"))
	title_overlay.start_new_requested.connect(_on_title_new_game)
	title_overlay.continue_requested.connect(_on_title_continue)
	title_overlay.story_requested.connect(_on_title_story)
	title_overlay.settings_requested.connect(func() -> void: map_overlay.open_settings())
	if OS.is_debug_build():
		title_overlay.dev_level_requested.connect(_on_dev_level_requested)
	hud.pause_requested.connect(_on_hud_pause)
	hud.map_requested.connect(_on_hud_map)
	map_overlay.return_to_title_requested.connect(_on_return_to_title)
	intro_story.finished.connect(_on_intro_finished)
	fade.color = Color(0, 0, 0, 1)
	await get_tree().process_frame
	if "--continue" in OS.get_cmdline_user_args() and SaveManager.load_game(1):
		await SceneManager.continue_game()
		_set_gameplay_ui(true)
	elif "--skip-title" in OS.get_cmdline_user_args():
		await SceneManager.start_new_game()
		_set_gameplay_ui(true)
	else:
		await SceneManager.start_new_game()
		player.set_locked(true)
		_set_gameplay_ui(false)
		title_overlay.open_title()


func _set_gameplay_ui(active: bool) -> void:
	hud.call("set_buttons_enabled", active)
	map_overlay.set("allow_hotkeys", active)


func _on_title_new_game() -> void:
	_intro_starts_new_game = true
	player.set_locked(true)
	_set_gameplay_ui(false)
	intro_story.call("play_intro")


func _on_title_story() -> void:
	_intro_starts_new_game = false
	player.set_locked(true)
	_set_gameplay_ui(false)
	intro_story.call("play_intro")


func _on_intro_finished() -> void:
	if _intro_starts_new_game:
		_intro_starts_new_game = false
		await SceneManager.start_new_game()
		player.set_locked(false)
		_set_gameplay_ui(true)
	else:
		_set_gameplay_ui(false)
		title_overlay.open_title()


func _on_title_continue() -> void:
	if SaveManager.load_game(1):
		await SceneManager.continue_game()
		player.set_locked(false)
		_set_gameplay_ui(true)
	else:
		await SceneManager.start_new_game()
		player.set_locked(false)
		_set_gameplay_ui(true)


func _on_hud_pause() -> void:
	if not title_overlay.is_open() and not intro_story.call("is_playing"):
		map_overlay.open_pause()


func _on_hud_map() -> void:
	if not title_overlay.is_open() and not intro_story.call("is_playing"):
		map_overlay.open_map()


func _on_return_to_title() -> void:
	if SceneManager.current_room != null:
		SaveManager.save_game(1)
	player.set_locked(true)
	_set_gameplay_ui(false)
	title_overlay.open_title()


func _on_dev_level_requested(scene_path: String, unlock_all: bool) -> void:
	if not OS.is_debug_build():
		return
	get_tree().paused = false
	GameState.reset()
	EventBus.player_hp_changed.emit(GameState.hp, GameState.MAX_HP)
	EventBus.charge_changed.emit(GameState.charge, GameState.max_charge)
	if unlock_all:
		GameState.suppress_ability_popup = true
		for ab in GameState.ABILITIES:
			GameState.unlock_ability(ab)
		GameState.set_flag("ethical_governor_key")
		GameState.suppress_ability_popup = false
	await SceneManager.change_room(scene_path, &"start")
	player.set_locked(false)
	_set_gameplay_ui(true)
	EventBus.toast.emit("DEV WARP: " + scene_path.get_file().get_basename().to_upper())


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		if touch_overlay != null and touch_overlay.has_method("release_all"):
			touch_overlay.release_all()
		if not get_tree().paused and not title_overlay.is_open() and not intro_story.call("is_playing") and map_overlay != null and map_overlay.has_method("open_pause"):
			map_overlay.open_pause()
	elif what == NOTIFICATION_WM_CLOSE_REQUEST:
		if SceneManager.current_room != null:
			SaveManager.save_game(1)


func _unhandled_input(event: InputEvent) -> void:
	if not OS.is_debug_build() or not event is InputEventKey or not event.pressed or event.echo:
		return
	match (event as InputEventKey).keycode:
		KEY_QUOTELEFT:
			if not title_overlay.is_open():
				get_tree().paused = true
				title_overlay.open_dev_level_select()
		KEY_F1:
			var fps := Performance.get_monitor(Performance.TIME_FPS)
			var proc_ms := Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0
			var phys_ms := Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0
			var draws := int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
			var orphans := int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))
			var msg := "PERF %.0f FPS | CPU %.2fms | PHYS %.2fms | DRAW %d | ORPH %d" % [fps, proc_ms, phys_ms, draws, orphans]
			print(msg)
			EventBus.toast.emit(msg)
		KEY_F12:
			if intro_story != null and intro_story.has_method("play_intro"):
				_intro_starts_new_game = true
				title_overlay.close_title()
				player.set_locked(true)
				intro_story.call("play_intro")
		KEY_F11:
			if ability_popup != null and ability_popup.has_method("show_capability"):
				title_overlay.close_title()
				ability_popup.call("show_capability", &"double_jump")
		KEY_F10:
			if touch_overlay != null and touch_overlay.has_method("set_preview"):
				var on: bool = not bool(touch_overlay.call("is_touch_active"))
				touch_overlay.call("set_preview", on)
				EventBus.toast.emit("ANDROID TOUCH PREVIEW: " + ("ON" if on else "OFF"))
		KEY_F5:
			EventBus.toast.emit("QUICK SAVE" if SaveManager.save_game(1) else "SAVE FAILED")
		KEY_F9:
			if SaveManager.load_game(1):
				await SceneManager.continue_game()
				EventBus.toast.emit("QUICK LOAD")
		KEY_F8:
			title_overlay.close_title()
			await SceneManager.change_room("res://src/world/sandbox_gym.tscn", &"start")
			EventBus.toast.emit("PHASE 4 SANDBOX GYM")
		KEY_F7:
			title_overlay.close_title()
			GameState.suppress_ability_popup = true
			GameState.unlock_ability(&"emp_burst")
			GameState.suppress_ability_popup = false
			await SceneManager.change_room("res://src/world/regions/industrial_core/industrial_boss.tscn", &"start")
		KEY_F6:
			title_overlay.close_title()
			GameState.suppress_ability_popup = true
			GameState.unlock_ability(&"emp_burst")
			GameState.unlock_ability(&"double_jump")
			GameState.unlock_ability(&"cyber_dash")
			GameState.suppress_ability_popup = false
			await SceneManager.change_room("res://src/world/regions/research_facility/research_boss.tscn", &"start")
		KEY_F4:
			title_overlay.close_title()
			GameState.suppress_ability_popup = true
			for ab in [&"emp_burst", &"double_jump", &"cyber_dash", &"network_override", &"hydro_thruster"]:
				GameState.unlock_ability(ab)
			GameState.suppress_ability_popup = false
			await SceneManager.change_room("res://src/world/regions/submerged_network/submerged_boss.tscn", &"start")
		KEY_F3:
			title_overlay.close_title()
			GameState.suppress_ability_popup = true
			for ab in GameState.ABILITIES:
				GameState.unlock_ability(ab)
			GameState.suppress_ability_popup = false
			await SceneManager.change_room("res://src/world/regions/autonomous_warzone/warzone_boss.tscn", &"start")
		KEY_F2:
			title_overlay.close_title()
			GameState.suppress_ability_popup = true
			for ab in GameState.ABILITIES:
				GameState.unlock_ability(ab)
			GameState.suppress_ability_popup = false
			GameState.set_flag("ethical_governor_key")
			await SceneManager.change_room("res://src/world/regions/neural_nexus/nexus_boss.tscn", &"start")
