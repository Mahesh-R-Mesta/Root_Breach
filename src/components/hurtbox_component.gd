class_name HurtboxComponent
extends Area2D
## Receives hits and forwards the damage to a sibling HealthComponent.

signal hit(hitbox: HitboxComponent)

@export var health_path: NodePath
## Owner sets this above 1.0 while vulnerable (e.g. stunned = 1.5).
var damage_multiplier: float = 1.0
var enabled: bool = true

var health: HealthComponent


func _ready() -> void:
	if not health_path.is_empty():
		health = get_node_or_null(health_path) as HealthComponent


## Returns true if the hit was applied.
func receive_hit(hitbox: HitboxComponent) -> bool:
	if not enabled:
		return false
	var applied := true
	if health != null:
		applied = health.damage(int(round(hitbox.damage * damage_multiplier)))
	if applied:
		hit.emit(hitbox)
	return applied
