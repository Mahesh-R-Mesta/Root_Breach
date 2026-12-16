extends Node
## Swaps rooms inside the persistent World container, keeping the Player and
## HUD alive. Fades to black around the swap.

const FADE_TIME := 0.18
const FIRST_ROOM := "res://src/world/regions/forgotten_district/shelter_hub.tscn"

var current_room: Room = null
var current_room_path: String = ""
var _last_region: String = ""

var _world: Node2D
var _player: Player
var _fade: ColorRect
var _busy := false


func register(world: Node2D, player: Player, fade: ColorRect) -> void:
	_world = world
	_player = player
	_fade = fade


func start_new_game() -> void:
	GameState.reset()
	EventBus.player_hp_changed.emit(GameState.hp, GameState.MAX_HP)
	EventBus.charge_changed.emit(GameState.charge, GameState.max_charge)
	await change_room(FIRST_ROOM, &"start")
	GameState.set_checkpoint(FIRST_ROOM, _player.global_position)


func continue_game() -> void:
	var room := GameState.checkpoint_room if GameState.checkpoint_room != "" else FIRST_ROOM
	EventBus.player_hp_changed.emit(GameState.hp, GameState.MAX_HP)
	EventBus.charge_changed.emit(GameState.charge, GameState.max_charge)
	await change_room(room, &"start", GameState.checkpoint_pos)


## Reload the last checkpoint with full health.
func respawn() -> void:
	GameState.set_hp(GameState.MAX_HP)
	GameState.set_charge(GameState.max_charge)
	var room := GameState.checkpoint_room if GameState.checkpoint_room != "" else FIRST_ROOM
	await change_room(room, &"start", GameState.checkpoint_pos)
	_player.revive()


func change_room(path: String, spawn_id: StringName, explicit_pos: Vector2 = Vector2.INF) -> void:
	if _busy:
		return
	_busy = true
	_player.set_locked(true)
	await _fade_to(1.0)
	if current_room != null:
		_world.remove_child(current_room)
		current_room.queue_free()
		current_room = null
	var packed: PackedScene = load(path)
	if packed == null:
		push_error("SceneManager: cannot load room %s" % path)
		_busy = false
		return
	var room: Room = packed.instantiate()
	_world.add_child(room)
	current_room = room
	current_room_path = path
	_player.global_position = explicit_pos if explicit_pos != Vector2.INF else room.get_spawn(spawn_id)
	_player.velocity = Vector2.ZERO
	_player.apply_room_bounds(room.get_bounds_px())
	GameState.visited_rooms[String(room.room_id)] = true
	await get_tree().physics_frame
	await get_tree().physics_frame
	EventBus.room_entered.emit(room.room_id)
	if room.region_name != "" and room.region_name != _last_region:
		_last_region = room.region_name
		EventBus.toast.emit(room.region_name)
	await _fade_to(0.0)
	_player.set_locked(false)
	_busy = false


func _fade_to(alpha: float) -> void:
	if _fade == null:
		return
	var tw := create_tween()
	tw.tween_property(_fade, "color:a", alpha, FADE_TIME)
	await tw.finished
