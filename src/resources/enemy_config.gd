class_name EnemyConfig
extends Resource
## Data-driven stats for any regular enemy archetype.

@export var enemy_id: StringName = &""
@export var display_name: String = ""
@export var max_health: int = 20
@export var move_speed: float = 60.0
@export var contact_damage: int = 1
@export var attack_damage: int = 1
@export var emp_damage: int = 10
@export var stun_duration: float = 2.5
@export var override_hack_level: int = 2
@export var override_duration: float = 10.0
@export var can_hijack_ally: bool = true
@export var charge_reward: float = 15.0
