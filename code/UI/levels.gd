extends CanvasLayer

func _ready() -> void:
	LevelMusic.stop()
	if !MenuMusic.playing:
		MenuMusic.play()
	if !Globals.music_on:
		MenuMusic.stop()

func _on_home_pressed() -> void:
	if Globals.music_on:
		ButtonUiSound.play()
	get_tree().change_scene_to_file("res://scene/globals/main_scene.tscn")

func _on_open_all_pressed() -> void:
	if Globals.music_on:
		ButtonUiSound.play()
	LevelManager.level_unlocked = LevelManager.max_level
	LevelManager.save_game() 
	get_tree().reload_current_scene.call_deferred()

func _on_lock_all_pressed() -> void:
	if Globals.music_on:
		ButtonUiSound.play()
	LevelManager.level_unlocked = 1
	LevelManager.current_level = 1 
	LevelManager.save_game()
	get_tree().reload_current_scene.call_deferred()
