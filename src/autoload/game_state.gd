extends Node
## Persistent run state: stats, abilities, world flags, checkpoint.
## Everything here must stay JSON-serialisable (see to_dict / from_dict).

const MAX_HP := 5
const BASE_MAX_CHARGE := 100.0
const CHARGE_REGEN_PER_SEC := 4.0
const SAVE_VERSION := 1

const ABILITIES: Array[StringName] = [
	&"emp_burst", &"double_jump", &"cyber_dash",
	&"network_override", &"hydro_thruster", &"magnetic_grip",
]

var hp: int = MAX_HP
var max_charge: float = BASE_MAX_CHARGE
var charge: float = BASE_MAX_CHARGE
var data_shards: int = 0

var abilities: Dictionary = {}
var owned_firmware: Array[StringName] = []
var equipped_firmware: Array[StringName] = []
var flags: Dictionary = {}
var visited_rooms: Dictionary = {}

var checkpoint_room: String = ""
var checkpoint_pos: Vector2 = Vector2.INF
var checkpoint_spawn: StringName = &"start"
var suppress_ability_popup: bool = false


func _init() -> void:
	reset()


func reset() -> void:
	hp = MAX_HP
	max_charge = BASE_MAX_CHARGE
	charge = max_charge
	data_shards = 0
	abilities = {}
	for a in ABILITIES:
		abilities[a] = false
	owned_firmware = []
	equipped_firmware = []
	flags = {}
	visited_rooms = {}
	checkpoint_room = ""
	checkpoint_pos = Vector2.INF
	checkpoint_spawn = &"start"


func _process(delta: float) -> void:
	if charge < max_charge:
		var mult := 1.5 if has_firmware(&"hull_nanites") else 1.0
		set_charge(charge + CHARGE_REGEN_PER_SEC * mult * delta)


func set_hp(value: int) -> void:
	hp = clampi(value, 0, MAX_HP)
	EventBus.player_hp_changed.emit(hp, MAX_HP)


func set_charge(value: float) -> void:
	var v := clampf(value, 0.0, max_charge)
	if is_equal_approx(v, charge):
		return
	charge = v
	EventBus.charge_changed.emit(charge, max_charge)


func add_charge(amount: float) -> void:
	set_charge(charge + amount)


func spend_charge(amount: float) -> bool:
	if charge + 0.001 < amount:
		return false
	set_charge(charge - amount)
	return true


func has_ability(ability: StringName) -> bool:
	return bool(abilities.get(ability, false))


func unlock_ability(ability: StringName) -> void:
	if has_ability(ability):
		return
	abilities[ability] = true
	EventBus.ability_unlocked.emit(ability)


func splicer_level() -> int:
	return 2 if has_ability(&"network_override") else 1


func grant_firmware(id: StringName) -> void:
	if not owned_firmware.has(id):
		owned_firmware.append(id)


func has_firmware(id: StringName) -> bool:
	return equipped_firmware.has(id)


func toggle_firmware(id: StringName) -> bool:
	if not owned_firmware.has(id):
		return false
	if equipped_firmware.has(id):
		equipped_firmware.erase(id)
		return true
	if equipped_firmware.size() >= FirmwareCatalog.MAX_SLOTS:
		return false
	equipped_firmware.append(id)
	return true


func set_flag(key: String, value: Variant = true) -> void:
	flags[key] = value


func has_flag(key: String) -> bool:
	return bool(flags.get(key, false))


func set_checkpoint(room_path: String, pos: Vector2) -> void:
	checkpoint_room = room_path
	checkpoint_pos = pos


func to_dict() -> Dictionary:
	var ab := {}
	for k in abilities:
		ab[String(k)] = abilities[k]
	var fw_owned: Array[String] = []
	for id in owned_firmware:
		fw_owned.append(String(id))
	var fw_eq: Array[String] = []
	for id in equipped_firmware:
		fw_eq.append(String(id))
	return {
		"version": SAVE_VERSION,
		"hp": hp,
		"max_charge": max_charge,
		"data_shards": data_shards,
		"abilities": ab,
		"owned_firmware": fw_owned,
		"equipped_firmware": fw_eq,
		"flags": flags.duplicate(),
		"visited_rooms": visited_rooms.duplicate(),
		"checkpoint_room": checkpoint_room,
		"checkpoint_pos": [checkpoint_pos.x, checkpoint_pos.y] if checkpoint_pos != Vector2.INF else [],
	}


func from_dict(d: Dictionary) -> bool:
	if int(d.get("version", 0)) != SAVE_VERSION:
		push_warning("GameState: unsupported save version %s" % d.get("version"))
		return false
	reset()
	hp = clampi(int(d.get("hp", MAX_HP)), 1, MAX_HP)
	max_charge = float(d.get("max_charge", BASE_MAX_CHARGE))
	charge = max_charge
	data_shards = int(d.get("data_shards", 0))
	var ab: Dictionary = d.get("abilities", {})
	for k in ab:
		abilities[StringName(k)] = bool(ab[k])
	for k in d.get("owned_firmware", []):
		owned_firmware.append(StringName(k))
	for k in d.get("equipped_firmware", []):
		if owned_firmware.has(StringName(k)) and equipped_firmware.size() < FirmwareCatalog.MAX_SLOTS:
			equipped_firmware.append(StringName(k))
	flags = Dictionary(d.get("flags", {})).duplicate()
	visited_rooms = Dictionary(d.get("visited_rooms", {})).duplicate()
	checkpoint_room = String(d.get("checkpoint_room", ""))
	var p: Array = d.get("checkpoint_pos", [])
	checkpoint_pos = Vector2(float(p[0]), float(p[1])) if p.size() == 2 else Vector2.INF
	return true
