extends CanvasLayer

func _on_home_pressed() -> void:
	get_tree().change_scene_to_file("res://scene/globals/main_scene.tscn")

func _on_open_all_pressed() -> void:
	LevelManager.level_unlocked = LevelManager.max_level
	get_tree().reload_current_scene.call_deferred()

func _on_lock_all_pressed() -> void:
	LevelManager.level_unlocked = 1
	get_tree().reload_current_scene.call_deferred()
