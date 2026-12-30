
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

    add_button(ui, "LEFT", Vector2(35, 590), func():
        player.set_touch_move(-1.0)
    )

    add_button(ui, "RIGHT", Vector2(145, 590), func():
        player.set_touch_move(1.0)
    )

    add_button(ui, "UP", Vector2(90, 505), func():
        player.set_touch_aim(Vector2(0, -1))
    )

    add_button(ui, "DOWN", Vector2(90, 675), func():
        player.set_touch_aim(Vector2(0, 1))
    )

    add_button(ui, "JUMP", Vector2(1060, 590), func():
        player.trigger_jump()
    )

    var fire_button = add_button(ui, "FIRE", Vector2(1170, 590), func(): pass)
    fire_button.button_down.connect(func():
        player.set_fire_pressed(true)
    )
    fire_button.button_up.connect(func():
        player.set_fire_pressed(false)
    )

    add_button(ui, "BOMB", Vector2(1060, 490), func():
        player.throw_bomb()
    )

    add_button(ui, "CROUCH", Vector2(900, 590), func():
        crouch_active = not crouch_active
        prone_active = false
        player.set_crouch(crouch_active)
        if prone_active:
            player.set_prone(false)
    )

    add_button(ui, "PRONE", Vector2(900, 490), func():
        prone_active = not prone_active
        crouch_active = false
        player.set_prone(prone_active)
        if crouch_active:
            player.set_crouch(false)
    )

func add_button(parent: Control, label: String,
        button_position: Vector2, action: Callable) -> Button:

    var button := Button.new()
    button.text = label
    button.position = button_position
    button.size = Vector2(90, 65)
    button.add_theme_font_size_override("font_size", 17)
    button.focus_mode = Control.FOCUS_NONE
    parent.add_child(button)
    button.pressed.connect(action)

    return button
