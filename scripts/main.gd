
extends Node2D

@onready var player: CharacterBody2D = $Player

var screen_size := Vector2.ZERO
var touch_actions: Dictionary = {}
var button_rects: Dictionary = {}
var buttons: Dictionary = {}
var active_actions: Dictionary = {}

const BUTTON_SIZE := Vector2(82, 58)
const ACTION_SIZE := Vector2(88, 58)
const FIRE_SIZE := Vector2(100, 68)

func _ready() -> void:
    get_viewport().size_changed.connect(_layout_controls)
    create_mobile_controls()
    _layout_controls()

func create_mobile_controls() -> void:
    var layer := CanvasLayer.new()
    layer.layer = 10
    add_child(layer)

    var ui := Control.new()
    ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
    layer.add_child(ui)

    for label in ["LEFT", "RIGHT", "UP", "DOWN", "JUMP", "FIRE", "BOMB", "CROUCH", "PRONE"]:
        var button := Button.new()
        button.text = label
        button.toggle_mode = true
        button.focus_mode = Control.FOCUS_NONE
        button.mouse_filter = Control.MOUSE_FILTER_IGNORE
        button.add_theme_font_size_override("font_size", 13)
        button.add_theme_color_override("font_color", Color(0.95, 0.92, 0.78))

        var normal := StyleBoxFlat.new()
        normal.bg_color = Color(0.055, 0.075, 0.075, 0.88)
        normal.border_color = Color(0.68, 0.55, 0.27)
        normal.set_border_width_all(2)
        normal.set_corner_radius_all(10)

        var pressed := StyleBoxFlat.new()
        pressed.bg_color = Color(0.38, 0.30, 0.12, 1)
        pressed.border_color = Color(1.0, 0.78, 0.30)
        pressed.set_border_width_all(3)
        pressed.set_corner_radius_all(10)

        if label == "FIRE":
            normal.bg_color = Color(0.35, 0.07, 0.055, 0.95)
            normal.border_color = Color(0.95, 0.25, 0.15)
            pressed.bg_color = Color(0.75, 0.12, 0.08)

        button.add_theme_stylebox_override("normal", normal)
        button.add_theme_stylebox_override("pressed", pressed)
        button.add_theme_stylebox_override("hover", normal)

        ui.add_child(button)
        buttons[label] = button
        active_actions[label] = false

func _layout_controls() -> void:
    screen_size = get_viewport_rect().size

    if buttons.is_empty():
        return

    var margin := 18.0
    var bottom := screen_size.y - 22.0

    _place("LEFT", Vector2(margin, bottom - 125), BUTTON_SIZE)
    _place("RIGHT", Vector2(margin + 92, bottom - 125), BUTTON_SIZE)
    _place("UP", Vector2(margin + 46, bottom - 190), BUTTON_SIZE)
    _place("DOWN", Vector2(margin + 46, bottom - 60), BUTTON_SIZE)

    _place("FIRE", Vector2(screen_size.x - 112, bottom - 145), FIRE_SIZE)
    _place("JUMP", Vector2(screen_size.x - 105, bottom - 65), ACTION_SIZE)
    _place("BOMB", Vector2(screen_size.x - 215, bottom - 145), ACTION_SIZE)
    _place("CROUCH", Vector2(screen_size.x - 310, bottom - 65), ACTION_SIZE)
    _place("PRONE", Vector2(screen_size.x - 215, bottom - 65), ACTION_SIZE)

func _place(label: String, pos: Vector2, size: Vector2) -> void:
    var button: Button = buttons[label]
    button.position = pos
    button.size = size
    button_rects[label] = Rect2(pos, size)

func _input(event: InputEvent) -> void:
    if event is InputEventScreenTouch:
        if event.pressed:
            _press_touch(event.index, event.position)
        else:
            _release_touch(event.index)

    elif event is InputEventScreenDrag:
        _move_touch(event.index, event.position)

func _press_touch(index: int, pos: Vector2) -> void:
    var action := _find_button(pos)
    if action == "":
        return

    touch_actions[index] = action
    _refresh_actions()

func _release_touch(index: int) -> void:
    if not touch_actions.has(index):
        return

    touch_actions.erase(index)
    _refresh_actions()

func _move_touch(index: int, pos: Vector2) -> void:
    if not touch_actions.has(index):
        return

    var new_action := _find_button(pos)

    if touch_actions[index] == new_action:
        return

    if new_action == "":
        touch_actions.erase(index)
    else:
        touch_actions[index] = new_action

    _refresh_actions()

func _find_button(pos: Vector2) -> String:
    for label in button_rects:
        if button_rects[label].has_point(pos):
            return label
    return ""

func _refresh_actions() -> void:
    for label in active_actions:
        active_actions[label] = touch_actions.values().has(label)
        buttons[label].button_pressed = active_actions[label]

    var left := bool(active_actions["LEFT"])
    var right := bool(active_actions["RIGHT"])
    var up := bool(active_actions["UP"])
    var down := bool(active_actions["DOWN"])

    player.set_touch_move(float(right) - float(left))
    player.set_touch_aim(Vector2(0, float(down) - float(up)))
    player.set_fire_pressed(active_actions["FIRE"])

    player.set_crouch(active_actions["CROUCH"] and not active_actions["PRONE"])
    player.set_prone(active_actions["PRONE"] and not active_actions["CROUCH"])

    if active_actions["JUMP"] and not previous_actions["JUMP"]:
        player.trigger_jump()

    if active_actions["BOMB"] and not previous_actions["BOMB"]:
        player.throw_bomb()

    previous_actions.clear()
    for label in active_actions:
        previous_actions[label] = active_actions[label]

var previous_actions: Dictionary = {
    "JUMP": false,
    "BOMB": false
}
