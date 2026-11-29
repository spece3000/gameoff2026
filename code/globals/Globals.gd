extends Node

var music_on := true

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.keycode == KEY_F11 and event.pressed and not event.is_echo():
		var current_mode := DisplayServer.window_get_mode()
		
		if current_mode == DisplayServer.WINDOW_MODE_FULLSCREEN or current_mode == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		else:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
