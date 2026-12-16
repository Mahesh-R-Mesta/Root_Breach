extends Node
## Typed cross-system signals. UI, audio and save code listen here so they
## never hold references into gameplay scenes.

signal player_hp_changed(current: int, maximum: int)
signal charge_changed(current: float, maximum: float)
signal ability_unlocked(ability: StringName)
signal room_entered(room_id: StringName)
signal player_died
signal checkpoint_saved(room_id: StringName)
## 0..1 while hacking, -1 when no hack is running.
signal hack_progress(progress: float)
signal boss_hp_changed(boss_name: String, current: int, maximum: int)
signal ending_triggered
signal toast(text: String)
signal sfx_requested(sfx_id: StringName)
signal feedback_requested(tier: StringName, world_pos: Vector2)
