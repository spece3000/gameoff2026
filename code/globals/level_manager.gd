extends Node

var current_level: int = 1
var level_unlocked: int = 1
var max_level: int = 6

const SAVE_PATH := "user://save.cfg"
const SECTION := "progress"

func _ready() -> void:
	load_game()

func unlock_level(level_to_unlock: int) -> void:
	if level_to_unlock > level_unlocked:
		level_unlocked = level_to_unlock
		save_game()

func load_level(level_to_load: int) -> String:
	if level_to_load > max_level:
		return ""
	return str("res://scene/levels_environment/levels/game_level_", level_to_load, ".tscn")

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
