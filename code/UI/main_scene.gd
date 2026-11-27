extends CanvasLayer

@onready var checkbutt = $CenterContainer/VBoxContainer/CenterContainer3/HBoxContainer/CheckButton

func _ready() -> void:
	LevelMusic.stop()
	if !MenuMusic.playing:
		MenuMusic.play()
	if !Globals.music_on:
		MenuMusic.stop()
		checkbutt.button_pressed = true

func _on_quit_pressed() -> void:
	if Globals.music_on:
		ButtonUiSound.play()
	get_tree().quit()

func _on_levels_pressed() -> void:
	if Globals.music_on:
		ButtonUiSound.play()
	get_tree().change_scene_to_file("res://scene/globals/levels.tscn")

func _on_play_pressed() -> void:
	if Globals.music_on:
		ButtonUiSound.play()
	get_tree().call_deferred("change_scene_to_file", LevelManager.load_level(LevelManager.level_unlocked))

func _on_check_button_pressed() -> void:
	Globals.music_on = !Globals.music_on
	if !Globals.music_on:
		MenuMusic.stop()
	else:
		MenuMusic.play()
