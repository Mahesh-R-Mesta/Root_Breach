class_name SonarPylon
extends Node2D
## Visible animated underwater Sonar Pylon for the Abyssal Core boss arena.
## Hacking it reverses the chamber's sonar frequency to disorient the boss,
## then enters a brief cooldown with a visible recharge indicator.

signal activated

const TEX_PYLON := preload("res://assets/art/props/sonar_pylon_sheet.png")
const COOLDOWN := 7.0

var hackable: HackableComponent
var _sprite: Sprite2D
var _t: float = 0.0
var _cooldown_left: float = 0.0
var _pulse_wave: float = -1.0


func _ready() -> void:
	z_index = 4

	_sprite = Sprite2D.new()
	_sprite.texture = TEX_PYLON
	_sprite.hframes = 4
	_sprite.frame = 0
	_sprite.position = Vector2(0, -24)
	add_child(_sprite)

	hackable = HackableComponent.new()
	hackable.position = Vector2(0, -22)
	hackable.hack_level = 1
	hackable.breach_time = 0.65
	hackable.hacked.connect(_on_hacked)
	add_child(hackable)


func _on_hacked(_hacker: Node) -> void:
	_cooldown_left = COOLDOWN
	_pulse_wave = 0.0
	hackable.enabled = false
	hackable.highlighted = false
	AudioManager.play_sfx(&"hack_done", 0.05)
	activated.emit()


func _process(delta: float) -> void:
	_t += delta
	if _pulse_wave >= 0.0:
		_pulse_wave += delta * 2.2
		if _pulse_wave >= 1.0:
			_pulse_wave = -1.0
	if _cooldown_left > 0.0:
		_cooldown_left = maxf(0.0, _cooldown_left - delta)
		_sprite.frame = 3
		_sprite.modulate = Color(0.75, 0.55, 0.35, 0.9)
		if _cooldown_left <= 0.0:
			hackable.enabled = true
	else:
		_sprite.frame = int(_t * 6.0) % 4
		var glow := 0.95 + 0.15 * sin(_t * 6.0)
		_sprite.modulate = Color(glow, glow, glow + 0.1, 1.0)
	queue_redraw()


func _draw() -> void:
	var font := ThemeDB.fallback_font
	if _cooldown_left <= 0.0:
		# Soft cyan sonar beacon halo & floating "SONAR" label so player spots it immediately
		var p := 0.5 + 0.5 * sin(_t * 5.0)
		draw_arc(Vector2(0, -40), 6.0 + p * 6.0, -PI * 0.85, -PI * 0.15, 14, Color(0.16, 0.96, 1.0, 0.65 * (1.0 - p)), 1.5)
		draw_circle(Vector2(0, -22), 14.0, Color(0.16, 0.96, 1.0, 0.08 + 0.06 * p))
		draw_string(font, Vector2(-22, -51), "SONAR", HORIZONTAL_ALIGNMENT_CENTER, 44, 6, Color(0.16, 0.96, 1.0, 0.75 + 0.25 * p))
	else:
		# Recharging bar above pylon
		var frac := 1.0 - (_cooldown_left / COOLDOWN)
		draw_rect(Rect2(-11, -54, 22, 4), Color(0.08, 0.10, 0.14, 0.9))
		draw_rect(Rect2(-10, -53, 20.0 * frac, 2), Color("FACC15"))

	# Expanding reversed-sonar shockwave ring when activated
	if _pulse_wave >= 0.0:
		var r := 12.0 + _pulse_wave * 170.0
		var a := (1.0 - _pulse_wave) * 0.85
		draw_arc(Vector2(0, -34), r, 0.0, TAU, 32, Color(0.16, 0.96, 1.0, a), 2.5)
