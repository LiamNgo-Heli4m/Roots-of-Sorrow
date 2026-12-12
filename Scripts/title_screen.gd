extends Control

func _ready() -> void:
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	Input.set_custom_mouse_cursor(null)

func _on_start_button_pressed() -> void:
	Global.resetState()
	get_tree().change_scene_to_file("res://Scenes/root.tscn")

func _on_quit_button_pressed() -> void:
	get_tree().quit()
