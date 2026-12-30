
extends Node2D

@onready var player: CharacterBody2D = $Player
@onready var camera: Camera2D = $Player/Camera2D
@onready var mountains: Polygon2D = $DistantMountains
@onready var skyline: Polygon2D = $RuinedSkyline

var screen_size := Vector2.ZERO
var touch_actions: Dictionary = {}
var button_rects: Dictionary = {}
var buttons: Dictionary = {}
var active_actions: Dictionary = {}
var hud_status: Label
var progress_bar: ProgressBar

const BUTTON_SIZE := Vector2(102, 74)
const ACTION_SIZE := Vector2(108, 74)
const FIRE_SIZE := Vector2(120, 84)
const LEVEL_LENGTH := 3840.0

var prone_toggled := false

func _ready() -> void:
    get_viewport().size_changed.connect(_layout_controls)
    create_mobile_controls()
    _layout_controls()

func _process(_delta: float) -> void:
    var camera_scroll := maxf(0.0, camera.global_position.x - screen_size.x / 2.0)
    mountains.position.x = camera_scroll * 0.68
    skyline.position.x = camera_scroll * 0.43

    if hud_status == null or progress_bar == null:
        return

    var progress := clampf(player.global_position.x / LEVEL_LENGTH, 0.0, 1.0)
    var hostiles := get_tree().get_nodes_in_group("enemies").size()
    var sector := mini(3, int(player.global_position.x / 1280.0) + 1)
    progress_bar.value = progress * 100.0
    hud_status.text = "SECTOR %02d   |   MISSION %02d%%   |   HOSTILES %02d" % [sector, roundi(progress * 100.0), hostiles]

func create_mobile_controls() -> void:
    var layer := CanvasLayer.new()
    layer.layer = 10
    add_child(layer)

    var ui := Control.new()
    ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
    layer.add_child(ui)

    create_hud(ui)

    for label in ["LEFT", "RIGHT", "UP", "DOWN", "JUMP", "FIRE", "BOMB", "CROUCH", "PRONE"]:
        var button := Button.new()
        button.text = "AIM UP" if label == "UP" else "AIM DOWN" if label == "DOWN" else label
        button.toggle_mode = true
        button.focus_mode = Control.FOCUS_NONE
        button.mouse_filter = Control.MOUSE_FILTER_IGNORE
        button.add_theme_font_size_override("font_size", 15)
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
        elif label == "PRONE":
            normal.bg_color = Color(0.12, 0.20, 0.16, 0.92)
            normal.border_color = Color(0.42, 0.72, 0.47)
            pressed.bg_color = Color(0.16, 0.40, 0.25)

        button.add_theme_stylebox_override("normal", normal)
        button.add_theme_stylebox_override("pressed", pressed)
        button.add_theme_stylebox_override("hover", normal)

        ui.add_child(button)
        buttons[label] = button
        active_actions[label] = false

func create_hud(parent: Control) -> void:
    var panel := Panel.new()
    panel.position = Vector2(22, 18)
    panel.size = Vector2(370, 72)

    var panel_style := StyleBoxFlat.new()
    panel_style.bg_color = Color(0.035, 0.055, 0.065, 0.82)
    panel_style.border_color = Color(0.68, 0.55, 0.27, 0.9)
    panel_style.set_border_width_all(2)
    panel_style.set_corner_radius_all(10)
    panel.add_theme_stylebox_override("panel", panel_style)
    parent.add_child(panel)

    var title := Label.new()
    title.position = Vector2(16, 8)
    title.size = Vector2(335, 24)
    title.text = "SLUGLINE ZERO  /  DUST FRONT"
    title.add_theme_font_size_override("font_size", 16)
    title.add_theme_color_override("font_color", Color(0.96, 0.91, 0.77))
    panel.add_child(title)

    hud_status = Label.new()
    hud_status.position = Vector2(17, 33)
    hud_status.size = Vector2(335, 20)
    hud_status.add_theme_font_size_override("font_size", 12)
    hud_status.add_theme_color_override("font_color", Color(0.91, 0.72, 0.35))
    panel.add_child(hud_status)

    progress_bar = ProgressBar.new()
    progress_bar.position = Vector2(17, 56)
    progress_bar.size = Vector2(335, 7)
    progress_bar.show_percentage = false
    progress_bar.max_value = 100.0
    progress_bar.add_theme_stylebox_override("background", _hud_bar_style(Color(0.12, 0.15, 0.14)))
    progress_bar.add_theme_stylebox_override("fill", _hud_bar_style(Color(0.88, 0.61, 0.22)))
    panel.add_child(progress_bar)

func _hud_bar_style(color: Color) -> StyleBoxFlat:
    var style := StyleBoxFlat.new()
    style.bg_color = color
    style.set_corner_radius_all(4)
    return style

func _layout_controls() -> void:
    screen_size = get_viewport_rect().size

    if buttons.is_empty():
        return

    var margin := 22.0
    var bottom := screen_size.y - 28.0

    _place("LEFT", Vector2(margin, bottom - 150), BUTTON_SIZE)
    _place("RIGHT", Vector2(margin + 112, bottom - 150), BUTTON_SIZE)
    _place("UP", Vector2(margin + 56, bottom - 236), BUTTON_SIZE)
    _place("DOWN", Vector2(margin + 56, bottom - 64), BUTTON_SIZE)

    _place("FIRE", Vector2(screen_size.x - 142, bottom - 178), FIRE_SIZE)
    _place("JUMP", Vector2(screen_size.x - 142, bottom - 82), ACTION_SIZE)
    _place("BOMB", Vector2(screen_size.x - 274, bottom - 178), ACTION_SIZE)
    _place("CROUCH", Vector2(screen_size.x - 406, bottom - 82), ACTION_SIZE)
    _place("PRONE", Vector2(screen_size.x - 274, bottom - 82), ACTION_SIZE)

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

    if action == "PRONE":
        prone_toggled = not prone_toggled
        _refresh_actions()
        return

    if action == "CROUCH":
        prone_toggled = false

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

    if new_action == "PRONE":
        touch_actions.erase(index)
        _refresh_actions()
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
        active_actions[label] = prone_toggled if label == "PRONE" else touch_actions.values().has(label)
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
