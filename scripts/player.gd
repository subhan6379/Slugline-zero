
extends CharacterBody2D

@export var speed: float = 260.0
@export var jump_velocity: float = -480.0
@export var fire_cooldown: float = 0.16
@export var bomb_cooldown: float = 1.5
@export var bullet_scene: PackedScene
@export var grenade_scene: PackedScene

@onready var muzzle: Marker2D = $Muzzle
@onready var sprite: Node2D = $Sprite2D
@onready var prone_visual: Node2D = $ProneVisual
@onready var collision_shape: CollisionShape2D = $CollisionShape2D

var gravity: float = ProjectSettings.get_setting("physics/2d/default_gravity")
var facing: int = 1
var aim_vertical: float = 0.0

var cooldown_timer: float = 0.0
var bomb_timer: float = 0.0
var touch_move_x: float = 0.0
var fire_held: bool = false
var run_phase: float = 0.0

var crouching: bool = false
var prone: bool = false

const STAND_HEIGHT := 60.0
const CROUCH_HEIGHT := 38.0
const PRONE_HEIGHT := 18.0
const WORLD_WIDTH := 3840.0

func _ready() -> void:
    add_to_group("player")
    setup_keyboard_controls()

    if collision_shape.shape is RectangleShape2D:
        collision_shape.shape = collision_shape.shape.duplicate()
    else:
        push_error("Player collision must be RectangleShape2D.")
        return

    update_stance()
    update_aim()

func setup_keyboard_controls() -> void:
    _add_key_action("move_left", [KEY_A, KEY_LEFT])
    _add_key_action("move_right", [KEY_D, KEY_RIGHT])
    _add_key_action("jump", [KEY_W, KEY_UP, KEY_SPACE])
    _add_key_action("shoot", [KEY_F, KEY_ENTER])

func _add_key_action(action: StringName, keycodes: Array) -> void:
    for keycode in keycodes:
        var event := InputEventKey.new()
        event.keycode = keycode
        InputMap.action_add_event(action, event)

func _physics_process(delta: float) -> void:
    cooldown_timer = maxf(0.0, cooldown_timer - delta)
    bomb_timer = maxf(0.0, bomb_timer - delta)

    if not is_on_floor():
        velocity.y += gravity * delta

    var input_x := Input.get_axis("move_left", "move_right")

    if absf(touch_move_x) > 0.1:
        input_x = touch_move_x

    if input_x != 0.0:
        facing = 1 if input_x > 0.0 else -1
        update_sprite_direction()
        update_aim()

    var move_speed := speed

    if crouching:
        move_speed *= 0.5
    elif prone:
        move_speed *= 0.35

    velocity.x = input_x * move_speed

    if Input.is_action_just_pressed("jump"):
        trigger_jump()

    move_and_slide()
    var half_width := (collision_shape.shape as RectangleShape2D).size.x / 2.0
    global_position.x = clampf(global_position.x, half_width, WORLD_WIDTH - half_width)

    run_phase += delta * 14.0
    var stance_offset := (STAND_HEIGHT - (collision_shape.shape as RectangleShape2D).size.y) / 2.0
    sprite.position.y = stance_offset
    if input_x != 0.0 and is_on_floor() and not prone:
        sprite.position.y += roundf(sin(run_phase) * 1.5)

    if fire_held or Input.is_action_pressed("shoot"):
        trigger_fire()

func update_sprite_direction() -> void:
    sprite.scale.x = float(facing)
    prone_visual.scale.x = float(facing)

func set_touch_move(value: float) -> void:
    touch_move_x = clampf(value, -1.0, 1.0)

func set_touch_aim(direction: Vector2) -> void:
    aim_vertical = clampf(direction.y, -1.0, 1.0)
    update_aim()

func set_fire_pressed(value: bool) -> void:
    fire_held = value

func trigger_jump() -> void:
    if is_on_floor() and not prone:
        velocity.y = jump_velocity

func set_crouch(active: bool) -> void:
    if crouching == active:
        return

    crouching = active

    if active:
        prone = false

    update_stance()

func set_prone(active: bool) -> void:
    if prone == active:
        return

    prone = active

    if active:
        crouching = false

    update_stance()

func update_stance() -> void:
    var height := STAND_HEIGHT
    var width := 40.0

    if crouching:
        height = CROUCH_HEIGHT
    elif prone:
        height = PRONE_HEIGHT
        width = 60.0

    var player_shape := collision_shape.shape as RectangleShape2D
    player_shape.size = Vector2(width, height)

    var offset := (STAND_HEIGHT - height) / 2.0

    collision_shape.position.y = offset
    sprite.visible = not prone
    sprite.position.y = offset
    sprite.scale = Vector2(float(facing), height / STAND_HEIGHT)
    prone_visual.visible = prone
    prone_visual.scale.x = float(facing)

    update_aim()

func update_aim() -> void:
    if prone:
        muzzle.position.x = 38.0 * float(facing)
        muzzle.position.y = 14.0
    elif absf(aim_vertical) > 0.1:
        muzzle.position.x = 10.0 * float(facing)
        muzzle.position.y = -25.0 if aim_vertical < 0.0 else 20.0
    else:
        muzzle.position.x = 28.0 * float(facing)
        muzzle.position.y = -8.0

func get_aim_direction() -> Vector2:
    if absf(aim_vertical) > 0.1:
        return Vector2.UP if aim_vertical < 0.0 else Vector2.DOWN
    return Vector2(float(facing), 0.0)

func trigger_fire() -> void:
    if cooldown_timer > 0.0 or bullet_scene == null:
        return

    cooldown_timer = fire_cooldown

    var bullet = bullet_scene.instantiate()
    get_tree().current_scene.add_child(bullet)
    bullet.global_position = muzzle.global_position

    if bullet.has_method("setup"):
        bullet.setup(get_aim_direction(), self)

    var flash := Polygon2D.new()
    flash.polygon = PackedVector2Array([Vector2(-3, -4), Vector2(5, -7), Vector2(13, 0), Vector2(5, 7), Vector2(-3, 4), Vector2(1, 0)])
    flash.color = Color(1.0, 0.72, 0.22, 0.95)
    flash.position = muzzle.global_position
    flash.rotation = get_aim_direction().angle()
    flash.z_index = 4
    get_tree().current_scene.add_child(flash)

    var flash_tween := flash.create_tween()
    flash_tween.tween_property(flash, "modulate:a", 0.0, 0.07)
    flash_tween.tween_callback(flash.queue_free)

func throw_bomb() -> void:
    if bomb_timer > 0.0 or grenade_scene == null:
        return

    bomb_timer = bomb_cooldown

    var grenade = grenade_scene.instantiate()
    get_tree().current_scene.add_child(grenade)
    grenade.global_position = muzzle.global_position

    if grenade.has_method("setup"):
        grenade.setup(get_aim_direction(), self)
