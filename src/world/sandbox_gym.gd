extends Room
## Phase 4 Abilities & Enemy Ecosystem Sandbox Gym.
## Contains all 6 ability pickups, Firmware pickups, LaserGate, MagneticWall,
## WaterVolume, and all 8 regular enemy archetypes for rapid playtesting.


func _init() -> void:
	room_id = &"sandbox_gym"


func get_layout() -> PackedStringArray:
	return PackedStringArray([
		"############################################################",
		"#..........................................................#",
		"#..........................................................#",
		"#..........................................................#",
		"#..........................................................#",
		"#..........................................................#",
		"#..........................................................#",
		"#..........................................................#",
		"#..........................................................#",
		"#..........................................................#",
		"#..........................................................#",
		"#..........................................................#",
		"#..........................................................#",
		"#..........................................................#",
		"#..S...R...................................................#",
		"########################################........############",
		"########################################........############",
	])


func _ready() -> void:
	super._ready()
	# Unlock all abilities & grant sample firmware when entering the gym
	for ab in GameState.ABILITIES:
		GameState.unlock_ability(ab)
	GameState.grant_firmware(&"arc_deflect")
	GameState.grant_firmware(&"extended_tether")
	GameState.grant_firmware(&"kinetic_siphon")
	GameState.grant_firmware(&"phase_stabilizer")

	# Ability gates
	var laser := LaserGate.new()
	laser.position = Vector2(210, 240)
	add_child(laser)

	var mag := MagneticWall.new()
	mag.position = Vector2(310, 240)
	add_child(mag)

	var water := WaterVolume.new()
	water.size = Vector2(128, 80)
	water.position = Vector2(640, 192)
	add_child(water)

	# Enemy showcase (all 6 new archetypes + Drone & Turret)
	_spawn_at(CombatAndroid.new(), Vector2(380, 240))
	_spawn_at(HeavyEnforcer.new(), Vector2(460, 240))
	_spawn_at(HunterScout.new(), Vector2(540, 240))
	_spawn_at(ScrapLoader.new(), Vector2(600, 240))
	_spawn_at(UnderwaterDrone.new(), Vector2(704, 224))
	_spawn_at(NeuralGuardian.new(), Vector2(820, 180))


func _spawn_at(n: Node2D, pos: Vector2) -> void:
	n.position = pos
	add_child(n)
