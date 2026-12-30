
extends Area2D

@export var speed: float = 720.0
@export var damage: int = 25
@export var lifetime: float = 1.6

var direction := Vector2.RIGHT

func setup(dir: Vector2) -> void:
    direction = dir.normalized()
    rotation = direction.angle()

func _ready() -> void:
    body_entered.connect(_on_body_entered)
    area_entered.connect(_on_area_entered)

    await get_tree().create_timer(lifetime).timeout

    if is_inside_tree():
        queue_free()

func _physics_process(delta: float) -> void:
    global_position += direction * speed * delta

func _on_area_entered(area: Area2D) -> void:
    if area.has_method("take_damage"):
        area.take_damage(damage)
        queue_free()

func _on_body_entered(body: Node2D) -> void:
    if body.has_method("take_damage"):
        body.take_damage(damage)

    queue_free()
