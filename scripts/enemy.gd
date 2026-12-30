extends CharacterBody2D

@export var speed: float = 155.0
@export var patrol_distance: float = 210.0
@export var chase_range: float = 480.0
@export var hp: int = 75

var gravity: float = ProjectSettings.get_setting("physics/2d/default_gravity")
var start_x: float = 0.0
var dir: int = -1
var starting_hp: int = 0
var animation_clock: float = 0.0

@onready var visual: Node2D = $Visual

func _ready() -> void:
	add_to_group("enemies")
	start_x = global_position.x
	starting_hp = hp

func _physics_process(delta: float) -> void:
	animation_clock += delta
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
	visual.position.y = roundf(sin(animation_clock * 14.0) * 1.5) if absf(velocity.x) > 0.0 and is_on_floor() else 0.0

	var half_width := 20.0
	global_position.x = clampf(global_position.x, half_width, 3840.0 - half_width)

func _draw() -> void:
	draw_rect(Rect2(-25.0, -49.0, 50.0, 7.0), Color(0.08, 0.09, 0.08), true)
	draw_rect(Rect2(-23.0, -47.0, 46.0, 3.0), Color(0.34, 0.15, 0.12), true)
	var health_ratio := clampf(float(hp) / float(starting_hp), 0.0, 1.0)
	draw_rect(Rect2(-23.0, -47.0, 46.0 * health_ratio, 3.0), Color(0.9, 0.28, 0.16), true)

func take_damage(amount: int) -> void:
	hp -= amount
	queue_redraw()
	modulate = Color(1.0, 0.35, 0.35)
	await get_tree().create_timer(0.08).timeout
	if is_inside_tree():
		modulate = Color(1.0, 1.0, 1.0)
	if hp <= 0:
		queue_free()
