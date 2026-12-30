
extends Control

func _ready() -> void:
    var play_button = $PlayButton
    play_button.pressed.connect(_on_play_pressed)

func _on_play_pressed() -> void:
    get_tree().change_scene_to_file("res://scenes/main.tscn")
