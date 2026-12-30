
extends Control

func _ready() -> void:
    $PlayButton.pressed.connect(_on_play_pressed)

func _on_play_pressed() -> void:
    var result := get_tree().change_scene_to_file("res://scenes/main.tscn")

    if result != OK:
        push_error("Unable to load main game scene.")
