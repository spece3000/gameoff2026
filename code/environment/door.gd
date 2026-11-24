extends AnimatableBody2D

@export var id_door := 1
@export var up_where := -200
@export var right_where := 0
@export var speed := 100
var is_button_push := false
@onready var start_positon_y := position.y
@onready var start_positon_x := position.x

func _ready() -> void:
	Events.button_push.connect(open)
	Events.button_not_push.connect(close)

func _physics_process(delta: float) -> void:
	if is_button_push and start_positon_y + up_where <= position.y:
		position.y -= speed * delta
	elif !is_button_push and position.y != start_positon_y:
		position.y += speed * delta
	
	if is_button_push and start_positon_x + right_where >= position.x:
		position.x += speed * delta
	elif !is_button_push and position.x != start_positon_x:
		position.x -= speed * delta


func open(id_button):
	if id_button == id_door:
		is_button_push = true
		
func close(id_button):
	if id_button == id_door:
		is_button_push = false
