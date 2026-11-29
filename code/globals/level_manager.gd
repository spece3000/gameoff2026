extends Node

var current_level: int = 1
var level_unlocked: int = 1
var max_level: int = 20

const SAVE_PATH := "user://save.cfg"
const SECTION := "progress"

func _ready() -> void:
	load_game()

func get_playing_level() -> int:
	var scene := get_tree().current_scene
	if scene == null:
		return -1
	var file := scene.scene_file_path.get_file().get_basename()
	if not file.begins_with("game_level_"):
		return -1
	var num_str := file.trim_prefix("game_level_")
	if not num_str.is_valid_int():
		return -1
	return num_str.to_int()

func advance_level_from(played_level: int) -> void:
	if played_level <= 0:
		return
	if played_level != current_level:
		return
	current_level += 1
	if current_level > level_unlocked:
		level_unlocked = current_level
	save_game()

func unlock_level(level_to_unlock: int) -> void:
	if level_to_unlock > level_unlocked:
		level_unlocked = level_to_unlock
		save_game()

func load_level(level_to_load: int) -> String:
	if level_to_load < 1 or level_to_load > max_level:
		return "res://scene/levels_environment/levels/game_level_%d.tscn" % max_level
	return "res://scene/levels_environment/levels/game_level_%d.tscn" % level_to_load

func save_game() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value(SECTION, "level_unlocked", level_unlocked)
	cfg.set_value(SECTION, "current_level", current_level)
	var err := cfg.save(SAVE_PATH)
	if err != OK:
		push_error(str(err))

func load_game() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) != OK:
		return
	level_unlocked = cfg.get_value(SECTION, "level_unlocked", 1)
	current_level  = cfg.get_value(SECTION, "current_level", 1)
