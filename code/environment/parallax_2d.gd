extends Parallax2D

@onready var autoscroll_speed = autoscroll

func _process(_delta):
	var player = get_tree().get_first_node_in_group("hero_manager")
	if is_instance_valid(player):
		autoscroll = Vector2.ZERO
	else:
		autoscroll = autoscroll_speed

func position_standart():
	position = Vector2(553.0, 353.0)
