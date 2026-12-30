
extends Node2D

@onready var player = $Player

var screen_size := Vector2.ZERO
var touch_actions: Dictionary = {}
var button_rects: Dictionary = {}
var active_actions: Dictionary = {}

const MOVE_SIZE := Vector2(92, 62)
const ACTION_SIZE := Vector2(96, 64)
const FIRE_SIZE := Vector2(112, 76)

func _ready() -> void:
    screen_size = get_viewport_rect().size
    create_mobile_controls()

func create_mobile_controls() -> void:
    var layer := CanvasLayer.new()
    layer.layer = 10
    add_child(layer)

    var ui := Control.new()
    ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
    layer.add_child(ui)

    add_button(ui, "LEFT", Vector2(25, screen_size.y - 135), MOVE_SIZE)
    add_button(ui, "RIGHT", Vector2(125, screen_size.y - 135), MOVE_SIZE)
    add_button(ui, "UP", Vector2(75, screen_size.y - 205), MOVE_SIZE)
    add_button(ui, "DOWN", Vector2(75, screen_size.y - 65), MOVE_SIZE)

    add_button(ui, "FIRE", Vector2(screen_size.x - 125, screen_size.y - 165), FIRE_SIZE)
    add_button(ui, "JUMP", Vector2(screen_size.x - 125, screen_size.y - 78), ACTION_SIZE)
    add_button(ui, "BOMB", Vector2(screen_size.x - 235, screen_size.y - 165), ACTION_SIZE)
    add_button(ui, "CROUCH", Vector2(screen_size.x - 345, screen_size.y - 78), ACTION_SIZE)
    add_button(ui, "PRONE", Vector2(screen_size.x - 235, screen_size.y - 78), ACTION_SIZE)

func add_button(parent: Control, label: String, pos: Vector2, button_size: Vector2) -> void:
    var button := Button.new()
    button.text = label
    button.position = pos
    button.size = button_size
    button.focus_mode = Control.FOCUS_NONE
    button.mouse_filter = Control.MOUSE_FILTER_IGNORE
    button.add_theme_font_size_override("font_size", 15)
    button.add_theme_color_override("font_color", Color(0.95, 0.92, 0.78))

    var normal := StyleBoxFlat.new()
    normal.bg_color = Color(0.055, 0.075, 0.075, 0.88)
    normal.border_color = Color(0.68, 0.55, 0.27, 1)
    normal.set_border_width_all(2)
    normal.set_corner_radius_all(10)
    normal.content_margin_left = 5
    normal.content_margin_right = 5

    var pressed := StyleBoxFlat.new()
    pressed.bg_color = Color(0.32, 0.28, 0.14, 0.95)
    pressed.border_color = Color(1.0, 0.78, 0.30, 1)
    pressed.set_border_width_all(3)
    pressed.set_corner_radius_all(10)

    if label == "FIRE":
        normal.bg_color = Color(0.35, 0.07, 0.055, 0.95)
        normal.border_color = Color(0.95, 0.25, 0.15, 1)
        pressed.bg_color = Color(0.75, 0.12, 0.08, 1)

    button.add_theme_stylebox_override("normal", normal)
    button.add_theme_stylebox_override("pressed", pressed)
    button.add_theme_stylebox_override("hover", normal)
    parent.add_child(button)

    button_rects[label] = Rect2(pos, button_size)
    active_actions[label] = false

func _input(event: InputEvent) -> void:
    if event is InputEventScreenTouch:
        if event.pressed:
            press_touch(event.index, event.position)
        else:
            release_touch(event.index)

    elif event is InputEventScreenDrag:
        update_touch_position(event.index, event.position)

func press_touch(index: int, position: Vector2) -> void:
    var action := find_button(position)
    if action == "":
        return

    touch_actions[index] = action
    update_action(action, true)

func release_touch(index: int) -> void:
    if not touch_actions.has(index):
        return

    var action: String = touch_actions[index]
    touch_actions.erase(index)

    if not touch_actions.values().has(action):
        update_action(action, false)

func update_touch_position(index: int, position: Vector2) -> void:
    if not touch_actions.has(index):
        return

    var old_action: String = touch_actions[index]
    var new_action := find_button(position)

    if old_action == new_action:
        return

    release_touch(index)

    if new_action != "":
        press_touch(index, position)

func find_button(position: Vector2) -> String:
    for label in button_rects:
        var rect: Rect2 = button_rects[label]
        if rect.has_point(position):
            return label

    return ""

func update_action(action: String, pressed: bool) -> void:
    active_actions[action] = pressed

    var move_value := 0.0
    if active_actions["LEFT"]:
        move_value -= 1.0
    if active_actions["RIGHT"]:
        move_value += 1.0

    player.set_touch_move(move_value)

    var aim_value := 0.0
    if active_actions["UP"]:
        aim_value -= 1.0
    if active_actions["DOWN"]:
        aim_value += 1.0

    player.set_touch_aim(Vector2(0, aim_value))
    player.set_fire_pressed(active_actions["FIRE"])

    if action == "JUMP" and pressed:
        player.trigger_jump()

    if action == "BOMB" and pressed:
        player.throw_bomb()

    var crouch_active: bool = active_actions["CROUCH"]
    var prone_active: bool = active_actions["PRONE"]

    if crouch_active and prone_active:
        crouch_active = false
        prone_active = false

    player.set_crouch(crouch_active)
    player.set_prone(prone_active)
