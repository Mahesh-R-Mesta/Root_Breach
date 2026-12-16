extends Node
## Runtime checks for autoload-dependent systems. Run with:
##   project_run(mode="custom", scene="res://tests/runtime_checks.tscn")
## and read results from the game log: lines start with "CHECK PASS" / "CHECK FAIL".

var _failed := 0
var _passed := 0


func _ready() -> void:
	await get_tree().process_frame
	_test_game_state_round_trip()
	_test_save_manager_round_trip()
	_test_corrupt_save_falls_back_to_backup()
	_test_version_rejected()
	_test_charge_rules()
	_test_hackable_levels()
	_test_health_and_hurtbox()
	_test_firmware_slots_and_save()
	_test_phase4_enemies_and_gates_instantiate()
	_test_phase5_boss_and_lore()
	_test_phase6_audio_and_feel()
	_test_phase7_settings_touch_and_perf()
	_test_phase8_release_readiness()
	print("CHECKS DONE passed=%d failed=%d" % [_passed, _failed])


func _check(name: String, ok: bool, detail: String = "") -> void:
	if ok:
		_passed += 1
		print("CHECK PASS ", name)
	else:
		_failed += 1
		print("CHECK FAIL ", name, " ", detail)


func _test_game_state_round_trip() -> void:
	GameState.reset()
	GameState.unlock_ability(&"emp_burst")
	GameState.set_flag("door_x")
	GameState.hp = 3
	GameState.max_charge = 120.0
	GameState.set_checkpoint("res://x.tscn", Vector2(72, 240))
	var text := JSON.stringify(GameState.to_dict())
	GameState.reset()
	var parsed: Variant = JSON.parse_string(text)
	_check("gs.json_parses", parsed is Dictionary)
	_check("gs.from_dict", GameState.from_dict(parsed))
	_check("gs.ability_kept", GameState.has_ability(&"emp_burst") and not GameState.has_ability(&"cyber_dash"))
	_check("gs.flag_kept", GameState.has_flag("door_x"))
	_check("gs.hp_kept", GameState.hp == 3, str(GameState.hp))
	_check("gs.checkpoint_kept", GameState.checkpoint_pos == Vector2(72, 240) and GameState.checkpoint_room == "res://x.tscn")
	GameState.reset()


func _test_save_manager_round_trip() -> void:
	GameState.reset()
	GameState.unlock_ability(&"emp_burst")
	GameState.set_flag("door_y")
	_check("save.write", SaveManager.save_game(9))
	GameState.reset()
	_check("save.has_save", SaveManager.has_save(9))
	_check("save.load", SaveManager.load_game(9))
	_check("save.state_restored", GameState.has_ability(&"emp_burst") and GameState.has_flag("door_y"))
	SaveManager.delete_save(9)
	_check("save.deleted", not SaveManager.has_save(9))
	GameState.reset()


func _test_corrupt_save_falls_back_to_backup() -> void:
	GameState.reset()
	GameState.set_flag("good")
	SaveManager.save_game(8)          # first write
	GameState.set_flag("second")
	SaveManager.save_game(8)          # second write: first becomes .bak
	var f := FileAccess.open(SaveManager.slot_path(8), FileAccess.WRITE)
	f.store_string("{ not json")      # corrupt the live file
	f.close()
	GameState.reset()
	_check("save.fallback_loads", SaveManager.load_game(8))
	_check("save.fallback_has_older_state", GameState.has_flag("good"))
	SaveManager.delete_save(8)
	GameState.reset()


func _test_version_rejected() -> void:
	GameState.reset()
	_check("gs.rejects_future_version", not GameState.from_dict({"version": 99}))


func _test_charge_rules() -> void:
	GameState.reset()
	_check("charge.starts_full", is_equal_approx(GameState.charge, GameState.max_charge))
	_check("charge.spend_ok", GameState.spend_charge(40.0))
	_check("charge.spend_reduces", is_equal_approx(GameState.charge, 60.0), str(GameState.charge))
	_check("charge.cannot_overspend", not GameState.spend_charge(999.0))
	GameState.add_charge(500.0)
	_check("charge.clamped_to_max", is_equal_approx(GameState.charge, GameState.max_charge))
	GameState.reset()


