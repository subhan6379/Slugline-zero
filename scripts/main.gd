
extends Node2D

@onready var player = $Player

var screen_size := Vector2.ZERO
var touch_actions: Dictionary = {}
var button_rects: Dictionary = {}
var active_actions: Dictionary = {}

var crouch_active := false
var prone_active := false

const BUTTON_SIZE := Vector2(82, 54)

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

    # LEFT SIDE
    add_button(ui, "LEFT", Vector2(25, screen_size.y - 130))
    add_button(ui, "RIGHT", Vector2(115, screen_size.y - 130))
    add_button(ui, "UP", Vector2(70, screen_size.y - 195))
    add_button(ui, "DOWN", Vector2(70, screen_size.y - 65))

    # RIGHT SIDE
    add_button(ui, "FIRE", Vector2(screen_size.x - 100, screen_size.y - 145))
    add_button(ui, "JUMP", Vector2(screen_size.x - 100, screen_size.y - 75))
    add_button(ui, "BOMB", Vector2(screen_size.x - 190, screen_size.y - 145))
    add_button(ui, "CROUCH", Vector2(screen_size.x - 280, screen_size.y - 75))
    add_button(ui, "PRONE", Vector2(screen_size.x - 190, screen_size.y - 75))

func add_button(parent: Control, label: String, pos: Vector2) -> void:
    var button := Button.new()
    button.text = label
    button.position = pos
    button.size = BUTTON_SIZE
    button.focus_mode = Control.FOCUS_NONE
    button.mouse_filter = Control.MOUSE_FILTER_IGNORE
    button.add_theme_font_size_override("font_size", 15)
    button.modulate = Color(0.75, 0.85, 1.0, 0.85)
    parent.add_child(button)

    button_rects[label] = Rect2(pos, BUTTON_SIZE)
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

    var still_pressed := touch_actions.values().has(action)

    if not still_pressed:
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

    # FIRE
    player.set_fire_pressed(active_actions["FIRE"])

    # JUMP AND BOMB
    if action == "JUMP" and pressed:
        player.trigger_jump()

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
