extends Node2D

@export var star_count: int = 120
@export var speed: float = 120.0

var _stars: Array[Vector2] = []
var _sizes: Array[float] = []
var _w := 960.0
var _h := 540.0

func _ready() -> void:
	randomize()
	_w = ProjectSettings.get_setting("display/window/size/viewport_width")
	_h = ProjectSettings.get_setting("display/window/size/viewport_height")
	_stars.clear()
	_sizes.clear()
	for i in star_count:
		_stars.append(Vector2(randi_range(0, int(_w)), randi_range(0, int(_h))))
		_sizes.append(randf_range(1.0, 2.4))

func _process(delta: float) -> void:
	for i in _stars.size():
		var p := _stars[i]
		p.y += speed * (0.6 + _sizes[i]) * delta
		if p.y > _h + 10:
			p.y = -10
			p.x = randi_range(0, int(_w))
		_stars[i] = p
	queue_redraw()

func _draw() -> void:
	for i in _stars.size():
		draw_circle(_stars[i], _sizes[i], Color(1, 1, 1, 0.75))