func _test_hackable_levels() -> void:
	var h := HackableComponent.new()
	h.hack_level = 2
	_check("hack.lv2_blocked_at_lv1", not h.can_be_hacked(1))
	_check("hack.lv2_ok_at_lv2", h.can_be_hacked(2))
	h.enabled = false
	_check("hack.disabled_blocks", not h.can_be_hacked(2))
	h.free()


func _test_health_and_hurtbox() -> void:
	var hp := HealthComponent.new()
	hp.max_health = 20
	hp.invuln_time = 0.5
	add_child(hp)
	_check("hp.starts_full", hp.current == 20)
	_check("hp.damage_applies", hp.damage(5) and hp.current == 15)
	_check("hp.invuln_blocks", not hp.damage(5) and hp.current == 15)
	hp.reset()
	var hurt := HurtboxComponent.new()
	add_child(hurt)
	hurt.health = hp
	hurt.damage_multiplier = 1.5
	var hb := HitboxComponent.new()
	hb.damage = 10
	add_child(hb)
	_check("hurtbox.multiplier", hurt.receive_hit(hb) and hp.current == 5, str(hp.current))
	hurt.enabled = false
	_check("hurtbox.disabled_ignores", not hurt.receive_hit(hb))
	var died := [false]
	hp.reset()
	hp.died.connect(func() -> void: died[0] = true)
	hp.damage(999)
	_check("hp.died_signal", died[0] and hp.is_dead())
	hp.queue_free()
	hurt.queue_free()
	hb.queue_free()


func _test_firmware_slots_and_save() -> void:
	GameState.reset()
	for id in [&"arc_deflect", &"extended_tether", &"kinetic_siphon", &"phase_stabilizer"]:
		GameState.grant_firmware(id)
	_check("fw.equip_1", GameState.toggle_firmware(&"arc_deflect"))
	_check("fw.equip_2", GameState.toggle_firmware(&"extended_tether"))
	_check("fw.equip_3", GameState.toggle_firmware(&"kinetic_siphon"))
	_check("fw.slot_cap_enforced", not GameState.toggle_firmware(&"phase_stabilizer"))
	var snap := GameState.to_dict()
	GameState.reset()
	_check("fw.round_trip", GameState.from_dict(snap) and GameState.has_firmware(&"kinetic_siphon") and GameState.equipped_firmware.size() == 3)
	GameState.reset()


func _test_phase4_enemies_and_gates_instantiate() -> void:
	var nodes: Array[Node] = [
		CombatAndroid.new(),
		HeavyEnforcer.new(),
		HunterScout.new(),
		ScrapLoader.new(),
		UnderwaterDrone.new(),
		NeuralGuardian.new(),
		LaserGate.new(),
		MagneticWall.new(),
		WaterVolume.new(),
		AbilityPickup.new(),
	]
	for n in nodes:
		add_child(n)
	_check("p4.all_10_nodes_in_tree", nodes.all(func(n: Node) -> bool: return n.is_inside_tree()))
	var enforcer := nodes[1] as HeavyEnforcer
	_check("p4.enforcer_starts_shielded", enforcer.shield_up)
	enforcer._on_emp()
	_check("p4.emp_drops_enforcer_shield", not enforcer.shield_up)
	var scout := nodes[2] as HunterScout
	_check("p4.scout_starts_cloaked", scout.cloaked)
	scout._on_emp()
	_check("p4.emp_breaks_scout_cloak", not scout.cloaked)
	var guardian := nodes[5] as NeuralGuardian
	_check("p4.guardian_starts_shielded", guardian.shields_active)
	guardian._on_emp()
	_check("p4.emp_drops_guardian_shields", not guardian.shields_active)
	for n in nodes:
		n.queue_free()


