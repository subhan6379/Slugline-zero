
extends Node2D

@onready var player = $Player

var screen_size := Vector2.ZERO
var touch_actions: Dictionary = {}
var button_rects: Dictionary = {}
var button_nodes: Dictionary = {}
var active_actions: Dictionary = {}

var crouch_active := false
var prone_active := false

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

    # LEFT MOVEMENT CONTROLS
    add_button(ui, "LEFT", Vector2(26, screen_size.y - 136), MOVE_SIZE)
    add_button(ui, "RIGHT", Vector2(126, screen_size.y - 136), MOVE_SIZE)
    add_button(ui, "UP", Vector2(76, screen_size.y - 206), MOVE_SIZE)
    add_button(ui, "DOWN", Vector2(76, screen_size.y - 66), MOVE_SIZE)

    # RIGHT ACTION CONTROLS
    add_button(ui, "FIRE", Vector2(screen_size.x - 128, screen_size.y - 165), FIRE_SIZE)
    add_button(ui, "JUMP", Vector2(screen_size.x - 128, screen_size.y - 80), ACTION_SIZE)
    add_button(ui, "BOMB", Vector2(screen_size.x - 236, screen_size.y - 165), ACTION_SIZE)
    add_button(ui, "CROUCH", Vector2(screen_size.x - 340, screen_size.y - 90), ACTION_SIZE)
    add_button(ui, "PRONE", Vector2(screen_size.x - 236, screen_size.y - 90), ACTION_SIZE)

func create_button_style(pressed: bool, action: String) -> StyleBoxFlat:
    var style := StyleBoxFlat.new()

    style.set_corner_radius_all(14)
    style.set_border_width_all(2)
    style.shadow_size = 5
    style.shadow_offset = Vector2(0, 3)

    if pressed:
        style.bg_color = Color(0.55, 0.35, 0.10, 0.98)
        style.border_color = Color(1.0, 0.82, 0.35, 1.0)
    else:
        style.bg_color = Color(0.025, 0.065, 0.075, 0.88)
        style.border_color = Color(0.72, 0.58, 0.28, 0.95)

    if action == "FIRE":
        if pressed:
            style.bg_color = Color(0.75, 0.12, 0.07, 1.0)
        else:
            style.bg_color = Color(0.28, 0.055, 0.045, 0.95)
            style.border_color = Color(0.95, 0.35, 0.20, 1.0)

    return style

func add_button(parent: Control, label: String, pos: Vector2, button_size: Vector2) -> void:
    var button := Button.new()

    button.text = label
    button.position = pos
    button.size = button_size
    button.focus_mode = Control.FOCUS_NONE
    button.mouse_filter = Control.MOUSE_FILTER_IGNORE
    button.toggle_mode = true

    button.add_theme_font_size_override("font_size", 17 if label == "FIRE" else 14)
    button.add_theme_color_override("font_color", Color(0.95, 0.93, 0.82, 1))
    button.add_theme_color_override("font_pressed_color", Color(1, 1, 1, 1))

    button.add_theme_stylebox_override("normal", create_button_style(false, label))
    button.add_theme_stylebox_override("pressed", create_button_style(true, label))
    button.add_theme_stylebox_override("hover", create_button_style(false, label))
    button.add_theme_stylebox_override("focus", create_button_style(false, label))

    parent.add_child(button)

    button_rects[label] = Rect2(pos, button_size)
    button_nodes[label] = button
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

    if button_nodes.has(action):
        button_nodes[action].button_pressed = pressed

    # MOVEMENT
    var move_value := 0.0

    if active_actions["LEFT"]:
        move_value -= 1.0

    if active_actions["RIGHT"]:
        move_value += 1.0

    player.set_touch_move(move_value)

    # AIM
    var aim_value := 0.0

    if active_actions["UP"]:
        aim_value -= 1.0

    if active_actions["DOWN"]:
        aim_value += 1.0

    player.set_touch_aim(Vector2(0, aim_value))

    # CONTINUOUS FIRE
    player.set_fire_pressed(active_actions["FIRE"])

    # JUMP
    if action == "JUMP" and pressed:
        player.trigger_jump()

    # BOMB
    if action == "BOMB" and pressed:
        player.throw_bomb()

    # CROUCH AND PRONE
    crouch_active = active_actions["CROUCH"]
    prone_active = active_actions["PRONE"]

    if crouch_active and prone_active:
        crouch_active = false
        prone_active = false

    player.set_crouch(crouch_active)
    player.set_prone(prone_active)
