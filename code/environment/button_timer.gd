extends Area2D

@onready var anim = $AnimatedSprite2D
@onready var text_timer = $Label
@onready var audio = $AudioStreamPlayer2D
@export var id_button := 1
@export var time := 10

var is_active := false 

func _ready() -> void:
	text_timer.text = str(time)

func _on_body_entered(body: Node2D) -> void:
	if is_active:
		return 
	is_active = true
	anim.play("push")
	if Globals.music_on:
		audio.play()
	Events.button_push.emit(id_button)
	var time_left = time
	while time_left > 0:
		text_timer.text = str(time_left)
		await get_tree().create_timer(1.0).timeout
		time_left -= 1 
	text_timer.text = "0"
	anim.play("default")
	audio.stop()
	Events.button_not_push.emit(id_button)
	text_timer.text = str(time)
	await get_tree().create_timer(1).timeout
	is_active = false