func _test_phase5_boss_and_lore() -> void:
	GameState.reset()
	var lore := LoreTerminal.new()
	lore.log_id = "test_log"
	add_child(lore)
	lore._on_hacked(null)
	_check("p5.lore_sets_flag", GameState.has_flag("lore_test_log"))
	lore.queue_free()

	var boss := FactoryOverseer.new()
	add_child(boss)
	_check("p5.boss_starts_phase1", boss.phase == 1 and not boss.core_exposed)
	boss.expose_core()
	_check("p5.boss_core_exposed", boss.core_exposed and is_equal_approx(boss._hurtbox.damage_multiplier, 2.0))
	boss._health.damage(100)
	_check("p5.boss_enters_phase2", boss.phase == 2)
	var died_flag := [false]
	boss.defeated.connect(func() -> void: died_flag[0] = true)
	boss._health.damage(200)
	_check("p5.boss_defeated_signal", died_flag[0])

	var hunter := TheHunter.new()
	add_child(hunter)
	_check("p5c.hunter_starts_phase1", hunter.phase == 1)
	hunter.cloaked = true
	hunter._on_emp()
	_check("p5c.hunter_emp_breaks_cloak_staggers", not hunter.cloaked and is_equal_approx(hunter._hurtbox.damage_multiplier, 1.75))
	hunter._health.damage(90)
	_check("p5c.hunter_enters_phase2", hunter.phase == 2)
	var h_died := [false]
	hunter.defeated.connect(func() -> void: h_died[0] = true)
	hunter._health.damage(200)
	_check("p5c.hunter_defeated_signal", h_died[0])

	var sub := AbyssalCore.new()
	add_child(sub)
	_check("p5d.abyssal_starts_phase1", sub.phase == 1 and not sub.hatch_open)
	sub.disorient()
	_check("p5d.abyssal_sonar_opens_hatch", sub.hatch_open and is_equal_approx(sub._hurtbox.damage_multiplier, 2.0))
	sub._health.damage(110)
	_check("p5d.abyssal_enters_phase2", sub.phase == 2)
	var s_died := [false]
	sub.defeated.connect(func() -> void: s_died[0] = true)
	sub._health.damage(250)
	_check("p5d.abyssal_defeated_signal", s_died[0])

	var wm := WarMachine.new()
	add_child(wm)
	_check("p5e.warmachine_starts_phase1", wm.phase == 1 and not wm.armor_stripped)
	wm.override_turrets()
	_check("p5e.warmachine_turrets_override_strips_armor", wm.armor_stripped and is_equal_approx(wm._hurtbox.damage_multiplier, 2.0))
	wm._health.damage(100)
	_check("p5e.warmachine_enters_phase2", wm.phase == 2)
	var w_died := [false]
	wm.defeated.connect(func() -> void: w_died[0] = true)
	wm._health.damage(250)
	_check("p5e.warmachine_defeated_signal", w_died[0])

	var arch := TheArchitect.new()
	add_child(arch)
	_check("p5f.architect_starts_phase1", arch.phase == 1 and not arch.firewall_active)
	arch._health.damage(120)
	_check("p5f.architect_enters_phase2", arch.phase == 2)
	arch._health.damage(100)
	_check("p5f.architect_phase3_firewall", arch.phase == 3 and arch.firewall_active and arch.nodes_remaining == 3)
	arch.breach_node()
	arch.breach_node()
	arch.breach_node()
	_check("p5f.architect_firewall_shattered", not arch.firewall_active and is_equal_approx(arch._hurtbox.damage_multiplier, 2.5))
	var a_died := [false]
	arch.defeated.connect(func() -> void: a_died[0] = true)
	arch._health.damage(200)
	_check("p5f.architect_defeated_signal", a_died[0])
	GameState.reset()


