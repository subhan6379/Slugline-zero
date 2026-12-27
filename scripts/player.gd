extends CharacterBody2D

@export var speed: float = 260.0
@export var jump_velocity: float = -480.0
@export var fire_cooldown: float = 0.16

@export var bullet_scene: PackedScene
@onready var muzzle: Marker2D = $Muzzle
@onready var sprite: Node2D = $Sprite2D

var gravity: float = ProjectSettings.get_setting("physics/2d/default_gravity")
var facing: int = 1
var cooldown_timer: float = 0.0
var touch_move_x: float = 0.0

func _physics_process(delta: float) -> void:
	cooldown_timer = max(0.0, cooldown_timer - delta)

	if not is_on_floor():
		velocity.y += gravity * delta

	var input_x := Input.get_axis("move_left", "move_right")
	if abs(touch_move_x) > 0.1:
		input_x = touch_move_x

	if input_x != 0:
		facing = 1 if input_x > 0 else -1
		sprite.scale.x = facing
		muzzle.position.x = abs(muzzle.position.x) * facing

	velocity.x = input_x * speed

	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_velocity

	move_and_slide()

	if Input.is_action_pressed("shoot"):
		trigger_fire()

func trigger_jump() -> void:
	if is_on_floor():
		velocity.y = jump_velocity

func trigger_fire() -> void:
	if cooldown_timer > 0.0 or bullet_scene == null:
		return
	cooldown_timer = fire_cooldown
	var bullet := bullet_scene.instantiate()
	get_tree().current_scene.add_child(bullet)
	bullet.global_position = muzzle.global_position
	if bullet.has_method("setup"):
		bullet.setup(facing)
