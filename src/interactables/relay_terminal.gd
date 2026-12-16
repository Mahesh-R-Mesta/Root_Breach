class_name RelayTerminal
extends Node2D
## Save point. Hack it to heal, refill charge, set the respawn point and save.

var _hackable: HackableComponent
var _pulse: float = 0.0


func _ready() -> void:
	_hackable = HackableComponent.new()
	_hackable.position = Vector2(0, -14)
	_hackable.hack_level = 1
	_hackable.breach_time = 0.5
	add_child(_hackable)
	_hackable.hacked.connect(_on_hacked)


func _on_hacked(_hacker: Node) -> void:
	GameState.set_hp(GameState.MAX_HP)
	GameState.set_charge(GameState.max_charge)
	var player := get_tree().get_first_node_in_group(&"player") as Player
	if player != null:
		player.health.reset()
	GameState.set_checkpoint(SceneManager.current_room_path, global_position)
	var ok := SaveManager.save_game(1)
	EventBus.checkpoint_saved.emit(StringName(SceneManager.current_room.room_id))
	EventBus.toast.emit("RELAY SYNCED - GAME SAVED" if ok else "RELAY SYNCED - SAVE FAILED")
	_pulse = 1.0
	_hackable.enabled = false
	await get_tree().create_timer(1.0).timeout
	_hackable.enabled = true


func _process(delta: float) -> void:
	_pulse = maxf(0.0, _pulse - delta)
	queue_redraw()


func _draw() -> void:
	var dark := Color("141923")
	var steel := Color("3B475C")
	var green := Color("34D399")
	draw_rect(Rect2(-7, -4, 14, 4), dark)
	draw_rect(Rect2(-5, -26, 10, 23), steel)
	draw_rect(Rect2(-5, -26, 10, 1), Color("A8B8CC"))
	draw_rect(Rect2(-3, -23, 6, 8), dark)
	var glow := 0.6 + 0.4 * sin(Time.get_ticks_msec() / 400.0) + _pulse
	draw_rect(Rect2(-2, -22, 4, 6), Color(green, clampf(glow, 0.3, 1.0)))
	draw_circle(Vector2(0, -10), 1.5, green)