func _test_phase6_audio_and_feel() -> void:
	_check("p6.bus_music_exists", AudioServer.get_bus_index(&"Music") != -1)
	_check("p6.bus_sfx_exists", AudioServer.get_bus_index(&"SFX") != -1)
	_check("p6.bus_ui_exists", AudioServer.get_bus_index(&"UI") != -1)
	AudioManager.set_bus_volume(&"SFX", 0.0)
	_check("p6.zero_volume_mutes_safely", AudioServer.is_bus_mute(AudioServer.get_bus_index(&"SFX")))
	AudioManager.set_bus_volume(&"SFX", 0.8)
	_check("p6.nonzero_volume_unmutes", not AudioServer.is_bus_mute(AudioServer.get_bus_index(&"SFX")))
	_check("p6.sfx_bank_loaded", AudioManager.has_sfx(&"melee_swing") and AudioManager.has_sfx(&"emp_blast") and AudioManager.has_sfx(&"hack_complete"))
	_check("p6.music_bank_loaded", AudioManager.has_track(&"forgotten_district") and AudioManager.has_track(&"neural_nexus") and AudioManager.has_track(&"boss_theme"))
	var cam := FeelCamera.new()
	add_child(cam)
	cam.add_trauma(0.8)
	_check("p6.camera_trauma_added", cam.trauma > 0.75)
	for i in range(10):
		cam._process(0.1)
	_check("p6.camera_trauma_decays_to_zero", is_zero_approx(cam.trauma))
	cam.queue_free()
	_check("p6.atmo_themes_mapped",
		AtmosphereLayer.kind_for_room(&"district_01") == AtmosphereLayer.AtmoKind.RAIN
		and AtmosphereLayer.kind_for_room(&"industrial_01") == AtmosphereLayer.AtmoKind.EMBERS
		and AtmosphereLayer.kind_for_room(&"submerged_01") == AtmosphereLayer.AtmoKind.BUBBLES
		and AtmosphereLayer.kind_for_room(&"nexus_boss") == AtmosphereLayer.AtmoKind.NEXUS)


func _test_phase7_settings_touch_and_perf() -> void:
	var test_cfg := "user://test_settings_qa.cfg"
	SettingsManager.reset_defaults()
	SettingsManager.music_vol = 0.45
	SettingsManager.screen_shake_strength = 0.0
	SettingsManager.reduce_flashing = true
	SettingsManager.touch_opacity = 0.60
	_check("p7.settings_save", SettingsManager.save_settings(test_cfg))
	SettingsManager.reset_defaults()
	_check("p7.settings_load", SettingsManager.load_settings(test_cfg))
	_check("p7.settings_round_trip",
		is_equal_approx(SettingsManager.music_vol, 0.45)
		and is_equal_approx(SettingsManager.screen_shake_strength, 0.0)
		and SettingsManager.reduce_flashing
		and is_equal_approx(SettingsManager.touch_opacity, 0.60))
	DirAccess.remove_absolute(test_cfg)

	var cam := FeelCamera.new()
	add_child(cam)
	cam.look_ahead_px = 0.0
	cam.add_trauma(1.0)
	cam._process(0.016)
	_check("p7.camera_respects_zero_shake_setting", cam.offset == Vector2.ZERO, str(cam.offset))
	cam.queue_free()
	SettingsManager.reset_defaults()

	var touch_script := load("res://src/ui/touch_overlay.gd") as Script
	var touch := Control.new()
	touch.set_script(touch_script)
	add_child(touch)
	SettingsManager.touch_mode = 1
	SettingsManager.apply_all()
	_check("p7.touch_mode_on_activates", touch.is_touch_active())
	# Simultaneous multi-touch: thumbstick drag (id 1) + JMP button (id 2)
	touch._on_press(1, Vector2(70, 200))
	touch._update_stick(Vector2(102, 200))
	touch._on_press(2, touch._buttons[&"jump"]["pos"])
	_check("p7.touch_multi_button_maps_action", Input.is_action_pressed(&"jump") and Input.is_action_pressed(&"move_right"))
	touch._on_release(2)
	_check("p7.touch_independent_release", not Input.is_action_pressed(&"jump") and Input.is_action_pressed(&"move_right"))
	touch.release_all()
	_check("p7.touch_release_all_clears_actions", not Input.is_action_pressed(&"jump") and not Input.is_action_pressed(&"move_right"))
	SettingsManager.reset_defaults()
	touch.queue_free()

	var all_rooms := [
		"res://src/world/regions/forgotten_district/shelter_hub.tscn",
		"res://src/world/regions/forgotten_district/district_01.tscn",
		"res://src/world/regions/forgotten_district/district_02.tscn",
		"res://src/world/regions/forgotten_district/district_03.tscn",
		"res://src/world/regions/industrial_core/industrial_01.tscn",
		"res://src/world/regions/industrial_core/industrial_02.tscn",
		"res://src/world/regions/industrial_core/industrial_03.tscn",
		"res://src/world/regions/industrial_core/industrial_boss.tscn",
		"res://src/world/regions/research_facility/research_01.tscn",
		"res://src/world/regions/research_facility/research_02.tscn",
		"res://src/world/regions/research_facility/research_03.tscn",
		"res://src/world/regions/research_facility/research_boss.tscn",
		"res://src/world/regions/submerged_network/submerged_01.tscn",
		"res://src/world/regions/submerged_network/submerged_02.tscn",
		"res://src/world/regions/submerged_network/submerged_03.tscn",
		"res://src/world/regions/submerged_network/submerged_boss.tscn",
		"res://src/world/regions/autonomous_warzone/warzone_01.tscn",
		"res://src/world/regions/autonomous_warzone/warzone_02.tscn",
		"res://src/world/regions/autonomous_warzone/warzone_03.tscn",
		"res://src/world/regions/autonomous_warzone/warzone_boss.tscn",
		"res://src/world/regions/neural_nexus/nexus_01.tscn",
		"res://src/world/regions/neural_nexus/nexus_02.tscn",
		"res://src/world/regions/neural_nexus/nexus_boss.tscn",
	]
	var loaded_ok := 0
	for p: String in all_rooms:
		if ResourceLoader.exists(p) and load(p) is PackedScene:
			loaded_ok += 1
	_check("p7.all_23_room_scenes_load", loaded_ok == 23, "%d/23" % loaded_ok)

	var proc_ms := Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0
	var draws := int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
	print("PERF_BENCHMARK proc_ms=%.2f draw_calls=%d" % [proc_ms, draws])
	_check("p7.frame_time_under_16ms", proc_ms < 16.67, "%.2f ms" % proc_ms)
	_check("p7.draw_calls_under_budget", draws < 60, str(draws))


