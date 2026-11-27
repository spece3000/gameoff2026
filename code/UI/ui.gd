extends CanvasLayer

@onready var pause_menu = $MarginContainer/VBoxContainer/CenterContainer/pause_menu
@onready var win_menu = $MarginContainer/VBoxContainer/CenterContainer/win_menu
@onready var lost_menu = $MarginContainer/VBoxContainer/CenterContainer/lost_menu
@onready var hint_menu = $MarginContainer/VBoxContainer/CenterContainer/hint_menu
@onready var text_hint = $MarginContainer/VBoxContainer/CenterContainer/hint_menu/MarginContainer/Label
@onready var audio_win = $AudioStreamPlayer2D

func _ready() -> void:
	Events.quantity_victory_text.connect(change_text)
	Events.lost.connect(open_lost_menu)
	Events.final_win.connect(open_win_menu)
	

func _on_pause_pressed() -> void:
	if Globals.music_on:
		ButtonUiSound.play()
	pause_menu.visible = true
	Events.open_menu.emit(true)

func _on_play_pressed() -> void:
	if Globals.music_on:
		ButtonUiSound.play()
	pause_menu.visible = false
	Events.open_menu.emit(false)

func change_text(quantity):
	$MarginContainer/VBoxContainer/HBoxContainer/Label.text = str(quantity) + " to win"

func _on_restart_pressed() -> void:
	if Globals.music_on:
		ButtonUiSound.play()
	get_tree().reload_current_scene.call_deferred()

func _on_home_pressed() -> void:
	if Globals.music_on:
		ButtonUiSound.play()
	get_tree().change_scene_to_file("res://scene/globals/main_scene.tscn")

func open_win_menu() -> void:
	if win_menu.visible:
		return
	win_menu.visible = true
	if Globals.music_on:
		audio_win.play()
	var played_level := LevelManager.get_playing_level()
	LevelManager.advance_level_from(played_level)

func open_lost_menu():
	lost_menu.visible = true

func _on_next_level_pressed() -> void:
	if Globals.music_on:
		ButtonUiSound.play()
	var next_level := LevelManager.current_level
	if next_level > LevelManager.max_level:
		get_tree().change_scene_to_file.call_deferred("res://scene/globals/main_scene.tscn")
		return
	var level_to_load: String = LevelManager.load_level(next_level)
	if level_to_load == "" or not FileAccess.file_exists(level_to_load):
		push_warning("Level file not found: %s" % level_to_load)
		get_tree().change_scene_to_file.call_deferred("res://scene/globals/main_scene.tscn")
		return
	get_tree().change_scene_to_file.call_deferred(level_to_load)


func _on_hint_pressed() -> void:
	if Globals.music_on:
		ButtonUiSound.play()
	hint_menu.visible = true


func _on_hint_hide_pressed() -> void:
	if Globals.music_on:
		ButtonUiSound.play()
	hint_menu.visible = false
