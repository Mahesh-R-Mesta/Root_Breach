class_name HitboxComponent
extends Area2D
## Deals damage to any HurtboxComponent it overlaps. Enable per swing with
## set_active(); each enable reports at most one hit per hurtbox.

signal hit_landed(hurtbox: HurtboxComponent)

@export var damage: int = 10
@export var knockback: float = 120.0

var _already_hit: Array[HurtboxComponent] = []


func _ready() -> void:
	area_entered.connect(_on_area_entered)


func set_active(active: bool) -> void:
	if active:
		_already_hit.clear()
	set_deferred("monitoring", active)


func _on_area_entered(area: Area2D) -> void:
	if area is HurtboxComponent and not _already_hit.has(area):
		_already_hit.append(area)
		if area.receive_hit(self):
			hit_landed.emit(area)
