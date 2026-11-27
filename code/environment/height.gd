extends Area2D

@export var how : float = 0.0
@onready var anim = $AnimatedSprite2D
var active := true

func _on_body_entered(body: Node2D) -> void:
	if active and body.scale == Vector2(0.5, 0.5):
		Events.heigh_entered.emit(how, body.player_id)
		anim.play("inactive")
		active = false
