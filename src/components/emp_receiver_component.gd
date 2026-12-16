class_name EmpReceiverComponent
extends Node2D
## Marks an entity as affected by EMP bursts. The owner reacts to emp_hit.

signal emp_hit


func _ready() -> void:
	add_to_group(&"emp_receiver")


func on_emp() -> void:
	emp_hit.emit()