func _test_phase8_release_readiness() -> void:
	_check("p8.version_set", String(ProjectSettings.get_setting("application/config/version", "")) == "1.0.0")
	_check("p8.export_presets_exist", FileAccess.file_exists("res://export_presets.cfg"))
	var presets_txt := FileAccess.get_file_as_string("res://export_presets.cfg")
	_check("p8.has_windows_and_android_presets",
		presets_txt.contains("name=\"Windows Desktop\"") and presets_txt.contains("name=\"Android\""))
	var title_script := load("res://src/ui/title_overlay.gd") as Script
	var title := Control.new()
	title.set_script(title_script)
	add_child(title)
	title.open_title()
	_check("p8.title_opens_cleanly", title.is_open() and title.visible)
	title.close_title()
	_check("p8.title_closes_cleanly", not title.is_open() and not title.visible)
	title.queue_free()

	# Regression: walkable enemies past patrol boundary must walk back without flipping left/right
	var bot := CombatAndroid.new()
	bot.global_position = Vector2(200.0, 200.0)
	add_child(bot)
	bot.global_position.x = 260.0   # 60 px past home (boundary = 44 px)
	bot._face = 1
	bot._physics_process(0.016)
	var f1 := bot._face
	bot._physics_process(0.016)
	var f2 := bot._face
	_check("p8.walkable_patrol_no_flip_jitter", f1 == -1 and f2 == -1, "%d,%d" % [f1, f2])
	bot.queue_free()

	# Regression: hacked SecurityTurret must disable own hurtbox, target enemy, and fire cyan bolts
	var turret := SecurityTurret.new()
	turret.global_position = Vector2(100.0, 200.0)
	add_child(turret)
	var foe := CombatAndroid.new()
	foe.global_position = Vector2(240.0, 200.0)
	add_child(foe)
	turret._on_hacked(null)
	var tgt := turret._find_target()
	_check("p8.hacked_turret_targets_enemy_and_switches_layer", turret.allied and turret._hurtbox.collision_layer == 4 and tgt == foe)
	turret._aim = Vector2.RIGHT
	turret._shoot()
	var spawned_bolt: Projectile = null
	for ch in get_children():
		if ch is Projectile and (ch as Projectile).player_team and (ch as Projectile).damage == 8:
			spawned_bolt = ch as Projectile
	_check("p8.hacked_turret_fires_allied_bolt", spawned_bolt != null and spawned_bolt.source == turret)
	if spawned_bolt != null:
		foe._on_hit(spawned_bolt)
		_check("p8.enemy_retaliates_against_hacked_turret", foe._find_hostile_player() == turret)
		spawned_bolt.queue_free()
	turret.queue_free()
	foe.queue_free()
