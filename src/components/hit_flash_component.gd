class_name HitFlashComponent
extends Node
## Applies hit_flash.gdshader to a CanvasItem and exposes flash().

const SHADER := preload("res://assets/shaders/hit_flash.gdshader")

var _mat: ShaderMaterial
var _tween: Tween


func setup(target: CanvasItem) -> void:
	_mat = ShaderMaterial.new()
	_mat.shader = SHADER
	target.material = _mat


func flash(duration: float = 0.07) -> void:
	if _mat == null:
		return
	if _tween != null and _tween.is_valid():
		_tween.kill()
	var peak := 0.35 if SettingsManager.reduce_flashing else 1.0
	_mat.set_shader_parameter("flash", peak)
	_tween = create_tween()
	_tween.tween_property(_mat, "shader_parameter/flash", 0.0, duration)
