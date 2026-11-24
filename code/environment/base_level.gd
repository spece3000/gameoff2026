extends Node2D

@onready var camera = $Camera2D

func _ready() -> void:
	Events.all_win.connect(camera_change)
	
func camera_change():
	camera.enabled = true
