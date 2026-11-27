extends CharacterBody2D

@export var square_path = preload("res://scene/hero/square.tscn")
var who_path = preload("res://scene/UI/ui_who.tscn")
const HOLD_DURATION = 1.0

var hold_timer: float = 0.0
var action_performed: bool = false
var is_win = false
var check := true
var is_menu_open := false

const SPEED = 300.0
const JUMP_VELOCITY = -420.0
@onready var anim = $AnimatedSprite2D
@onready var camera = $Camera2D
@export var push_force: float = 400.0
@export var figure_size: float = 1.0

@onready var on_player = $ShapeCast2D
@onready var on_player_up = $RayCast2D3
@onready var on_player_up2 = $RayCast2D4
@onready var on_player_up3 = $RayCast2D6

@onready var action_manager = get_parent()
@export var player_id := 1

var balls_in_area: Array[RigidBody2D] = []

var is_transitioning := false

func _ready() -> void:
	scale = scale * figure_size
	add_to_group("hero")
	Events.win.connect(win)
	Events.all_win.connect(all_win)
	Events.who_active.connect(get_node_active)
	Events.open_menu.connect(change_menu)
	Events.heigh_entered.connect(increase_growth)

func can_jump() -> bool:
	return true

func can_move() -> bool:
	return true

func _physics_process(delta: float) -> void:
	var is_active = action_manager.active
	
	if is_menu_open:
		velocity.x = 0
	
	if is_active == player_id and !is_menu_open:
		if Input.is_action_just_pressed("jump") and can_jump() and !is_win and is_on_floor() and !on_player.is_colliding() and !on_player_up.is_colliding() and !on_player_up2.is_colliding()  and !on_player_up3.is_colliding():
			velocity.y = JUMP_VELOCITY
			anim.play("jump")
		if velocity.y > 0:
			anim.play("fall")
		
		var direction := Input.get_axis("left", "right")
		if direction and !on_player_up.is_colliding() and !on_player_up2.is_colliding() and can_move() and !on_player_up3.is_colliding():
			velocity.x = direction * SPEED
			if velocity.y == 0 and !is_win:
				anim.play("run")
		else:
			velocity.x = move_toward(velocity.x, 0, SPEED)
			if velocity.y == 0 and !Input.is_action_pressed("down") and !is_win:
				anim.play("idle")
		if direction == -1 and !is_win:
			$AnimatedSprite2D.flip_h = true
		elif direction == 1 and !is_win:
			$AnimatedSprite2D.flip_h = false
		
		set_camera_on(true)
		
		if Input.is_action_pressed("down") and is_on_floor() and !direction and !is_win:
			anim.play("down")
			if not action_performed:
				hold_timer += delta
				if hold_timer >= HOLD_DURATION:
					action_performed = true
					var square = square_path.instantiate()
					if square is RigidBody2D:
						for child in square.get_children():
							child.scale = scale - Vector2(0.3, 0.3) * figure_size
					else:
						square.scale = scale - Vector2(0.3, 0.3) * figure_size
					square.global_position.y = global_position.y + 8 * figure_size
					square.global_position.x = global_position.x
					Events.hero_gone.emit(player_id)
					add_sibling(square)
					queue_free()
		else:
			hold_timer = 0.0
			action_performed = false
		
		if direction != 0:
			for ball in balls_in_area:
				if not is_instance_valid(ball):
					continue
				var dir := ball.global_position - global_position
				if dir.length() < 1.0:
					continue
				dir = dir.normalized()
				ball.apply_central_force(dir * push_force)
		
		if is_win:
			set_camera_on(false)
			velocity.x = 0
			anim.play("win")
			set_collision_mask_value(4, false)
			set_collision_layer_value(1, false)
			if check:
				Events.hero_gone.emit(player_id)
				check = false
	elif is_win:
		anim.play("win")
	else: 
		set_camera_on(false)
		anim.play("idle")
	if not is_on_floor():
		velocity += get_gravity() * delta
	
	if Input.is_action_just_pressed("switch_hero"):
		velocity.x = 0
	
	move_and_slide()
	
	for i in get_slide_collision_count():
			var collision = get_slide_collision(i)
			var collider = collision.get_collider()
			if collider is TileMapLayer:
				continue
			if collider.get_collision_layer_value(5) or collider.get_collision_layer_value(6):
				var normal = collision.get_normal()
				if normal.y > -0.4: 
					if velocity.y < 0:
						velocity.y = 0

func win(active: int):
	if player_id == active:
		is_win = true

func all_win():
	is_win = true

func _on_area_2d_body_entered(body: Node2D) -> void:
	balls_in_area.append(body)

func _on_area_2d_body_exited(body: Node2D) -> void:
	balls_in_area.erase(body)

func get_node_active(act):
	var who = preload("res://scene/UI/ui_who.tscn").instantiate()
	if act == player_id:
		who.scale = Vector2(0.7, 0.7)
		who.position.y -= 100
		add_child(who)
	if is_win:
		who.queue_free()

func set_camera_on(on: bool) -> void:
	if is_transitioning:
		return
	camera.enabled = on

func change_menu(change):
	is_menu_open = change


func increase_growth(how, id):
	if player_id == id and !is_win:
		figure_size = how
		scale = scale * figure_size
