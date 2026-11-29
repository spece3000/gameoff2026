extends "res://code/hero/player.gd"

@onready var on_player_side1 = $ShapeCast2D2
@onready var on_player_side2 = $ShapeCast2D3
@onready var on_player_side3 = $ShapeCast2D4
@onready var on_player_side4 = $ShapeCast2D5

func can_jump() -> bool:
	return !on_player_side1.is_colliding() and !on_player_side2.is_colliding() and !on_player_side3.is_colliding() and !on_player_side4.is_colliding()

func can_move() -> bool:
	var casts = [on_player_side1, on_player_side2]
	for cast in casts:
		if cast.is_colliding():
			for i in range(cast.get_collision_count()):
				var collider = cast.get_collider(i)
				if collider:
					if collider.get_collision_layer_value(3) or collider.get_collision_layer_value(6):
						return false 
	return true
