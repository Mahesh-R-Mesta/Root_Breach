extends Node
## Persistent user settings (audio, accessibility, Android touch ergonomics).
## Saved to user://settings.cfg via ConfigFile and applied immediately on change.

signal settings_changed

const SETTINGS_PATH := "user://settings.cfg"

var master_vol: float = 1.0
var music_vol: float = 0.75
var sfx_vol: float = 0.85
var ui_vol: float = 0.80
var screen_shake_strength: float = 1.0
var reduce_flashing: bool = false
var touch_opacity: float = 0.85
var touch_scale: float = 1.0
var touch_mode: int = 0       # 0 = AUTO, 1 = ON, 2 = OFF
var haptics_enabled: bool = true


func _ready() -> void:
	load_settings()
	apply_all()


func load_settings(path: String = SETTINGS_PATH) -> bool:
	var cfg := ConfigFile.new()
	if cfg.load(path) != OK:
		return false
	master_vol = clampf(float(cfg.get_value("audio", "master", 1.0)), 0.0, 1.0)
	music_vol = clampf(float(cfg.get_value("audio", "music", 0.75)), 0.0, 1.0)
	sfx_vol = clampf(float(cfg.get_value("audio", "sfx", 0.85)), 0.0, 1.0)
	ui_vol = clampf(float(cfg.get_value("audio", "ui", 0.80)), 0.0, 1.0)
	screen_shake_strength = clampf(float(cfg.get_value("accessibility", "screen_shake", 1.0)), 0.0, 1.0)
	reduce_flashing = bool(cfg.get_value("accessibility", "reduce_flashing", false))
	touch_opacity = clampf(float(cfg.get_value("touch", "opacity", 0.85)), 0.2, 1.0)
	touch_scale = clampf(float(cfg.get_value("touch", "scale", 1.0)), 0.75, 1.35)
	touch_mode = clampi(int(cfg.get_value("touch", "mode", 0)), 0, 2)
	haptics_enabled = bool(cfg.get_value("touch", "haptics", true))
	return true


func save_settings(path: String = SETTINGS_PATH) -> bool:
	var cfg := ConfigFile.new()
	cfg.set_value("audio", "master", master_vol)
	cfg.set_value("audio", "music", music_vol)
	cfg.set_value("audio", "sfx", sfx_vol)
	cfg.set_value("audio", "ui", ui_vol)
	cfg.set_value("accessibility", "screen_shake", screen_shake_strength)
	cfg.set_value("accessibility", "reduce_flashing", reduce_flashing)
	cfg.set_value("touch", "opacity", touch_opacity)
	cfg.set_value("touch", "scale", touch_scale)
	cfg.set_value("touch", "mode", touch_mode)
	cfg.set_value("touch", "haptics", haptics_enabled)
	return cfg.save(path) == OK


func apply_all() -> void:
	AudioManager.set_bus_volume(&"Master", master_vol)
	AudioManager.set_bus_volume(&"Music", music_vol)
	AudioManager.set_bus_volume(&"SFX", sfx_vol)
	AudioManager.set_bus_volume(&"UI", ui_vol)
	settings_changed.emit()


func reset_defaults() -> void:
	master_vol = 1.0
	music_vol = 0.75
	sfx_vol = 0.85
	ui_vol = 0.80
	screen_shake_strength = 1.0
	reduce_flashing = false
	touch_opacity = 0.85
	touch_scale = 1.0
	touch_mode = 0
	haptics_enabled = true
	apply_all()
	save_settings()
