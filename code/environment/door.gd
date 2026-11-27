extends AnimatableBody2D

@export var id_door := 1
@export var up_where := -200.0
@export var right_where := 0.0
@export var speed := 100.0
var quantity_button = 0

var is_open := false
var closed_pos: Vector2
var opened_pos: Vector2

func _ready() -> void:
	closed_pos = position
	opened_pos = position + Vector2(right_where, up_where)
	process_physics_priority = -1 
	Events.button_push.connect(on_button_push)
	Events.button_not_push.connect(on_button_not_push)

func _physics_process(delta: float) -> void:
	var target := opened_pos if is_open else closed_pos
	if position != target:
		position = position.move_toward(target, speed * delta)

func on_button_push(id: int) -> void:
	if id == id_door:
		is_open = true
		quantity_button += 1

func on_button_not_push(id: int) -> void:
	if id == id_door:
		quantity_button -= 1
		if quantity_button == 0:
			is_open = false
