extends CharacterBody2D

@export var speed: float = 95.0
@export var patrol_distance: float = 140.0
@export var hp: int = 75

var gravity: float = ProjectSettings.get_setting("physics/2d/default_gravity")
var start_x: float = 0.0
var dir: int = -1

func _ready() -> void:
	start_x = global_position.x

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y += gravity * delta

	velocity.x = dir * speed
	move_and_slide()

	if global_position.x <= start_x - patrol_distance:
		dir = 1
	elif global_position.x >= start_x + patrol_distance:
		dir = -1

func take_damage(amount: int) -> void:
	hp -= amount
	modulate = Color(1.0, 0.35, 0.35)
	await get_tree().create_timer(0.08).timeout
	if is_inside_tree():
		modulate = Color(1.0, 1.0, 1.0)
	if hp <= 0:
		queue_free()
