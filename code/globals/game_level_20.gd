extends "res://code/environment/base_level.gd"

@onready var audio = $AudioStreamPlayer
@onready var anim_player = $AnimationPlayer
@onready var player_in_anim = $player

func _ready() -> void:
	LevelMusic.stop()
	if Globals.music_on:
		audio.play();


func _on_play_anim_body_entered(_body: Node2D) -> void:
	Events.change_hint_final.emit()
	anim_player.play("new")
	var hero_now = get_tree().get_nodes_in_group("hero")
	for hero in hero_now:
		hero.queue_free()
	camera.enabled = true
	camera.make_current() 
	player_in_anim.visible = true
	


func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	Events.lost.emit()
