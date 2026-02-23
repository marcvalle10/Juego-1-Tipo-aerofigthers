extends Node

# Global state for menu -> game, and for HUD.
var selected_ship_id: int = 0
var score: int = 0
var lives: int = 3
var level: int = 1

func reset_run() -> void:
	score = 0
	lives = 3
	level = 1
