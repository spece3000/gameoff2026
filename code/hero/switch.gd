extends Node2D

@onready var active = 1
var quantity_hero = 0
@export var quantity_for_victory = 2
var check := true
@export var right_edge = 1150
var switching := false

func _ready() -> void:
	Events.hero_gone.connect(change_quantity)
	var hero_now = get_tree().get_nodes_in_group("hero")
	quantity_hero = hero_now.size()
	var i = 1
	for hero in hero_now:
		hero.get_node("Camera2D").limit_right = right_edge
		hero.player_id = i
		i += 1
	Events.who_active.emit(active)
	Events.quantity_victory_text.emit(quantity_for_victory)

func _process(delta: float) -> void:
	if Input.is_action_just_pressed("switch_hero") and not switching and quantity_hero > 1:
		var new_active = active + 1 if active != quantity_hero else 1
		smooth_switch(active, new_active)

func change_quantity(id_gone: int):
	quantity_hero -= 1
	var players = get_tree().get_nodes_in_group("hero")
	for player in players:
		if (player.player_id > id_gone):
			player.player_id -= 1
		if active != quantity_hero:
			active = 1
	if quantity_hero <= 0 and quantity_for_victory != 0:
		Events.lost.emit()
	elif quantity_for_victory == 0:
		Events.all_win.emit()
		if check:
			check = false
			Events.final_win.emit()
	Events.who_active.emit(active)

func _on_area_2d_body_entered(body: Node2D) -> void:
	quantity_for_victory -= 1
	Events.win.emit(active)

func _on_dead_body_entered(body: Node2D) -> void:
	Events.hero_gone.emit(body.player_id)
	body.queue_free()

func smooth_switch(old_id: int, new_id: int) -> void:
	switching = true
	var old_hero = get_hero_by_id(old_id)
	var new_hero = get_hero_by_id(new_id)
	if not old_hero or not new_hero:
		switching = false
		return
	var old_cam: Camera2D = old_hero.get_node("Camera2D")
	var new_cam: Camera2D = new_hero.get_node("Camera2D")
	old_hero.is_transitioning = true
	new_hero.is_transitioning = true
	active = new_id
	Events.who_active.emit(active)
	var saved := old_cam.global_position
	old_cam.top_level = true
	old_cam.position = saved
	old_cam.enabled = true
	old_cam.make_current()
	var tween = create_tween()
	tween.set_parallel(true)
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(old_cam, "position", new_cam.global_position, 0.35)
	tween.tween_property(old_cam, "zoom", new_cam.zoom, 0.35)
	await tween.finished
	old_cam.top_level = false
	old_cam.position = Vector2.ZERO
	old_cam.enabled = false
	new_cam.enabled = true
	new_cam.make_current()
	old_hero.is_transitioning = false
	new_hero.is_transitioning = false
	switching = false

func get_hero_by_id(id: int):
	for h in get_tree().get_nodes_in_group("hero"):
		if h.player_id == id:
			return h
	return null
