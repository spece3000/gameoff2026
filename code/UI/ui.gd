extends CanvasLayer

@onready var pause_menu = $MarginContainer/VBoxContainer/CenterContainer/pause_menu
@onready var win_menu = $MarginContainer/VBoxContainer/CenterContainer/win_menu
@onready var lost_menu = $MarginContainer/VBoxContainer/CenterContainer/lost_menu

func _ready() -> void:
	Events.quantity_victory_text.connect(change_text)
	Events.lost.connect(open_lost_menu)
	Events.final_win.connect(open_win_menu)

func _on_pause_pressed() -> void:
	pause_menu.visible = true
	Events.open_menu.emit(true)

func _on_play_pressed() -> void:
	pause_menu.visible = false
	Events.open_menu.emit(false)

func change_text(quantity):
	$MarginContainer/VBoxContainer/HBoxContainer/Label.text = str(quantity) + " to win"

func _on_restart_pressed() -> void:
	get_tree().reload_current_scene.call_deferred()

func _on_home_pressed() -> void:
	get_tree().change_scene_to_file("res://scene/globals/main_scene.tscn")

func open_win_menu():
	win_menu.visible = true
	LevelManager.current_level += 1
	LevelManager.unlock_level(LevelManager.current_level)

func open_lost_menu():
	lost_menu.visible = true


func _on_next_level_pressed() -> void:
	var level_to_load: String = LevelManager.load_level(LevelManager.current_level)
	if level_to_load == "":
		return
	get_tree().call_deferred("change_scene_to_file", level_to_load)
