class_name LaserGate
extends Area2D
## Red Security Laser Grid. Damages and knocks back Kael unless he Cyber Dashes
## through it with phase invulnerability.

const SIZE := Vector2(10, 80)
const TEX_EMITTER := preload("res://assets/art/props/laser_emitter_sheet.png")

var _t: float = 0.0
var _bot_emitter: Sprite2D
var _top_emitter: Sprite2D


func _ready() -> void:
	collision_layer = 128   # hazards (layer 8)
	collision_mask = 4      # player (layer 3)
	var s := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = SIZE
	s.shape = r
	s.position = Vector2(0, -SIZE.y * 0.5)
	add_child(s)

	_bot_emitter = Sprite2D.new()
	_bot_emitter.texture = TEX_EMITTER
	_bot_emitter.hframes = 4
	_bot_emitter.position = Vector2(0, -4)
	add_child(_bot_emitter)

	_top_emitter = Sprite2D.new()
	_top_emitter.texture = TEX_EMITTER
	_top_emitter.hframes = 4
	_top_emitter.flip_v = true
	_top_emitter.position = Vector2(0, -SIZE.y + 4)
	add_child(_top_emitter)

	body_entered.connect(_on_body)


func _on_body(body: Node) -> void:
	var p := body as Player
	if p == null or p.is_phase_dashing():
		return
	var hb := HitboxComponent.new()
	hb.damage = 1
	hb.knockback = 140.0
	hb.global_position = global_position
	p.hurtbox.receive_hit(hb)
	hb.free()


func _process(delta: float) -> void:
	_t += delta
	var f := int(_t * 8.0) % 4
	_bot_emitter.frame = f
	_top_emitter.frame = (f + 2) % 4
	queue_redraw()


func _draw() -> void:
	var y_top := -SIZE.y + 8.0
	var y_bot := -8.0
	var span := y_bot - y_top
	var pulse := 0.78 + 0.22 * sin(_t * 24.0)
	# Outer crimson energy glow halo
	draw_rect(Rect2(-6, y_top, 12, span), Color(1.0, 0.16, 0.30, 0.18 * pulse))
	draw_rect(Rect2(-3, y_top, 6, span), Color(1.0, 0.23, 0.36, 0.36 * pulse))
	# Dual outer laser rails + white-hot core
	draw_line(Vector2(-2.5, y_top), Vector2(-2.5, y_bot), Color(1.0, 0.25, 0.38, 0.95), 1.0)
	draw_line(Vector2(2.5, y_top), Vector2(2.5, y_bot), Color(1.0, 0.25, 0.38, 0.95), 1.0)
	draw_line(Vector2(0, y_top), Vector2(0, y_bot), Color(1.0, 0.90, 0.94, pulse), 1.5)
	# Animated traveling plasma scan nodes along the laser grid
	for i in range(3):
		var frac := fmod(_t * 1.45 + float(i) / 3.0, 1.0)
		var ny := y_bot - frac * span
		draw_line(Vector2(-4, ny), Vector2(4, ny), Color(1.0, 0.75, 0.82, 0.85), 1.0)
		draw_circle(Vector2(0, ny), 2.0, Color(1.0, 0.92, 0.96, 0.9))
	# Emitter lens plasma flares
	draw_circle(Vector2(0, y_top), 3.5 * pulse, Color(1.0, 0.30, 0.45, 0.65))
	draw_circle(Vector2(0, y_bot), 3.5 * pulse, Color(1.0, 0.30, 0.45, 0.65))
	draw_circle(Vector2(0, y_top), 1.5, Color.WHITE)
	draw_circle(Vector2(0, y_bot), 1.5, Color.WHITE)
