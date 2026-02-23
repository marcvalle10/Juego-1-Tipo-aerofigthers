extends Control

@onready var ship_label: Label = $Center/VBox/ShipLabel
@onready var ship0: Button = $Center/VBox/ShipButtons/Ship0
@onready var ship1: Button = $Center/VBox/ShipButtons/Ship1
@onready var start_btn: Button = $Center/VBox/Start

const SHIP_TEXT := [
	"Nave seleccionada: Falcon (balanceada)",
	"Nave seleccionada: Wasp (rápida, dispara más)"
]

func _ready() -> void:
	ship0.pressed.connect(func(): _select_ship(0))
	ship1.pressed.connect(func(): _select_ship(1))
	start_btn.pressed.connect(_start)
	_select_ship(0)

func _select_ship(id: int) -> void:
	GameState.selected_ship_id = id
	ship0.button_pressed = (id == 0)
	ship1.button_pressed = (id == 1)
	ship_label.text = SHIP_TEXT[id]

func _start() -> void:
	GameState.reset_run()
	get_tree().change_scene_to_file("res://scenes/game.tscn")

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("shoot"):
		_start()
