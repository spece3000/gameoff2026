extends AnimatedSprite2D

func _ready() -> void:
	Events.who_active.connect(erasing_mark)

func erasing_mark(active):
	queue_free()
