extends Area2D

signal killed(points: int)

@export var hp: int = 40
@export var points: int = 2000
@export var entry_speed: float = 140.0
@export var hover_y: float = 120.0

var _entered := false
var _t := 0.0

@onready var shoot_timer: Timer = $ShootTimer
@onready var sprite: Sprite2D = $Sprite

const BOSS_BULLET_SCENE := preload("res://scenes/boss_bullet.tscn")

func _ready() -> void:
	add_to_group("enemy")
	area_entered.connect(_on_area_entered)
	shoot_timer.timeout.connect(_shoot_pattern)
	# Slight random offset so patterns don't feel identical run-to-run
	_t = randf() * 10.0

func _process(delta: float) -> void:
	_t += delta
	if not _entered:
		position.y += entry_speed * delta
		if position.y >= hover_y:
			position.y = hover_y
			_entered = true
			shoot_timer.start()
		return
	# Hover movement (side to side)
	position.x = 500.0 + sin(_t * 0.85) * 240.0

func _shoot_pattern() -> void:
	# Fire a 5-way spread downward
	if position.y < 0 or position.y > 560:
		return
	var root := get_tree().current_scene.get_node("World/EnemyBullets")
	var speeds := [Vector2(-220, 520), Vector2(-110, 560), Vector2(0, 600), Vector2(110, 560), Vector2(220, 520)]
	for v in speeds:
		var b := BOSS_BULLET_SCENE.instantiate()
		b.global_position = global_position + Vector2(0, 40)
		b.velocity = v
		root.add_child(b)

func take_hit() -> void:
	hp -= 1
	# Simple hit flash
	sprite.modulate = Color(1.0, 0.85, 0.35)
	await get_tree().create_timer(0.05).timeout
	if is_instance_valid(sprite):
		sprite.modulate = Color(1,1,1)
	if hp <= 0:
		emit_signal("killed", points)
		queue_free()

func _on_area_entered(_area: Area2D) -> void:
	pass
