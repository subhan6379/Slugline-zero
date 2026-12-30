
extends Node2D

@onready var player = $Player

var crouch_active := false
var prone_active := false

func _ready() -> void:
    create_mobile_controls()

func create_mobile_controls() -> void:
    var layer := CanvasLayer.new()
    add_child(layer)

    var ui := Control.new()
    ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    layer.add_child(ui)

    var screen_size := get_viewport_rect().size

    # LEFT
    var left_button = add_button(
        ui, "LEFT", Vector2(25, screen_size.y - 145)
    )
    left_button.button_down.connect(func():
        player.set_touch_move(-1.0)
    )
    left_button.button_up.connect(func():
        player.set_touch_move(0.0)
    )

    # RIGHT
    var right_button = add_button(
        ui, "RIGHT", Vector2(115, screen_size.y - 145)
    )
    right_button.button_down.connect(func():
        player.set_touch_move(1.0)
    )
    right_button.button_up.connect(func():
        player.set_touch_move(0.0)
    )

    # UP
    var up_button = add_button(
        ui, "UP", Vector2(70, screen_size.y - 205)
    )
    up_button.button_down.connect(func():
        player.set_touch_aim(Vector2(0, -1))
    )
    up_button.button_up.connect(func():
        player.set_touch_aim(Vector2.ZERO)
    )

    # DOWN
    var down_button = add_button(
        ui, "DOWN", Vector2(70, screen_size.y - 85)
    )
    down_button.button_down.connect(func():
        player.set_touch_aim(Vector2(0, 1))
    )
    down_button.button_up.connect(func():
        player.set_touch_aim(Vector2.ZERO)
    )

    # FIRE
    var fire_button = add_button(
        ui, "FIRE", Vector2(screen_size.x - 105, screen_size.y - 150)
    )
    fire_button.button_down.connect(func():
        player.set_fire_pressed(true)
    )
    fire_button.button_up.connect(func():
        player.set_fire_pressed(false)
    )

    # JUMP
    add_button(
        ui, "JUMP", Vector2(screen_size.x - 105, screen_size.y - 85)
    ).pressed.connect(func():
        player.trigger_jump()
    )

    # BOMB
    add_button(
        ui, "BOMB", Vector2(screen_size.x - 195, screen_size.y - 150)
    ).pressed.connect(func():
        player.throw_bomb()
    )

    # CROUCH
    add_button(
        ui, "CROUCH", Vector2(screen_size.x - 285, screen_size.y - 85)
    ).pressed.connect(func():
        crouch_active = not crouch_active
        prone_active = false
        player.set_crouch(crouch_active)
        player.set_prone(false)
    )

    # PRONE
    add_button(
        ui, "PRONE", Vector2(screen_size.x - 195, screen_size.y - 85)
    ).pressed.connect(func():
        prone_active = not prone_active
        crouch_active = false
        player.set_prone(prone_active)
        player.set_crouch(false)
    )

func add_button(
    parent: Control,
    label: String,
    button_position: Vector2
) -> Button:

    var button := Button.new()
    button.text = label
    button.position = button_position
    button.size = Vector2(80, 50)
    button.add_theme_font_size_override("font_size", 15)
    button.focus_mode = Control.FOCUS_NONE
    button.mouse_filter = Control.MOUSE_FILTER_STOP
    parent.add_child(button)

    return button
