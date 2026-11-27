extends Area2D

@onready var anim = $AnimatedSprite2D
@export var id_button := 1
var bodies_on_button := 0

func _on_body_entered(body: Node2D) -> void:
	bodies_on_button += 1
	if bodies_on_button == 1:
		anim.play("push")
		Events.button_push.emit(id_button)

func _on_body_exited(body: Node2D) -> void:
	bodies_on_button -= 1
	if bodies_on_button <= 0:
		bodies_on_button = 0
		anim.play("default")
		Events.button_not_push.emit(id_button)
