extends Node2D

signal hit
signal died

@export var speed: float = 420.0
@export var fire_rate: float = 0.14

var _cooldown := 0.0
var _invuln := 0.0

@onready var hurtbox: Area2D = $Hurtbox
@onready var sprite: Sprite2D = $Sprite

const BULLET_SCENE := preload("res://scenes/player_bullet.tscn")
const SHIP0 := preload("res://art/kenney/PNG/playerShip1_blue.png")
const SHIP1 := preload("res://art/kenney/PNG/playerShip2_green.png")

func _ready() -> void:
	hurtbox.area_entered.connect(_on_hurtbox_area_entered)
	# Ship tuning based on selection
	if GameState.selected_ship_id == 1:
		speed = 500.0
		fire_rate = 0.10
		sprite.texture = SHIP1
		sprite.modulate = Color(1,1,1)
	else:
		speed = 420.0
		fire_rate = 0.14
		sprite.texture = SHIP0
		sprite.modulate = Color(1,1,1)

func _process(delta: float) -> void:
	_cooldown = maxf(_cooldown - delta, 0.0)
	_invuln = maxf(_invuln - delta, 0.0)
	# Blink during invulnerability
	if _invuln > 0.0:
		sprite.visible = int(floor(Time.get_ticks_msec() / 80.0)) % 2 == 0
	else:
		sprite.visible = true

func _physics_process(delta: float) -> void:
	var dir := Vector2.ZERO
	dir.x = Input.get_action_strength("ui_right") - Input.get_action_strength("ui_left")
	dir.y = Input.get_action_strength("ui_down") - Input.get_action_strength("ui_up")
	if dir.length() > 0.0:
		dir = dir.normalized()
	position += dir * speed * delta

	# Clamp to viewport
	position.x = clampf(position.x, 40.0, 920.0)
	position.y = clampf(position.y, 60.0, 510.0)

	# Shooting: uses InputMap action 'shoot' but also falls back to raw keys
	# (Some keyboard layouts / imports may fail to load custom actions reliably.)
	if Input.is_action_pressed("shoot") or Input.is_key_pressed(KEY_Z) or Input.is_key_pressed(KEY_SPACE):
		_try_shoot()

func _try_shoot() -> void:
	if _cooldown > 0.0:
		return
	_cooldown = fire_rate
	var b := BULLET_SCENE.instantiate()
	b.global_position = global_position + Vector2(0, -30)
	b.velocity = Vector2(0, -950)
	get_tree().current_scene.get_node("World/PlayerBullets").add_child(b)

func take_hit() -> void:
	# Called by bullet.gd when enemy bullet collides
	if _invuln > 0.0:
		return
	_invuln = 1.0
	emit_signal("hit")

func _on_hurtbox_area_entered(area: Area2D) -> void:
	# If player touches an enemy, also count as hit
	if area.get_parent() != null and area.get_parent().is_in_group("enemy"):
		take_hit()
