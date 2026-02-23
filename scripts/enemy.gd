extends Area2D

signal killed(points: int)

@export var speed: float = 160.0
@export var hp: int = 1
@export var points: int = 100

var _t := 0.0
var _x_amp := 60.0
var _x_freq := 2.2

@onready var shoot_timer: Timer = $ShootTimer

const ENEMY_BULLET_SCENE := preload("res://scenes/enemy_bullet.tscn")

func _ready() -> void:
	add_to_group("enemy")
	area_entered.connect(_on_area_entered)
	shoot_timer.timeout.connect(_shoot)

func _process(delta: float) -> void:
	_t += delta
	position.y += speed * delta
	position.x += sin(_t * _x_freq) * _x_amp * delta

	if position.y > 620:
		queue_free()

func _shoot() -> void:
	# Only shoot if inside screen area
	if position.y < 0 or position.y > 560:
		return
	var b := ENEMY_BULLET_SCENE.instantiate()
	b.global_position = global_position + Vector2(0, 24)
	b.velocity = Vector2(0, 520)
	get_tree().current_scene.get_node("World/EnemyBullets").add_child(b)

func take_hit() -> void:
	hp -= 1
	if hp <= 0:
		emit_signal("killed", points)
		queue_free()

func _on_area_entered(area: Area2D) -> void:
	# If player bullet hits this enemy, bullet.gd will call take_hit() already.
	# We also handle direct collision with player (optional).
	pass
