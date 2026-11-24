extends CanvasLayer

func _on_quit_pressed() -> void:
	get_tree().quit()

func _on_levels_pressed() -> void:
	get_tree().change_scene_to_file("res://scene/globals/levels.tscn")


func _on_play_pressed() -> void:
	get_tree().call_deferred("change_scene_to_file", LevelManager.load_level(LevelManager.level_unlocked))
