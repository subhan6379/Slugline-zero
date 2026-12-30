
extends CharacterBody2D

@export var speed: float = 260.0
@export var jump_velocity: float = -480.0
@export var fire_cooldown: float = 0.16
@export var bullet_scene: PackedScene

@onready var muzzle: Marker2D = $Muzzle
@onready var sprite: Node2D = $Sprite2D
@onready var collision_shape: CollisionShape2D = $CollisionShape2D

var gravity: float = ProjectSettings.get_setting("physics/2d/default_gravity")
var facing: int = 1
var cooldown_timer: float = 0.0
var touch_move_x: float = 0.0
var fire_held: bool = false
var crouching: bool = false
var prone: bool = false

const STAND_HEIGHT = 60.0
const CROUCH_HEIGHT = 38.0
const PRONE_HEIGHT = 18.0

func _ready() -> void:
    collision_shape.shape = collision_shape.shape.duplicate()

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

    var move_speed = speed

    if crouching:
        move_speed *= 0.5
    if prone:
        move_speed = 0.0

    velocity.x = input_x * move_speed

    if Input.is_action_just_pressed("jump") and is_on_floor():
        trigger_jump()

    move_and_slide()

    if fire_held or Input.is_action_pressed("shoot"):
        trigger_fire()

func set_touch_move(value: float) -> void:
    touch_move_x = clampf(value, -1.0, 1.0)

func set_fire_pressed(value: bool) -> void:
    fire_held = value

func trigger_jump() -> void:
    if is_on_floor() and not prone:
        velocity.y = jump_velocity

func set_crouch(active: bool) -> void:
    crouching = active
    if active:
        prone = false
    update_stance()

func set_prone(active: bool) -> void:
    prone = active
    if active:
        crouching = false
    update_stance()

func update_stance() -> void:
    var height = STAND_HEIGHT

    if crouching:
        height = CROUCH_HEIGHT
    elif prone:
        height = PRONE_HEIGHT

    collision_shape.shape.size.y = height
    collision_shape.position.y = (STAND_HEIGHT - height) / 2.0
    sprite.position.y = (STAND_HEIGHT - height) / 2.0
    sprite.scale.y = height / STAND_HEIGHT
    muzzle.position.y = -height / 2.0 + 8.0

func trigger_fire() -> void:
    if cooldown_timer > 0.0 or bullet_scene == null:
        return

    cooldown_timer = fire_cooldown

    var bullet = bullet_scene.instantiate()
    get_tree().current_scene.add_child(bullet)
    bullet.global_position = muzzle.global_position

    if bullet.has_method("setup"):
        bullet.setup(facing)
