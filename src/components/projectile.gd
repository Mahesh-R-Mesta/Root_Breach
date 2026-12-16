class_name Projectile
extends HitboxComponent
## Straight-line energy bolt. Player bolts hit enemies, enemy bolts hit the
## player. Both stop on world geometry.

const LAYER_WORLD := 1
const LAYER_PLAYER := 4
const LAYER_ENEMY := 8
const LAYER_PLAYER_HITBOX := 16
const LAYER_ENEMY_HITBOX := 32

var velocity: Vector2 = Vector2.ZERO
var player_team: bool = true
var life: float = 2.0
var source: Node2D = null
var _color: Color


static func spawn(parent: Node, pos: Vector2, vel: Vector2, dmg: int, from_player: bool, attacker: Node2D = null) -> Projectile:
	var p := Projectile.new()
	p.damage = dmg
	p.velocity = vel
	p.player_team = from_player
	p.source = attacker
	p.position = pos
	parent.add_child(p)
	return p


func _ready() -> void:
	super._ready()
	_color = Color("2AF5FF") if player_team else Color("FF3B5C")
	collision_layer = LAYER_PLAYER_HITBOX if player_team else LAYER_ENEMY_HITBOX
	collision_mask = LAYER_WORLD | (LAYER_ENEMY if player_team else LAYER_PLAYER)
	monitoring = true
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 3.0
	shape.shape = circle
	add_child(shape)
	body_entered.connect(_on_body_entered)
	hit_landed.connect(func(_h: HurtboxComponent) -> void: queue_free())
	z_index = 20


func _physics_process(delta: float) -> void:
	position += velocity * delta
	life -= delta
	if life <= 0.0:
		queue_free()


func _on_body_entered(body: Node) -> void:
	if body is CharacterBody2D:
		return
	queue_free()


func _draw() -> void:
	draw_circle(Vector2.ZERO, 2.5, _color)
	draw_circle(Vector2.ZERO, 1.2, Color.WHITE)
	draw_line(Vector2.ZERO, -velocity.normalized() * 5.0, _color, 1.0)
