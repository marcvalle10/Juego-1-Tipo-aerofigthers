extends Node2D

@onready var spawner: Timer = $Spawner
@onready var enemies_root: Node2D = $World/Enemies
@onready var hud_score: Label = $HUD/HUDRoot/TopBar/Score
@onready var hud_lives: Label = $HUD/HUDRoot/TopBar/Lives
@onready var hud_level: Label = $HUD/HUDRoot/TopBar/Level
@onready var overlay_panel: Panel = $HUD/HUDRoot/CenterOverlay/OverlayPanel
@onready var overlay_title: Label = $HUD/HUDRoot/CenterOverlay/OverlayPanel/OverlayVBox/OverlayTitle
@onready var overlay_text: Label = $HUD/HUDRoot/CenterOverlay/OverlayPanel/OverlayVBox/OverlayText
@onready var player_spawn: Marker2D = $World/PlayerSpawn

const PLAYER_SCENE := preload("res://scenes/player.tscn")
const ENEMY_SCENE := preload("res://scenes/enemy.tscn")
const ENEMY_TANK_SCENE := preload("res://scenes/enemy_tank.tscn")
const BOSS_SCENE := preload("res://scenes/boss.tscn")

var player: Node2D
var _elapsed := 0.0
var _paused := false
var _game_over := false

var _boss_spawned := false
var _boss_alive := false

func _ready() -> void:
	_spawn_player()
	_update_hud()
	spawner.timeout.connect(_spawn_enemy)

func _process(delta: float) -> void:
	if _paused or _game_over:
		return
	_elapsed += delta

	# Simple difficulty ramp
	if _elapsed > 20.0 and GameState.level == 1:
		GameState.level = 2
		spawner.wait_time = 0.85
		_update_hud()
	elif _elapsed > 45.0 and GameState.level == 2:
		GameState.level = 3
		spawner.wait_time = 0.70
		_update_hud()

	# Boss: appears around 65s (stops normal spawns while alive)
	if _elapsed > 65.0 and (not _boss_spawned) and (not _boss_alive):
		_spawn_boss()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		if _game_over:
			return
		_toggle_pause()
	if overlay_panel.visible:
		if event.is_action_pressed("ui_accept"):
			_restart()
		elif event.is_action_pressed("ui_cancel") or (event is InputEventKey and event.pressed and event.keycode == KEY_BACKSPACE):
			get_tree().change_scene_to_file("res://scenes/menu.tscn")

func _toggle_pause() -> void:
	_paused = not _paused
	overlay_panel.visible = _paused
	overlay_title.text = "PAUSA"
	overlay_text.text = "Esc = reanudar\nEnter = reiniciar\nBackspace = menú"

func _spawn_player() -> void:
	player = PLAYER_SCENE.instantiate()
	player.global_position = player_spawn.global_position
	$World.add_child(player)
	player.hit.connect(_on_player_hit)

func _respawn_player() -> void:
	if is_instance_valid(player):
		player.global_position = player_spawn.global_position

func _spawn_enemy() -> void:
	if _paused or _game_over or _boss_alive:
		return

	# Variety: sometimes spawn a more resistant enemy
	var use_tank := false
	if GameState.level >= 2:
		var chance := 0.18 if GameState.level == 2 else 0.28
		use_tank = randf() < chance

	var e := (ENEMY_TANK_SCENE if use_tank else ENEMY_SCENE).instantiate()
	var x := randf_range(80.0, 880.0)
	e.position = Vector2(x, -40)

	# scale difficulty for normal enemies (tank already has higher HP)
	if (not use_tank) and GameState.level >= 2:
		e.speed = 200.0
		e.points = 150
	if (not use_tank) and GameState.level >= 3:
		e.hp = 2
		e.points = 250
		e.get_node("Sprite").modulate = Color(1.0, 0.25, 0.75)

	enemies_root.add_child(e)
	e.killed.connect(_on_enemy_killed)

func _spawn_boss() -> void:
	_boss_alive = true
	_boss_spawned = true
	spawner.stop()

	# Clear small enemies so boss fight is readable
	for n in $World/Enemies.get_children():
		n.queue_free()

	var boss := BOSS_SCENE.instantiate()
	boss.position = Vector2(500, -120)
	enemies_root.add_child(boss)
	boss.killed.connect(_on_boss_killed)

	# Quick message (non-blocking)
	_update_hud()
	_show_center_message("WARNING", "BOSS ENTRANDO")

func _on_enemy_killed(points: int) -> void:
	GameState.score += points
	_update_hud()

func _on_boss_killed(points: int) -> void:
	GameState.score += points
	_boss_alive = false
	_update_hud()
	_show_center_message("BOSS", "DERROTADO (+%d)" % points)
	# Resume spawns with a slightly higher pace
	spawner.wait_time = minf(spawner.wait_time, 0.65)
	spawner.start()

func _show_center_message(title: String, text: String) -> void:
	# Don't override pause/game-over overlay
	if _paused or _game_over:
		return
	overlay_panel.visible = true
	overlay_title.text = title
	overlay_text.text = text
	await get_tree().create_timer(1.2).timeout
	if (not _paused) and (not _game_over):
		overlay_panel.visible = false

func _on_player_hit() -> void:
	GameState.lives -= 1
	_update_hud()
	if GameState.lives <= 0:
		_game_over_sequence()
		return
	_respawn_player()

func _game_over_sequence() -> void:
	_game_over = true
	overlay_panel.visible = true
	overlay_title.text = "GAME OVER"
	overlay_text.text = "Enter = reiniciar\nBackspace = menú"
	# Clear remaining enemies/bullets for readability
	for n in $World/Enemies.get_children():
		n.queue_free()
	for n in $World/PlayerBullets.get_children():
		n.queue_free()
	for n in $World/EnemyBullets.get_children():
		n.queue_free()

func _restart() -> void:
	GameState.reset_run()
	get_tree().reload_current_scene()

func _update_hud() -> void:
	hud_score.text = "SCORE: %d" % GameState.score
	hud_lives.text = "LIVES: %d" % GameState.lives
	hud_level.text = "LEVEL: %d" % GameState.level
