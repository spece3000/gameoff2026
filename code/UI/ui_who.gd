extends AnimatedSprite2D

func _ready() -> void:
	Events.who_active.connect(erasing_mark)

func erasing_mark(_active):
	queue_free()
