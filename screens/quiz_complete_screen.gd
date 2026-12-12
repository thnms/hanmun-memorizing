extends Node2D

var _selection_screen = load("uid://dcco4oojvbp64")

func _on_return_button_pressed() -> void:
	get_tree().change_scene_to_packed(_selection_screen)
