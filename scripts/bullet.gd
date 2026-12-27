extends Area2D

@export var speed: float = 720.0
@export var damage: int = 25
@export var lifetime: float = 1.6

var direction: int = 1

func setup(dir: int) -> void:
	direction = 1 if dir >= 0 else -1
	scale.x = direction

func _ready() -> void:
	await get_tree().create_timer(lifetime).timeout
	queue_free()

func _physics_process(delta: float) -> void:
	position.x += speed * direction * delta

func _on_area_entered(area: Area2D) -> void:
	if area.has_method("take_damage"):
		area.take_damage(damage)
		queue_free()

func _on_body_entered(body: Node) -> void:
	if body.has_method("take_damage"):
		body.take_damage(damage)
		queue_free()
	elif body is StaticBody2D or body is TileMapLayer:
		queue_free()
