extends CharacterBody2D

@export var speed: float = 155.0
@export var patrol_distance: float = 210.0
@export var chase_range: float = 480.0
@export var hp: int = 75

var gravity: float = ProjectSettings.get_setting("physics/2d/default_gravity")
var start_x: float = 0.0
var dir: int = -1

@onready var visual: Node2D = $Visual

func _ready() -> void:
	add_to_group("enemies")
	start_x = global_position.x

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y += gravity * delta

	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player != null and absf(player.global_position.x - global_position.x) <= chase_range:
		var distance_to_player := player.global_position.x - global_position.x
		dir = 1 if distance_to_player > 0.0 else -1
		velocity.x = 0.0 if absf(distance_to_player) < 52.0 else float(dir) * speed
	else:
		if global_position.x <= start_x - patrol_distance:
			dir = 1
		elif global_position.x >= start_x + patrol_distance:
			dir = -1
		velocity.x = float(dir) * speed

	visual.scale.x = -float(dir)
	move_and_slide()

	var half_width := 20.0
	global_position.x = clampf(global_position.x, half_width, 3840.0 - half_width)

func take_damage(amount: int) -> void:
	hp -= amount
	modulate = Color(1.0, 0.35, 0.35)
	await get_tree().create_timer(0.08).timeout
	if is_inside_tree():
		modulate = Color(1.0, 1.0, 1.0)
	if hp <= 0:
		queue_free()
