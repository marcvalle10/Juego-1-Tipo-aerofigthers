extends Area2D

@export var velocity: Vector2 = Vector2(0, -900)
@export var ttl: float = 3.0

func _ready() -> void:
	area_entered.connect(_on_area_entered)
	body_entered.connect(_on_body_entered)

func _process(delta: float) -> void:
	position += velocity * delta
	ttl -= delta
	if ttl <= 0.0:
		queue_free()
		return
	if position.y < -120 or position.y > 760 or position.x < -120 or position.x > 1080:
		queue_free()

func _try_damage(target: Object) -> bool:
	# 1) Try the target itself (Enemy is usually the Area2D root).
	if target != null and target.has_method("take_hit"):
		target.take_hit()
		return true
	# 2) If we hit a child Area2D (e.g., Player/Hurtbox), try its parent.
	if target is Node:
		var p := (target as Node).get_parent()
		if p != null and p.has_method("take_hit"):
			p.take_hit()
			return true
	return false

func _on_area_entered(area: Area2D) -> void:
	if _try_damage(area):
		queue_free()

func _on_body_entered(body: Node) -> void:
	if _try_damage(body):
		queue_free()
